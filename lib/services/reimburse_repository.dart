import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reimburse_request.dart';

class ReimburseRepository {
  ReimburseRepository(this._prefs);

  static const _storageKey = 'reimburse_requests';

  final SharedPreferences _prefs;

  Future<List<ReimburseRequest>> getAll() async {
    final encoded = _prefs.getString(_storageKey);
    if (encoded == null || encoded.isEmpty) {
      return [];
    }

    final items = jsonDecode(encoded) as List<dynamic>;
    return items
        .cast<Map<String, dynamic>>()
        .map(ReimburseRequest.fromJson)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> save(ReimburseRequest request) async {
    final items = await getAll();
    final index = items.indexWhere((item) => item.id == request.id);
    if (index >= 0) {
      items[index] = request;
    } else {
      items.insert(0, request);
    }
    await _persist(items);
  }

  Future<List<ReimburseRequest>> getPendingSync() async {
    final items = await getAll();
    return items.where((item) => !item.isSynced).toList();
  }

  Future<void> markSynced(String id) async {
    final items = await getAll();
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }

    items[index] = items[index].copyWith(syncedAt: DateTime.now());
    await _persist(items);
  }

  Future<void> _persist(List<ReimburseRequest> items) async {
    final payload = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(_storageKey, payload);
  }
}
