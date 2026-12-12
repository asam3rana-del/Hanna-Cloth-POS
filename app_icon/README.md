# Hanna Cloth POS — app icon

Hanna Software Series ka Cloth icon (HD, series ka andaaz): gehra emerald radial background (`#1C7A57 → #041D15`),
patli gold ring, gold "H" ke sutoon (metallic gradient, halka saya), beech mein kapre ka than (upar lipta roll,
neeche latakta cream kapra lehardar kinare ke saath, emerald buti). Har series app: apna rang + gold ring + gold H +
beech mein product ka nishaan. Android adaptive foreground mein ring + H 74% par (gol launcher par na kate).

- `hanna_cloth_icon.svg` — poora icon (master). `hanna_cloth_foreground.svg` — bina background (Android adaptive).
- `android/` — CI (`build.yml` › Set Android app icon) `android/app/src/main/res/` mein copy karta hai; adaptive background `#0D4532`.
- `ios/icon_<px>.png` — CI AppIcon.appiconset ki har PNG ko usi size se badalta hai (alpha nahi, background `#0D4532`).
- Windows: `../windows_assets/app_icon.ico` (16–256 px).
- App ke andar (About / License / Settings) wahi logo `lib/widgets/hanna_cloth_logo.dart` mein CustomPaint se.

Icon badalna ho to SVG badal kar ye PNG/ICO dobara banayein (rsvg-convert + ImageMagick).
