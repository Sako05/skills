# Dubbletter i 1:1-barntabell (JPA/Hibernate + MySQL) – lösning och granskning

Miljö: Java-webbapp på JBoss EAP 8.1 (Jakarta EJB + JPA/Hibernate 6), MySQL 8/InnoDB, 2 app-noder.

## Problem

En databasvy som används av en extern rapportprocess gjorde `LEFT JOIN` mot en barntabell som skulle vara 1:1 mot huvudtabellen. Vyn började visa dubblettrader, eftersom flera huvudposter hade mer än en rad i barntabellen.

## Rotorsak (reproducerad)

- Barntabellen har saknat unik constraint på `PARENT_ID` sedan den skapades 2020.
- Sparrutinen för barnobjektet gjorde check-then-act utan lås:
  1. Läs huvudposten (lazy).
  2. Om ingen barnrad finns: bygg en ny entitet.
  3. `merge` → `INSERT`.
- Två samtidiga sparningar för samma huvudpost (t.ex. en på varje app-nod) passerade båda kontrollen och gjorde båda `INSERT`. Det gav en dubblett.
- Reproducerat lokalt: 20 samtidiga PUT gav 17 rader.
- Vyn (1:N-join sedan 2020) förde sedan fram dubbletterna.

## Varför det är knepigt

- JVM-lås räcker inte eftersom det finns två noder. Låset måste därför ligga i databasen.
- InnoDB använder REPEATABLE READ. Transaktionens snapshot skapas vid första consistent read. En vanlig läsning efter att en annan transaktion har committat ser därför det gamla läget, även om man läser om.
- Att ta lås efter en första load hjälper inte om beslutet bygger på det inaktuella tillståndet i minnet. Identity map gör att en query returnerar den managed instansen utan att uppdatera dess fält.
- Lösningen är att beslutet måste bygga på en locking read (`SELECT ... FOR UPDATE`). Den läser senaste committade läget oavsett snapshot.

## Lösning (3 lager, ingen nedtid)

1. **Pessimistiskt DB-lås i appen.** Sparrutinen gör först `SELECT ... FROM Parent WHERE id = ?` med `PESSIMISTIC_WRITE`, och låset hålls till transaktionens slut. Därefter hämtas barnraden med en ny `SELECT ... WHERE parent_id = ? FOR UPDATE`. Beslutet om ny rad eller uppdatering bygger på den läsningen. Det serialiserar samtidiga sparningar över alla noder.
2. **Unik constraint** (`UNIQUE (PARENT_ID)`) via ett idempotent Liquibase-changeset. Det är en permanent spärr oavsett appkod.
3. **Retry som skyddsnät.** Om constrainten ändå bryts (1062 / `SQLIntegrityConstraintViolationException` någonstans i cause-kedjan): logga, kör `em.clear()` (persistence context är ogiltigt efter en misslyckad flush), gör en ny locking read, mappa på den befintliga raden och kör `merge` som uppdatering. Exakt ett återförsök görs, och övriga exceptions bubblar upp.

### SQL-del (samma release, alla changesets idempotenta)

1. **Rensning med backuptabell.** `CREATE TABLE IF NOT EXISTS CHILD_DUP_BACKUP (...)`, följt av `INSERT` och `DELETE` av kandidatmängden. Den tas fram med `GROUP BY PARENT_ID HAVING COUNT(*) > 1` och en skalär subquery som avgör vilken rad som behålls. Prioritet: rad med koppling, sedan senast uppdaterad, sedan störst ID. En omkörning träffar inga rader.
2. **Unik constraint** med `preConditions onFail="MARK_RAN"` + `NOT indexExists`. DB-gruppen kan lägga på den i förväg i ett lågtrafikfönster, annars körs den vid app-deployen. Båda ordningarna fungerar.
3. **Vyn tillbaka till enkel 1:1-join** (`CREATE OR REPLACE`). Den är korrekt när constrainten finns och snabbare än en dedup-vy med window function, som övervägdes som tillfällig nödlösning.

### Detaljer och fallgropar

- Rollback av constrainten kräver `DROP FOREIGN KEY` först. InnoDB binder FK:n till det unika indexet och nekar annars (ERROR 1553).
- `em.clear()` i retry-vägen krävs enligt JPA, men en vanlig läsning efteråt ser då gammal snapshot. Återanvänd därför locking read.
- Bara en kodväg skapar barnrader för befintliga huvudposter (verifierat med grep). Låset placerades där och inte globalt.
- Idempotens i changeseten är avgörande för utrullningen, eftersom DB-gruppen kan applicera dem i förväg.

### Verifiering

- Enhetstester (JUnit 5 + Mockito): den låsta läsningen styr beslutet, ny rad skapas bara om den låsta läsningen ger null, och vid 1062 sker clear, ny hämtning och uppdatering.
- SQL validerad mot riktig MySQL: regeln för vilken rad som behålls (dubbletter med 2 och 3 rader), idempotens, och att constrainten nekar en dubblett-INSERT.
- Låsmekanismen bevisad med två manuellt samtidiga transaktioner: B blockerar på A:s lås, ser A:s committade rad efter upplåsning och uppdaterar i stället för att göra INSERT. Resultatet blir exakt 1 rad.
- Återstår: full REST-e2e (N samtidiga PUT mot en körande app), som kräver redeploy.

---

## Granskning

**Bedömning: i huvudsak en bra lösning.** Unika constrainten är den egentliga fixen, och låset gör att användarna normalt inte ser något fel. Rotorsaken och snapshot-resonemanget kring REPEATABLE READ stämmer. En del fungerar dock troligen inte som tänkt, och utrullningen har ett par risker.

### 1. Retry-vägen fungerar troligen inte i samma transaktion (viktigast)

Med CMT (EJB) gäller JPA-regeln att en `PersistenceException` från flush/merge markerar JTA-transaktionen som rollback-only. `em.clear()` ändrar inte det. Retryns "uppdatera istället" körs alltså, men commit misslyckas ändå med `EJBTransactionRolledbackException`. Om `INSERT` sker först vid commit och inte vid en explicit `flush()`, når undantaget aldrig catch-blocket. Mockito-testerna fångar inte detta.

Det finns två alternativ:

- Gör om försöket i en **ny transaktion**, antingen från en anropare som inte är transaktionell (REST-lagret) eller via en annan bean med `@TransactionAttribute(REQUIRES_NEW)`.
- **Ta bort retry-vägen.** Med lås och constraint ska 1062 bara kunna uppstå vid en bugg, så mappa det till 409 och logga.

Verifiera retry-vägen i en riktig EAP-container (Arquillian eller e2e), inte bara med mockar.

### 2. Föräldralåset är det som faktiskt serialiserar, så behåll det

`SELECT … WHERE parent_id = ? FOR UPDATE` på en rad som inte finns tar bara ett **gap-lås**. Gap-lås är kompatibla med varandra, så två transaktioner får båda låset. Deras `INSERT` krockar sedan och ger **deadlock (1213)** i stället för dubblett. Lås på barnet ensamt räcker alltså inte. Skriv en kommentar i koden så att ingen "förenklar" bort föräldralåset senare.

### 3. Race vid rullande deploy

Om nod 1 kör ny kod medan nod 2 fortfarande kör gammal kod, kan nod 2 skapa nya dubbletter mellan rensningen och `CREATE UNIQUE INDEX`. Då fallerar changesetet. Det är idempotent, så en omkörning fungerar, men deployen kan stoppas. Säkrare ordning:

- Släpp låskoden först och kör rensning och constraint i nästa release, **eller**
- låt DB-gruppen köra rensning och index direkt efter varandra när båda noderna kör ny kod.

### Mindre saker

- **Prekonditionen kollar indexnamnet.** Om DB-gruppen ger indexet ett annat namn försöker Liquibase skapa det igen, och då blir det ett dubbelt index. Använd `indexExists` med `columnNames`, eller kom överens om namnet.
- **Ta bort det gamla FK-indexet.** Det icke-unika index som FK:n krävde på `PARENT_ID` blir överflödigt när det unika indexet finns. Det kan tas bort i en senare release.
- **Granska de borttagna raderna.** Innehöll några av dem data som saknas i den rad som behölls? Backup finns, men någon från verksamheten bör titta.
- **Sätt en låstimeout.** Default är `innodb_lock_wait_timeout` = 50 s och transaktionstimeouten i EAP 300 s. Överväg kortare tider, så att ett hängande lås inte blockerar requests länge.
- **Långsiktigt är delad primärnyckel renast.** Låt barnets PK vara förälderns id (`@MapsId` / `@OneToOne`). Då är 1:1 inbyggt i schemat, och kontrollen av om raden finns blir en enkel `find` på id.

### Sammanfattning

Constraint och lås är rätt. Gör om retry-vägen så att den körs i en ny transaktion, eller ta bort den, och planera utrullningsordningen. Resten är finputs.
