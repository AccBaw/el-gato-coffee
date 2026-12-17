import 'package:flutter/material.dart';

SliverGridDelegate catalogueGridLayout(double width) {
  final columns = width >= 900
      ? 4
      : width >= 600
      ? 3
      : width < 290
      ? 1
      : 2;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    mainAxisExtent: width >= 1200
        ? 480
        : width >= 900
        ? 440
        : width >= 600
        ? 370
        : 350,
  );
}
