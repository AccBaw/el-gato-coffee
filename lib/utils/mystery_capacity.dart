import 'dart:math' as math;

/// A box requires three distinct origins. No origin can contribute more than
/// one bag to each box; ordinary items in the cart are reserved first.
bool canFillMysteryBoxes(Iterable<int> remainingStock, int boxes) {
  if (boxes < 1 || boxes > 10) return false;
  return remainingStock.fold<int>(
        0,
        (sum, stock) => sum + math.min(boxes, math.max(0, stock)).toInt(),
      ) >=
      boxes * 3;
}
