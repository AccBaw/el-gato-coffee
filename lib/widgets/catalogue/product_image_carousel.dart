import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../theme/app_colors.dart';
import 'product_photo.dart';

class ProductImageCarousel extends StatefulWidget {
  final Product product;

  const ProductImageCarousel({super.key, required this.product});

  @override
  State<ProductImageCarousel> createState() => _ProductImageCarouselState();
}

class _ProductImageCarouselState extends State<ProductImageCarousel> {
  final PageController _controller = PageController();

  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changePage(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final images = [widget.product.imageFront, widget.product.imageBack];

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          Container(
            height: (constraints.maxWidth * 1.12)
                .clamp(260.0, 560.0)
                .toDouble(),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface
                  : AppColors.sand.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: images.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
                      child: GestureDetector(
                        onTap: () => showProductGallery(
                          context,
                          images,
                          widget.product.name,
                          initialPage: index,
                        ),
                        child: index == 0
                            ? Hero(
                                tag: 'product-${widget.product.id}',
                                child: _photo(images[index]),
                              )
                            : _photo(images[index]),
                      ),
                    );
                  },
                ),

                Positioned(
                  top: 6,
                  right: 6,
                  child: IconButton(
                    tooltip: 'Enlarge image',
                    onPressed: () => showProductGallery(
                      context,
                      images,
                      widget.product.name,
                      initialPage: _currentPage,
                    ),
                    icon: const Icon(Icons.zoom_in),
                  ),
                ),

                if (_currentPage > 0)
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _arrowButton(
                        context,
                        Icons.chevron_left_rounded,
                        'Previous image',
                        () => _changePage(0),
                      ),
                    ),
                  ),

                if (_currentPage < 1)
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _arrowButton(
                        context,
                        Icons.chevron_right_rounded,
                        'Next image',
                        () => _changePage(1),
                      ),
                    ),
                  ),

                Positioned(
                  bottom: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_currentPage + 1} / 2',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < images.length; i++)
                GestureDetector(
                  onTap: () => _changePage(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            _currentPage == 0 ? 'Front packaging' : 'Coffee origin card',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo(String path) => Image.asset(
    path,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stack) =>
        const Center(child: Icon(Icons.broken_image_outlined, size: 50)),
  );

  Widget _arrowButton(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback onPressed,
  ) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}
