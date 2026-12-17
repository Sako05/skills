# App Review Guidelines — practical summary

Official source: https://developer.apple.com/app-store/review/guidelines/ (renamed from "App Store Review Guidelines" to "App Review Guidelines"; last updated October 16, 2026 at the time of writing).

The guidelines have five sections: **1 Safety, 2 Performance, 3 Business, 4 Design, 5 Legal.** Always check the live document before a release — it changes several times a year.

## Hard technical requirements (as of Dec 2026)

- Since **April 28, 2026**, apps uploaded to App Store Connect must be built with **Xcode 26 or later** using the iOS/iPadOS/tvOS/visionOS/watchOS **26 SDK**.
- **Privacy manifest** (`PrivacyInfo.xcprivacy`) required for apps and listed third-party SDKs; declare required-reason APIs (see privacy-and-permissions.md).
- **Age rating:** new content descriptors in the age-rating questionnaire since Nov 16, 2026; all apps must have them completed by **January 12, 2027**.

## Before you submit (checklist)

- Test on real devices for crashes and bugs; no placeholder content, "beta", "test" or lorem ipsum. (2.1)
- Backend services live during review; provide a **demo account** (or demo mode) with full access in the App Review notes. (2.1)
- Explain non-obvious features, hardware requirements and in-app purchases in the review notes.
- Metadata accurate: screenshots show the actual app in use, description matches features, no irrelevant keywords, no other platforms' names/icons. (2.3)
- Privacy policy URL in App Store Connect **and** accessible inside the app. (5.1.1)
- App Privacy details ("nutrition label") match what the app and its SDKs actually collect. (5.1.2)
- All purpose strings present and specific (missing ones crash the app → reject).

## Most common rejection reasons

| Guideline | Problem | Fix |
|---|---|---|
| 2.1 App Completeness | Crashes, broken links, missing demo login | Test, supply demo account |
| 2.3 Accurate Metadata | Screenshots/description don't match the app | Use real screenshots |
| 4.0 Design / 4.2 Minimum Functionality | App is just a website wrapper, too little native value | Add native features, offline behavior, notifications etc. |
| 4.3 Spam | Copy of another app/template; many near-identical apps | Unique app; consolidate variants. Since June 2026, low-quality/abandoned apps can be removed |
| 5.1.1 Data Collection | Requires login for features that don't need it; asks for unnecessary data; no account deletion | Allow guest use where reasonable; in-app account deletion |
| 5.1.1 Permissions | Vague purpose strings; asking at launch | Specific strings, ask in context |
| 3.1.1 In-App Purchase | Digital goods unlocked without IAP (outside allowed exceptions) | Use StoreKit IAP, or the region-specific link-out entitlements |
| 4.8 Login Services | Third-party/social login without an equivalent privacy-friendly option | Offer Sign in with Apple or an equivalent option |
| 1.2 User-Generated Content | No reporting/blocking/filtering | Add report, block, moderation, published contact info |

## Key rules worth knowing

- **1.2 UGC** — apps with user content need: filtering of objectionable material, reporting with timely response, blocking abusive users, contact info. Random/anonymous chat falls under this (Feb 2026). The Oct 2026 update made developers explicitly responsible for removing violating content and having a compliance plan; egregious or repeated violations can lead to removal from the store and the Developer Program.
- **2.3.14 (new Oct 2026)** — rules for creative assets shown in App Store search results and product page headers (e.g. no discount prices in those assets).
- **2.5.2** — apps must be self-contained; no downloading code that changes features (interpreted code with limits).
- **Hidden features / bait-and-switch** — apps must not hide undocumented features or misrepresent their purpose during review (re-emphasised Oct 2026).
- **3.1 Payments** — digital content/features use In-App Purchase. Physical goods and services consumed outside the app use other payment methods (Apple Pay etc.). Regional rules (EU DMA, US, Japan, Korea, etc.) allow external links/alternative payments with specific entitlements — check current rules per storefront.
- **4.5.3** — no spam, phishing or unsolicited messages via push notifications or **Live Activities** (Live Activities added June 2026).
- **4.5.4** — push notifications must not be required for the app to work, and marketing pushes need explicit opt-in.
- **5.1.1(v)** — if the app supports account creation, it must let users **initiate account deletion within the app**.
- **5.1.2** — no tracking without ATT consent; don't build user profiles from data the user didn't knowingly share.

## Process tips

- Use **TestFlight** external testing (it gets a lighter beta review) before the real submission.
- Reply to rejections in App Store Connect with specifics; you can appeal to the App Review Board.
- Bug-fix updates are normally not held for unrelated guideline issues (except legal/safety).
- Expedited review exists for critical bugs — use sparingly.
