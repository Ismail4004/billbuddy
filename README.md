# BillBuddy 🧾

Split bills with friends. Scan a receipt and let OCR read the items, or
add everything by hand — then split evenly or itemize who had what.

Built with **Flutter Web**, so the same codebase can become an Android/iOS
app later with no rewrite.

## Features

- 📸 **Receipt scanning** — take a photo or upload one; [Tesseract.js](https://github.com/naptha/tesseract.js)
  reads the text entirely in your browser (no server, no API key, no cost)
- ✏️ **Manual entry & editing** — fix anything OCR got wrong, or skip scanning
  entirely and type items in by hand
- ⚖️ **Two split modes** — even split across everyone, or itemized (assign
  each item to the people who ordered it, including shared items)
- 💰 **Tax & tip handling** — split proportionally to what each person
  ordered, or evenly across the group, your choice at split time
- 💾 **Saved locally** — bills persist in your browser between visits, no
  account or backend needed

## Project structure

```
lib/
  main.dart                  # App entry point
  theme/app_theme.dart       # Colors, type, and the receipt-paper visual identity
  models/                    # Bill, BillItem, Person — the core data
  services/
    receipt_parser.dart      # Turns raw OCR text into guessed items
    ocr_service.dart          # JS interop bridge to Tesseract.js
    storage_service.dart      # Saves/loads bills via browser localStorage
    money_formatter.dart      # "1250.5" -> "1,250.50"
  widgets/receipt_panel.dart  # The torn-paper receipt panel used throughout
  screens/
    home_screen.dart          # List of saved bills, start a new one
    capture_screen.dart       # Choose: scan a photo or enter manually
    edit_items_screen.dart    # Review/fix OCR results, add tax & tip
    add_people_screen.dart    # Name who's splitting, pick even/itemized
    assign_items_screen.dart  # Tag each item to the people who shared it
    split_screen.dart         # Final summary: who owes what
web/
  index.html                 # Loads Tesseract.js and exposes recognizeReceipt()
```

## Running it locally

You'll need Flutter installed — see
[docs.flutter.dev/install](https://docs.flutter.dev/install) (you do **not**
need Android Studio or any mobile SDK for web-only development).

```bash
flutter pub get
flutter run -d chrome
```

This opens the app in Chrome with hot reload — edit any `.dart` file and
save to see the change instantly.

## Building for production

```bash
flutter build web
```

Output lands in `build/web/` — this is a fully static site (HTML/JS/CSS)
you can host anywhere.

## Deploying for free

### Option A: Firebase Hosting (recommended)

```bash
npm install -g firebase-tools
firebase login
firebase init hosting
# When asked for your public directory, enter: build/web
# Configure as a single-page app: Yes
firebase deploy
```

You'll get a live URL like `https://billbuddy-xxxxx.web.app` — free tier
covers this comfortably for personal/small-scale use.

### Option B: GitHub Pages

1. Build with the repo name as the base path (replace `billbuddy` if your
   repo is named differently):
   ```bash
   flutter build web --base-href "/billbuddy/"
   ```
2. Push the contents of `build/web/` to a branch named `gh-pages`, or use
   the `peaceiris/actions-gh-pages` GitHub Action to automate this on every
   push to `main`.
3. Enable Pages in the repo's Settings → Pages → set source to the
   `gh-pages` branch.

### Option C: Netlify / Vercel

Drag and drop the `build/web/` folder into Netlify's deploy UI, or connect
the repo and set:
- Build command: `flutter build web`
- Publish directory: `build/web`

(Netlify/Vercel don't have Flutter preinstalled by default, so the repo
connect route needs a build step that installs Flutter first — the
drag-and-drop of a pre-built `build/web/` folder is the fastest path for a
first deploy.)

## A note on OCR accuracy

Tesseract.js is a solid free, client-side OCR engine, but it isn't as
accurate as the mobile-only ML Kit (which can't run on web). Expect it to
correctly read maybe 70–90% of a clean, well-lit receipt photo — that's why
the **Review items** screen exists: always check names and prices before
splitting, especially on crumpled or poorly-lit receipts.

## Moving to mobile later

Because this is Flutter, `flutter build apk` / `flutter build ios` will
work on this same codebase. The one piece that needs swapping is OCR:
`lib/services/ocr_service.dart` currently calls Tesseract.js via web
interop — on mobile you'd swap that for `google_mlkit_text_recognition`
(faster and more accurate on-device), behind the same `OcrService.recognizeText()`
interface so nothing else in the app needs to change.

## License

Personal project — use and modify freely.
