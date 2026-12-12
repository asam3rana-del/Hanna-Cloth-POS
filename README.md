# Hanna Cloth POS (Flutter) — Hanna Solutions

Cloth house (kapre ki dukaan) ka executive POS: Android + iPad/iOS + Windows. Hanna Software Series ki **alag app**:
Android / iOS `com.hannasolutions.cloth`, Windows data `%APPDATA%\Hanna Solutions\Hanna Cloth POS`,
installer `HannaClothPOS-Setup-<version>.exe` (apna AppId). Series ki baqi apps ke saath ek hi phone / PC par chal sakti hai.
Base: Hanna Shoe POS (shoe size x color ki jagah kapre ke design / rang, than / gaz).

## Cloth modules
- **Unstitched Suits:** ek form mein design (maslan "1024 Summer"), brand (Gul Ahmed…), kapra (Lawn, Cotton, Khaddar…),
  2 / 3 piece, rang (Maroon, Sky Blue…) aur har rang ke opening suits. Har rang alag item banta hai (apna barcode `C…`),
  is liye Sale, Purchase, Return, Stock, cloud Sync aur Backup sab pehle jaise chalte hain.
- **Than / Gaz kapra:** wahi form, unit **gaz** ya **meter**, "1 than = 40 gaz" (lambai). Opening stock than + gaz mein;
  sale gaz / meter mein (2.5 gaz bhi — `gaz` / `meter` fractional units hain). Rate fi gaz / meter.
- **Design screen:** har rang ka stock (laal = khatam, peela = kam), than ho to "3 than 12 gaz"; rang dabayein to
  barcode, sticker, item edit aur "kitne gaz = kitne paise" hisaab. Saare rangon ka rate ek saath; baad mein naye rang.
- **Cloth Stock Report:** kaunse design ke kaunse rang mangwane hain, kapre (Lawn, Cotton…) ke hisaab se kul
  suits / gaz / meter aur maal ki qeemat, aur 30 din ke best sellers.
- **Suit Exchange** (Admin): bill se ek suit wapas, doosra rang / design nayi bill par; screen farq batati hai.
- **Edit design:** naam / brand / kapra / piece / than ki lambai baad mein bhi (barcode aur stock wahi).
- **Barcode stickers:** suit par har suit ka, than par har rang ka ek sticker (rate "Rs 450/gaz").
- **Roz subah notification:** "X rang khatam" — tap par Cloth Stock Report.
- Dashboard: aaj ki sale, stock mein suits aur gaz, khatam rang; "Colors to order" board; Cloth House Control grid.
- Baqi wahi: sale / return, purchase, parties (khata), expenses, workers, day book, reports, backup, cloud sync,
  printer, license.

Design ki maloomat har item ke `searchTag` mein `cloth|design|color|kind|brand|fabric|pieces|thanLength` ki shakal mein
hai (cloud sync aur backup mein pehle se jata hai — nayi table / migration nahi). Item edit screen par ye tag band hai.
Code: `lib/models/cloth.dart`, `lib/db/cloth_repository.dart`, `lib/screens/cloth_*.dart`, tests `test/cloth_test.dart` + `test/cloth_repository_test.dart` (asli DB). Dukaan wale ke liye guide: `docs/CLOTH_GUIDE.md`.

License (offline, device-bound, Ed25519 + 7 din trial): `docs/LICENSE_GUIDE.md`. Is app ki **apni** key hai (prefix `HCL1`),
Shoe / Bakery wali key yahan nahi chalti. Private key `hanna_cloth_license_private.key` repo mein kabhi na daalein.

## Design — "Emerald & Gold" (HD premium)
- Gehre emerald surfaces + emerald / jade accent (light `#157A55`, dark `#5FCF9E`), zari gold, dark mode default.
- Rang ek jagah: `lib/theme/theme_manager.dart` (`AppPalette` light/dark, `heroTop/heroBottom`, `gold`, `onAccent`).
  Component theme: `lib/theme/app_theme.dart`.
- Premium parts: `lib/widgets/cloth_premium.dart` (hero, pills, KPI tiles), `premium_header.dart`, logo + `ClothMark`
  `hanna_cloth_logo.dart`.
- App icon (HD, series ka andaaz: emerald + gold ring + gold H + cream than): `app_icon/` (SVG master + Android / iOS PNG)
  aur `windows_assets/app_icon.ico`.

## Folder structure
- `lib/` — app (screens, db, sync, backup, services, models, utils, widgets, theme, license, desktop)
- `test/` — Dart tests (`flutter test`)
- `firebase/` — Firestore rules / indexes (cloud sync) + `rules-tests/`
- `tools/` — `android_fix.sh` (CI: Android native hissa, signing), `license/` (license key generator), `import_zip.sh`,
  `check_root.sh`, `make_legacy_fixtures.py`, privacy / rules deploy scripts
- `docs/` — license, setup, cloud sync, device roles, backup, expiry, app rules
- `web_public/` — privacy policy page
- `.github/workflows/` — `build.yml` (analyze + test, Android APK/AAB, iOS, Windows exe), `import-zip.yml`, `firebase-rules-test.yml`

`android/`, `ios/`, `windows/` repo mein nahi; CI `flutter create` se banata hai.

## Build (GitHub Actions)
- **Build** workflow: Actions › Build › Run workflow (aur `main` par push). Pehle Analyze + Test, phir Android / iOS / Windows.
- Flutter version `build.yml` ke `FLUTTER_VERSION` mein (abhi 3.47.x).
- Android secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD` (alias `ahkey`) — inhi se update hoti rehti hai.
- `pubspec.lock` repo mein hai; CI lock check karta hai.

## Windows (PC)
- Artifact: `HannaClothPOS-Setup-<version>.exe` (installer) aur `Hanna-Cloth-POS-windows.zip` (portable).
- VC++ runtime bundle, Windows 10/11 64-bit, admin ki zaroorat nahi, ek waqt mein ek hi app (DB mehfooz).
- Data `%APPDATA%\Hanna Solutions\Hanna Cloth POS` — uninstall / update par nahi mitta; naam **kabhi na badlein**.
- PC par: sidebar menu, text size (Ctrl + / −), shortcuts (F1). Bluetooth printer / notifications / background sync nahi.

## Code zip se update
Zip mein ek wrapper folder; repo root par `.zip` daalein to `import-zip.yml` unzip karke files add / overwrite karta hai
(`.github/` ko haath nahi lagata). Phir Build chalayein.

## Checks
`flutter analyze && flutter test`, aur `bash tools/check_root.sh`.
