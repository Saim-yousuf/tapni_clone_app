import 'package:flutter/material.dart';
import 'package:tapni_app/models/app_notification.dart';
import 'package:tapni_app/repository/follow_repo.dart';
import 'package:tapni_app/repository/notification_repo.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepo _repo = NotificationRepo();
  final FollowRepo _followRepo = FollowRepo();

  final List<AppNotification> _items = [];
  int _unreadCount = 0;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  bool _failed = false;
  bool _hasLoaded = false;
  bool _dailyReminders = true;
  int _session = 0;
  bool _reloadQueued = false;

  List<AppNotification> get items => List.unmodifiable(_items);
  int get unreadCount => _unreadCount;
  bool get hasMore => _hasMore;
  bool get isLoading => _loading;
  bool get isLoadingMore => _loadingMore;
  bool get failed => _failed;
  bool get hasLoaded => _hasLoaded;
  bool get dailyReminders => _dailyReminders;
  bool get hasUnreadOrders =>
      _items.any((n) => n.type == 'catalog_order' && !n.isRead);

  Future<void> refresh() async {
    if (_loading) {
      _reloadQueued = true;
      return;
    }
    final session = _session;
    _loading = true;
    _failed = false;
    notifyListeners();

    final res = await _repo.list();
    if (session != _session) return;

    final data = res.data;
    if (res.success && data is Map) {
      _items
        ..clear()
        ..addAll(_parse(data));
      _unreadCount = int.tryParse('${data['unreadCount']}') ?? 0;
      _hasMore = data['hasMore'] == true;
      _dailyReminders = data['dailyReminders'] != false;
      _hasLoaded = true;
    } else {
      _failed = true;
    }
    _loading = false;
    notifyListeners();

    if (_reloadQueued) {
      _reloadQueued = false;
      await refresh();
    }
  }

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _items.isEmpty) return;
    final session = _session;
    _loadingMore = true;
    notifyListeners();

    final res = await _repo.list(before: _items.last.createdAt);
    if (session != _session) return;

    final data = res.data;
    if (res.success && data is Map) {
      _items.addAll(_parse(data));
      _hasMore = data['hasMore'] == true;
    }
    _loadingMore = false;
    notifyListeners();
  }

  List<AppNotification> _parse(Map data) {
    final list = data['notifications'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> markRead(String id) async {
    if (id.isEmpty) return;
    final index = _items.indexWhere((n) => n.id == id);
    if (index >= 0) {
      if (_items[index].isRead) return;
      _items[index] = _items[index].copyWith(isRead: true);
      if (_unreadCount > 0) _unreadCount--;
      notifyListeners();
    }
    await _repo.markRead(id);
    if (index < 0) await refresh();
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    _unreadCount = 0;
    notifyListeners();
    await _repo.markAllRead();
  }

  Future<void> remove(String id) async {
    final index = _items.indexWhere((n) => n.id == id);
    if (index < 0) return;
    final removed = _items.removeAt(index);
    if (!removed.isRead && _unreadCount > 0) _unreadCount--;
    notifyListeners();
    final res = await _repo.remove(id);
    if (!res.success) await refresh();
  }

  Future<bool> answerFollowRequest(String followId, {required bool accept}) async {
    final res = accept
        ? await _followRepo.accept(followId: followId)
        : await _followRepo.decline(followId: followId);
    if (res.success) await refresh();
    return res.success;
  }

  Future<bool> setDailyReminders(bool enabled) async {
    final previous = _dailyReminders;
    _dailyReminders = enabled;
    notifyListeners();
    final res = await _repo.setDailyReminders(enabled);
    if (!res.success) {
      _dailyReminders = previous;
      notifyListeners();
    }
    return res.success;
  }

  void clearData() {
    _session++;
    _items.clear();
    _unreadCount = 0;
    _hasMore = false;
    _loading = false;
    _loadingMore = false;
    _failed = false;
    _hasLoaded = false;
    _dailyReminders = true;
    _reloadQueued = false;
    notifyListeners();
  }
}
