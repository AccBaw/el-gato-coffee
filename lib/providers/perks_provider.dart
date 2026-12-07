import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/perk.dart';
import '../services/perks_service.dart';

class PerksProvider extends ChangeNotifier {
  final _service = PerksService();
  String? _userId, error;
  int _version = 0, _request = 0;
  bool loading = false, busy = false;
  PerkStatus? _status;
  List<RefillSubscription> _refills = [];
  final Map<String, String> _pending = {};
  List<RewardOffer> get available =>
      loading || error != null ? [] : _status?.available ?? [];
  Set<String> get redeemed => _status?.redeemed ?? {};
  List<RefillSubscription> get refills => List.unmodifiable(_refills);
  void setUser(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _version++;
    _request++;
    _status = null;
    _refills = [];
    _pending.clear();
    error = null;
    loading = false;
    busy = false;
    notifyListeners();
    if (userId != null) refresh();
  }

  Future<void> refresh() async {
    final u = _userId;
    if (u == null) return;
    final version = _version, request = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final status = await _service.fetchStatus();
      final refills = await _service.fetchRefills(u);
      if (version != _version || request != _request) return;
      _status = status;
      _refills = refills;
    } catch (e) {
      if (version == _version && request == _request) error = e.toString();
    } finally {
      if (version == _version && request == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _mutate(Future<void> Function() action) async {
    if (_userId == null || busy) {
      throw StateError('Please log in or wait for the current action');
    }
    final version = _version;
    busy = true;
    notifyListeners();
    try {
      await action();
      if (version == _version) await refresh();
    } finally {
      if (version == _version) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> create(
    int productId,
    String grind,
    int quantity,
    int interval,
    RefillDetails details,
  ) => _mutate(
    () => _service.createRefill(productId, grind, quantity, interval, details),
  );
  Future<void> updateDetails(String id, RefillDetails details) =>
      _mutate(() => _service.updateDetails(id, details));
  Future<void> setStatus(String id, String status) =>
      _mutate(() => _service.setStatus(id, status));
  Future<void> simulate(String id) => _mutate(() async {
    final version = _version;
    final request = _pending.putIfAbsent(id, () => const Uuid().v4());
    await _service.simulate(id, request);
    if (version == _version) _pending.remove(id);
  });
}
