# Design

The browser concept in `concept/` is the visual reference. When this page and the concept disagree, the concept wins.

## Rules

- A thick slab cut from the city, crisp detail, long soft shadows and a one-colour backdrop with the city name set large behind it.
- Each slab has its own shape: Kolkata is a square cut by its river, Jaipur has eight sides, Mumbai opens onto a curved bay, Shimla climbs in steps.
- Few large landmarks, tidy rows of houses, and empty ground left empty.
- The island turns only when touched. The one exception is a short turn into place when a city opens.
- Vehicles and animals, no people. No outlines, textures or faces.
- One screen: no accounts, no collecting, no extra modes.
- Respect the reduced-motion setting.

## Scene

Distances are scene units. Angles are radians unless marked.

| Item | Value |
| --- | --- |
| Slab | 26 x 26, 2.9 thick |
| Camera | 12° field of view, pitch 0.62 on phones and 0.56 on wide screens |
| Home view | -45°, with a clean corner view every 90° |
| Sun, day | From (-26, 33, 14) towards (4, -1, 0), colour `#fff0d9` |
| Ambient occlusion | Baked once per city from a height map, blurred at three sizes |
| Frame cost in the concept | 125,000 to 355,000 triangles, 65 to 96 draw calls, shadows included |

## Motion

Springs are critically damped. The number is the angular frequency: higher is faster.

| Motion | Value |
| --- | --- |
| Drag | 2.7 per screen width on phones |
| Glide after release | Speed x 0.42, capped at 7 per second, then snaps to the nearest 90° view |
| Turn settling | Spring 4.6 |
| Opening turn | Spring 3.4 (4.6 once the city has been touched), starting 0.5 before wherever it stood |
| Zoom | Spring 9, range 0.92 to 3.4, double tap goes to 2.1 |
| Pan while zoomed | Spring 10 |
| City change | Buildings sink at 3.4 times the speed they grow; picture and title fade after 0.26 s; the new city takes over after 0.66 s and grows in |
| Picture fade | Spring 13 out, 6 in, with the camera 7% further away while nothing shows |
| Title fade | 0.35 s, `ease` |
| Backdrop and title colour | 0.9 s, `ease`, from the moment the new city takes over |
| Picker marker | 0.6 s, `cubic-bezier(0.2, 0.9, 0.25, 1)`; label colours 0.4 s, `ease` |
| Traffic | 1.5 units per second, one vehicle every 12 s in each lane |

Crossing lanes run half a period apart, so vehicles never meet at a junction.

## City colours

| City | Backdrop | Title | Slab top | Slab middle | Slab base | Shadow | Water |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Kolkata | `#f2e4cd` | `#c7a67a` | `#ecd9bb` | `#e2caa5` | `#c9ab82` | `#9a7145` | `#6fa9b3` |
| Jaipur | `#f3d9cd` | `#cf9482` | `#ecc4b2` | `#e0b09c` | `#c48f7a` | `#96513f` | `#7fb0ae` |
| Mumbai | `#cfe0e6` | `#83a9b8` | `#c0d3da` | `#adc4cd` | `#8aa7b3` | `#3f6374` | `#62b3cc` |
| Shimla | `#dbe4ee` | `#97adc6` | `#cbd7e4` | `#b8c7d7` | `#93a8bf` | `#4d6684` | `#a9cfe0` |

## Shared palette

Buildings, trees and vehicles use these colours. A few extra colours, such as snow, road and fir green, are at the top of `concept/src/cities.js`.

| Name | Colour |
| --- | --- |
| paper | `#f7f1e6` |
| wall | `#eadfce` |
| stone | `#d2c7b6` |
| sand | `#ead2a6` |
| ochre | `#dfa543` |
| coral | `#d2714f` |
| brick | `#b85a45` |
| rose | `#e2a593` |
| blush | `#f0cfbe` |
| plum | `#48627f` |
| teal | `#4f9187` |
| mint | `#a9cdbd` |
| sage | `#93ab74` |
| green | `#7aa65a` |
| deep | `#5a8a4c` |
| lawn | `#bfd197` |
| glass | `#8db4c8` |
| water | `#5ea6bd` |
| steel | `#9aa4b0` |
| slate | `#59616e` |
| ink | `#2b2e37` |
| wood | `#9c6d48` |
| pink | `#f0b6c2` |
| white | `#ffffff` |
