# Listo — Shop Smarter. Save More.

Stage 1: core UI and shopping list.

**Status: this code has not been compiled or run yet.** It was written without a
Flutter SDK. Run the tests and build below before relying on it.

## Get an APK without installing anything

1. Create a GitHub repository.
2. Upload the contents of this folder, including the hidden `.github` folder.
3. Open the **Actions** tab and wait for **Build Android** to finish.
4. Download the `listo-apk` artifact, unzip it and install the APK on your phone.

If a step fails, copy its log and send it back to be fixed.

## Build on your computer

    flutter create --platforms=android --org com.listoapp --project-name listo .
    flutter pub get
    flutter test
    flutter run

## In Stage 1

- Add, edit, delete (with undo) products; quantities, units, 10 categories
- Search, status and category filters, mark as purchased
- Save lists and reuse them
- Finish shopping: history and monthly spending
- Estimated basket total from prices you enter; currencies are never mixed
  or converted
- Azerbaijani and English, light and dark themes, AZN / USD / EUR
- Data saved on the phone; no account needed

## Not built yet

| Stage | Contents |
|---|---|
| 2 | AI chat and voice, recipes, serving sizes, pantry |
| 3 | Daily and shopping notifications |
| 4 | Supermarket price comparison, admin panel |
| 5 | GPS, nearby stores, maps |
| 6 | Accounts, sync, backup, account deletion |
| 7 | AdMob, Premium, family lists |
| 8 | Icons, splash screen, signed AAB, privacy policy, store listing |

The food idea on the home screen is a fixed sample, not AI.

## Needed from you for later stages

- Stage 2: an AI provider API key, held on a backend (never in the app)
- Stage 3 and 6: a Firebase project
- Stage 4: a lawful price source (partnership, API or your own entries)
- Stage 5: a Google Maps API key
- Stage 7 and 8: AdMob and Google Play developer accounts
- Before first release: confirm the application ID (`com.listoapp.listo` is a
  placeholder and cannot be changed after publishing)
