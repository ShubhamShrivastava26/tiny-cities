import 'outline.dart';

/// Half the slab's width, and its thickness.
const slabHalf = 13.0;
const slabThickness = 2.9;

/// Where vehicles are cut, just inside the slab's side.
const cutHalf = slabHalf - 0.02;

/// How far from the centre the city's shadow can fall on the ground, whichever
/// way the sun comes from.
const shadowReach = 34.0;

/// The square slab three of the cities stand on.
Outline squareSlab() =>
    roundedRect(-slabHalf, -slabHalf, slabHalf, slabHalf, 1.1);
