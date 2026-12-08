# Open Music Player

Local, ad-free Android music player. No ads, no tracking, no network layer —
it only plays the music already on your device.

## Features

- Browse your library by songs, albums, artists and folders.
- Playback with queue, shuffle and repeat (off / one / all).
- Background playback with lock-screen / notification controls.
- Playlists: create, add/remove songs, reorder.
- Favorites and recently-played history.

## Stack

- **Flutter** 3.x / Dart 3.x
- **State management**: Riverpod 3.x (`riverpod_generator`, code gen)
- **Navigation**: go_router
- **Models**: freezed + json_serializable
- **Persistence**: drift (playlists/favorites/history)
- **Audio**: just_audio + audio_service (background playback)
- **Library scanning**: on_audio_query (MediaStore)

## Architecture

Clean Architecture per feature (`data` / `domain` / `presentation`), each
external package isolated behind a single datasource file so it can be
swapped without touching business logic.

```
lib/
  core/            # exceptions, router, theme, permissions, utils
  features/
    library/       # scan & browse the device's music library
    player/        # playback engine + queue/shuffle/repeat
    playlists/     # playlists, favorites, history (drift)
  shared/          # shared widgets
```

## Development

```bash
flutter pub get
make generate       # code gen (riverpod/freezed/drift)
make test            # run tests
make quality         # format-check + analyze + coverage-check (80% min)
```

## Running on a device

```bash
flutter run -d <device-id>
```

On first launch you'll be prompted to grant audio library access.

## License

MIT — see [LICENSE](LICENSE).
