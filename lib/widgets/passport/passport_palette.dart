import 'package:flutter/material.dart';

class PassportPalette {
  final bool dark;
  const PassportPalette(this.dark);
  factory PassportPalette.of(BuildContext context) =>
      PassportPalette(Theme.of(context).brightness == Brightness.dark);
  Color get background =>
      dark ? const Color(0xFF28212F) : const Color(0xFFF7E7CE);
  Color get card => dark ? const Color(0xFF392D3C) : const Color(0xFFFFF3DC);
  Color get ink => dark ? const Color(0xFFE8C58B) : const Color(0xFF641F32);
  Color get muted => dark ? const Color(0xFFC6B4A7) : const Color(0xFF795C49);
  Color get border => dark ? const Color(0xFF80614C) : const Color(0xFFD6AA65);
  Color get header => dark ? const Color(0xFF392D3C) : const Color(0xFF641F32);
  Color get headerText => const Color(0xFFFFF3DC);
}

class PassportStampImage extends StatelessWidget {
  final String path;
  final bool collected;
  final double? height;
  const PassportStampImage({
    super.key,
    required this.path,
    required this.collected,
    this.height,
  });
  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      path,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
    if (collected) return image;
    return Opacity(
      opacity: 0.48,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          .2126,
          .7152,
          .0722,
          0,
          0,
          .2126,
          .7152,
          .0722,
          0,
          0,
          .2126,
          .7152,
          .0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: image,
      ),
    );
  }
}
