import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/product.dart';
import '../../models/passport_stamp.dart';
import 'passport_palette.dart';

class PassportStampCard extends StatelessWidget {
  final Product product;
  final PassportStamp? stamp;
  final VoidCallback onTap;
  const PassportStampCard({
    super.key,
    required this.product,
    required this.stamp,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final p = PassportPalette.of(context);
    final collected = stamp != null;
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PassportStampImage(
                      path: product.stampImage,
                      collected: collected,
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: collected ? p.header : p.background,
                        child: Icon(
                          collected ? Icons.check : Icons.lock_outline,
                          size: 16,
                          color: collected ? p.headerText : p.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                collected
                    ? 'Collected · ${DateFormat('dd MMM yyyy').format(stamp!.collectedAt)}'
                    : 'Not collected yet',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
