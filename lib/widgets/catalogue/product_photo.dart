import 'package:flutter/material.dart';

Future<void> showProductPhoto(
  BuildContext context,
  String path,
  String title,
) => showProductGallery(context, [path], title);

Future<void> showProductGallery(
  BuildContext context,
  List<String> paths,
  String title, {
  int initialPage = 0,
}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => Dialog.fullscreen(
      child: _PhotoGallery(
        paths: paths,
        title: title,
        initialPage: initialPage,
      ),
    ),
  );
}

class _PhotoGallery extends StatefulWidget {
  final List<String> paths;
  final String title;
  final int initialPage;
  const _PhotoGallery({
    required this.paths,
    required this.title,
    required this.initialPage,
  });
  @override
  State<_PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<_PhotoGallery> {
  late final PageController _pages = PageController(
    initialPage: widget.initialPage,
  );
  late final List<TransformationController> _transforms = [
    for (final _ in widget.paths) TransformationController(),
  ];
  late int _page = widget.initialPage;
  final Set<int> _pointers = {};
  Offset? _start;
  bool _canSwipe = false;

  void _change(int target) {
    if (target < 0 || target >= widget.paths.length || !_pages.hasClients) {
      return;
    }
    _transforms[_page].value = Matrix4.identity();
    _pages.animateToPage(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    for (final controller in _transforms) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      leading: IconButton(
        tooltip: 'Close',
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Listener(
                    onPointerDown: (event) {
                      _pointers.add(event.pointer);
                      if (_pointers.length == 1) {
                        _start = event.position;
                        _canSwipe =
                            _transforms[_page].value.getMaxScaleOnAxis() <=
                            1.01;
                      } else {
                        _canSwipe = false;
                      }
                    },
                    onPointerCancel: (event) {
                      _pointers.remove(event.pointer);
                      _canSwipe = false;
                    },
                    onPointerUp: (event) {
                      _pointers.remove(event.pointer);
                      final start = _start;
                      if (_pointers.isEmpty &&
                          _canSwipe &&
                          start != null &&
                          _transforms[_page].value.getMaxScaleOnAxis() <=
                              1.01) {
                        final delta = event.position - start;
                        if (delta.dx.abs() > 55 &&
                            delta.dx.abs() > delta.dy.abs() * 1.4) {
                          _change(_page + (delta.dx < 0 ? 1 : -1));
                        }
                      }
                      if (_pointers.isEmpty) {
                        _start = null;
                        _canSwipe = false;
                      }
                    },
                    child: PageView.builder(
                      controller: _pages,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.paths.length,
                      onPageChanged: (index) => setState(() => _page = index),
                      itemBuilder: (context, index) => InteractiveViewer(
                        transformationController: _transforms[index],
                        minScale: 1,
                        maxScale: 5,
                        child: Center(
                          child: Image.asset(
                            widget.paths[index],
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.broken_image_outlined,
                              size: 60,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_page > 0)
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _arrow(
                        Icons.chevron_left,
                        'Previous image',
                        () => _change(_page - 1),
                      ),
                    ),
                  ),
                if (_page + 1 < widget.paths.length)
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _arrow(
                        Icons.chevron_right,
                        'Next image',
                        () => _change(_page + 1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                Text(
                  widget.paths.length == 1
                      ? 'Product image'
                      : '${_page + 1} / ${widget.paths.length} · ${_page == 0 ? 'Front packaging' : 'Coffee origin card'}',
                ),
                const SizedBox(height: 8),
                Text(
                  widget.paths.length == 1
                      ? 'Pinch or scroll to zoom'
                      : 'Swipe at normal size · Pinch or scroll to zoom',
                  textAlign: TextAlign.center,
                ),
                TextButton.icon(
                  onPressed: () =>
                      _transforms[_page].value = Matrix4.identity(),
                  icon: const Icon(Icons.zoom_out_map),
                  label: const Text('Reset zoom'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _arrow(IconData icon, String label, VoidCallback onPressed) =>
      Material(
        color: Theme.of(context).colorScheme.surface,
        shape: const CircleBorder(),
        child: IconButton(
          icon: Icon(icon),
          tooltip: label,
          onPressed: onPressed,
        ),
      );
}
