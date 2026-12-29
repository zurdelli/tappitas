# T*app*itas

**Tappitas** is an Android app to manage a collection of beer caps (or whatever drink who use a cap). 
The name comes from Latin American Spanish, where a cap is called *tapita*. The idea to make this project comes from my desire of manage [my collection of caps](https://www.instagram.com/p/Cv7x6cFrzBr/?img_index=1).

## Getting Started

- Download the [apk](https://drive.google.com/file/d/15e-zteLUPEWXlkxvFcpomaCJ3ViL9m8x/view?usp=share_link)

## Features

- **Collection** as a grid or as a list, sorted by brewery, country, date, colour, place or last added
- **Search as you type**, with filters for country, type, colour, year and favourites
- **Statistics** by country, brewery, colour, type, year and place. Tap a bar to see its caps
- **Add a cap** with a photo from the camera or the gallery, cropped to a circle. The form warns you if you already have caps from the same brewery
- **Favourites and rating**
- **Backups**: export and import the whole collection as a file
- Light and dark theme, in English and Spanish

The collection is stored on the device in an [Isar](https://github.com/isar-community/isar-community) database.

## Development

- `flutter test` runs the tests
- Texts are in `lib/l10n/*.arb`. After changing them, run `flutter gen-l10n`
- [PUBLISHING.md](PUBLISHING.md) explains how to publish a version
