# குறள் காட்டும் வழி! — Kural Thozhan (MVP1)

A cross-platform (Android + iOS) Flutter app. Type a word (like *Education*, *Love*,
*Governance*) or ask a question (*"What is good governance?"*) and it returns wisdom
from the **Thirukkural** — a matching Kural in Tamil, its English verse, and its meaning.

Everything runs **fully offline** from a bundled copy of the Thirukkural dataset — no
internet, no API key, no cost.

## What MVP1 does

1. Shows a Thiruvalluvar image at the top-centre with the title **குறள் காட்டும் வழி!**
2. A search box + tappable example topics.
3. For a query it returns:
   - the matching **Kural** (Tamil couplet),
   - its **English** verse, and
   - its **meaning** (English explanation + Tamil பொருள்),
   - plus a few *more related* Kurals.

Future MVPs (audio in/out, custom voice, matched YouTube clips) are noted in the
project plan and are not part of this build.

## How the offline search works

Two signals, combined and ranked (see `lib/services/search_service.dart`):

- **Topic match** — the query concept is mapped to one of the 133 *adhikarams*
  (chapters) via a synonym table (`lib/data/topic_synonyms.dart`) and the chapter
  names themselves. E.g. *Education → chapter 40 (Learning / கல்வி)*.
- **Keyword match** — query words are scored against each Kural's English
  translation, couplet and explanation (and Tamil fields for Tamil input).

## Project layout

```
app/
  pubspec.yaml
  lib/
    main.dart                     app entry + theme + data loader
    models/kural.dart             Kural / Topic / SearchResult models
    services/kural_repository.dart loads bundled JSON
    services/search_service.dart  offline keyword + topic search
    data/topic_synonyms.dart      concept -> chapter map
    screens/home_screen.dart      image, title, search, results
    widgets/kural_card.dart       result card
  assets/
    data/thirukkural.json         all 1330 kurals (bundled)
    data/topics.json              133 chapter/topic index (bundled)
    images/thiruvalluvar.png      placeholder emblem — replace with a real image
  test/search_test.dart           search unit tests
```

## Run it (first time)

You need Flutter installed and a Mac (you have one) for iOS.

```bash
cd app

# 1) Generate the native android/ and ios/ folders for THIS project.
#    (flutter create won't overwrite the existing lib/, assets/ or pubspec.yaml.)
flutter create --project-name kural_thozhan --org com.yourname --platforms=android,ios .

# 2) Get dependencies
flutter pub get

# 3) Run on a connected device or emulator/simulator
flutter run

# 4) (optional) run the search tests
flutter test
```

## Replace the placeholder image

`assets/images/thiruvalluvar.png` is a temporary emblem. Drop in any square PNG of
Thiruvalluvar (same filename), then `flutter run` again. Use an image you have the
rights to use.

## Deploying to the stores

See **DEPLOYMENT.md** for the full step-by-step guide (Android → Google Play,
iOS → App Store).
