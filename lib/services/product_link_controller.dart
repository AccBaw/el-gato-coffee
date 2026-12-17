import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

import '../utils/product_link.dart';

/// Holds a product request until the catalogue and nested Navigator are ready.
class ProductLinkController extends ChangeNotifier {
  StreamSubscription<Uri>? _subscription;
  int? _pendingId;
  int? get pendingId => _pendingId;

  void start() {
    if (kIsWeb) {
      final id = parseProductId(Uri.base.queryParameters['product']);
      if (id != null) _enqueue(id);
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    // app_links delivers both initial and subsequent links through this stream.
    _subscription = AppLinks().uriLinkStream.listen(
      accept,
      onError: (Object error) {
        // Do not print raw links: an auth callback may contain credentials.
        debugPrint('Could not receive an incoming app link.');
      },
    );
  }

  void accept(Uri uri) {
    final id = parseProductLink(uri);
    if (id != null) _enqueue(id);
  }

  void _enqueue(int id) {
    _pendingId = id;
    notifyListeners();
  }

  void consume(int id) {
    if (_pendingId == id) _pendingId = null;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
