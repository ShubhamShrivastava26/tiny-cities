# Tiny Cities

Four small Indian cities in 3D, each on its own cut slab. Turn one with a finger, zoom in, tap a building, or watch the traffic go by.

Built with Flutter and [`flutter_scene`](https://pub.dev/packages/flutter_scene). There are no 3D model files: every building, tree and tram is made in code.

| Kolkata | Jaipur |
| --- | --- |
| ![Kolkata on its slab, cut by the river](docs/images/kolkata.jpg) | ![Jaipur on its eight-sided slab, with kites and balloons](docs/images/jaipur.jpg) |
| **Mumbai** | **Shimla** |
| ![Mumbai around its curved bay](docs/images/mumbai.jpg) | ![Shimla climbing its snowy steps](docs/images/shimla.jpg) |

*Pictures from the browser concept that the app recreates.*

**Status:** all four cities work, and so does changing between them. Dusk and night, landmark names and accessibility come next. There is no release yet. See the [roadmap](#roadmap).

## The cities

| City | The slab | Landmarks | What moves |
| --- | --- | --- | --- |
| **Kolkata** | A square cut through by the Hooghly | Howrah Bridge, Howrah station, Victoria Memorial, Dakshineswar temple | A tram, yellow taxis and other traffic, boats |
| **Jaipur** | Eight sides, with a lake in one corner | Hill fort, palace of winds, lake palace, royal sundial | Traffic, elephants, camels, kites, hot-air balloons, a boat |
| **Mumbai** | Open to a curved bay | Harbour gateway, grand terminus, lighthouse, glass towers | Two local trains, traffic along the seafront, a ferry, sailing boats |
| **Shimla** | Four snowy steps up a hill | Church on the ridge, hill lodge | A toy train with smoke, cable cars, traffic, falling snow |

The layouts are invented and the landmarks are stylised. These are not maps, and nothing uses live data.

## What works today

- **Turn:** drag the city. It glides after you let go and settles on the nearest corner view.
- **Zoom:** pinch, or double-tap. Drag up or down to move around while zoomed in.
- **Tap:** buildings bounce when you touch them.
- **Change city:** pick one at the bottom. The old city sinks away, the colours change, and the new one grows building by building from the nearest corner.
- **Light:** soft sun shadows, and shading baked into the corners between buildings.

On the web you can also use the arrow keys to turn, and `+` and `-` to zoom.

## Roadmap

### Done

- [x] Browser concept that settles the look and the motion
- [x] Renderer test on a real phone
- [x] Building kit: shapes, materials, houses, trees and vehicles
- [x] Kolkata, Jaipur, Mumbai and Shimla
- [x] City picker and the change from one city to another

### Next: polish

- [ ] Dusk and night, with lit windows and lamps
- [ ] Landmark names when you tap them
- [ ] Haptics
- [ ] A calmer version for people who turn on reduced motion
- [ ] Screen-reader labels

### Then: first release

- [ ] App icon
- [ ] Short video in this README
- [ ] Final round of tests
- [ ] Faster first load on the web

### Later

- [ ] Open the city that suits where you are

It stays a single screen: no accounts, no collecting and no extra modes.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install). The app is built with 3.50.4 on the stable channel.

```sh
git clone https://github.com/ShubhamShrivastava26/tiny-cities.git
cd tiny-cities/app
flutter pub get
flutter run --profile
```

Use a real phone and a profile or release build to judge how smooth it is. Debug builds are much slower.

For the web version:

```sh
flutter run --release -d chrome
```

| Platform | State |
| --- | --- |
| Android | Main target, tested on a real phone |
| Web | Works, but the first load can take about 30 seconds while shaders are prepared |
| iOS | Project is set up, not tested yet |

To start with another city, add `--dart-define=CITY=Jaipur` (or `Mumbai`, `Shimla`). The speed test and the other developer options are in [app/README.md](app/README.md).

### Run the browser concept

```sh
cd concept
python3 -m http.server 8000
```

Open http://localhost:8000. It needs internet for three.js and the font. Dusk and night already work there.

## How it works

1. **Build.** Plain Dart code puts each city together from simple shapes. The same seed always gives the same city.
2. **Bake.** The still parts are joined into one mesh, and the city's heights become a texture that darkens enclosed corners. On phones this happens away from the UI thread.
3. **Draw.** `flutter_scene` draws the result with two small custom materials. Growing, bouncing and swaying all happen in the vertex shader.

### Speed

Measured in a profile build on an Android phone with a Snapdragon 870, at 1080 x 2270 with shadows on.

| | Result |
| --- | --- |
| Still or turning, all four cities | 60 fps, no late frames |
| Changing city every 4 seconds | 60 fps, usually 0 to 2 late frames a minute, 4 at worst |
| Size of a city | 121,000 to 357,000 triangles in about 10 draw calls |

Three things made the biggest difference:

- a light material of its own instead of the renderer's general one
- one mesh for everything that stands still, and one for nearly everything that moves
- a shadow map fitted closely to the slab

## Project layout

```text
app/                 the Flutter app
  lib/core/          shapes, cities, traffic, motion and camera in plain Dart
  lib/render/        the only code that uses flutter_scene
  lib/ui/            the screen, title and city picker
  lib/bench/         speed test, left out of the released app's screens
  assets/materials/  custom shaders
  test/              unit and widget tests
concept/             the browser concept, in JavaScript and three.js
docs/design.md       art direction, colours and motion values
```

`lib/core/` imports neither Flutter nor the renderer, so the cities and their motion can be tested without a screen.

## Tests

```sh
cd app
flutter analyze
flutter test
```

Many of the tests compare the app with numbers measured in the concept: where things stand, their colours and which windows are lit.

## Credits

- [Montserrat](https://github.com/JulietaUla/Montserrat), under the [SIL Open Font License](app/assets/fonts/OFL.txt)
- [`flutter_scene`](https://pub.dev/packages/flutter_scene) for 3D in Flutter
- [three.js](https://threejs.org) for the browser concept
