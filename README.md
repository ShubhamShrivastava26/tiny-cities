# Tiny Cities

Small animated 3D cities, each on its own cut slab. Turn it with a finger, tap a landmark, switch between day, dusk and night.

| Kolkata | Jaipur |
| --- | --- |
| ![Kolkata](docs/images/kolkata.jpg) | ![Jaipur](docs/images/jaipur.jpg) |
| **Mumbai** | **Shimla** |
| ![Mumbai](docs/images/mumbai.jpg) | ![Shimla](docs/images/shimla.jpg) |

## Status

Early. The browser concept works and settles the look and the motion. The Flutter app comes next.

- `concept/`: browser concept in plain JavaScript and three.js. All models are generated in code.
- `docs/design.md`: art direction, colours and motion values for the app.

## Run the concept

```sh
cd concept
python3 -m http.server 8000
```

Open http://localhost:8000. It needs internet for three.js and the font.

City layouts are invented and landmarks are stylised. Nothing uses live data.
