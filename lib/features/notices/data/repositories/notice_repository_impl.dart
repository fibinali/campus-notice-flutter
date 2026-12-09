import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notice_model.dart';
import '../../domain/repositories/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  static const String _readStatePrefix = 'notice_read_';
  bool _isFirstLoad = true;
  bool debugFailNext = false;

  List<NoticeModel>? _cachedNotices;

  @override
  Future<List<NoticeModel>> getNotices({bool bypassDelay = false}) async {
    // 5-second delay on first load, 2-second delay on retry/refresh to show skeleton loading
    if (_isFirstLoad) {
      await Future.delayed(const Duration(seconds: 5));
      _isFirstLoad = false;
    } else if (!bypassDelay) {
      await Future.delayed(const Duration(seconds: 2));
    } else {
      await Future.delayed(const Duration(milliseconds: 600));
    }

    if (debugFailNext) {
      debugFailNext = false;
      throw Exception('Simulated network/fetch error');
    }

    if (_cachedNotices != null) {
      final prefs = await SharedPreferences.getInstance();
      return _cachedNotices!.map((notice) {
        final isRead = prefs.getBool('$_readStatePrefix${notice.id}') ?? notice.isRead;
        return notice.copyWith(isRead: isRead);
      }).toList();
    }

    try {
      final jsonString = await rootBundle.loadString('assets/mock/notices.json');
      final data = json.decode(jsonString) as Map<String, dynamic>;
      final list = (data['notices'] as List)
          .map((e) => NoticeModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final prefs = await SharedPreferences.getInstance();
      _cachedNotices = list.map((notice) {
        final isRead = prefs.getBool('$_readStatePrefix${notice.id}') ?? notice.isRead;
        return notice.copyWith(isRead: isRead);
      }).toList();

      return _cachedNotices!;
    } catch (e) {
      throw Exception('Failed to load notices: $e');
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (debugFailNext) {
      debugFailNext = false;
      throw Exception('Simulated save error');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_readStatePrefix$id', true);

    if (_cachedNotices != null) {
      _cachedNotices = _cachedNotices!.map((n) {
        if (n.id == id) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
    }
  }

  Future<void> markAsUnread(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_readStatePrefix$id', false);

    if (_cachedNotices != null) {
      _cachedNotices = _cachedNotices!.map((n) {
        if (n.id == id) {
          return n.copyWith(isRead: false);
        }
        return n;
      }).toList();
    }
  }

  @override
  Future<int> markAllRead() async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (debugFailNext) {
      debugFailNext = false;
      throw Exception('Simulated batch save error');
    }

    final prefs = await SharedPreferences.getInstance();
    int updatedCount = 0;

    if (_cachedNotices != null) {
      final updated = <NoticeModel>[];
      for (var n in _cachedNotices!) {
        if (!n.isRead) {
          await prefs.setBool('$_readStatePrefix${n.id}', true);
          updated.add(n.copyWith(isRead: true));
          updatedCount++;
        } else {
          updated.add(n);
        }
      }
      _cachedNotices = updated;
    }
    return updatedCount;
  }

  @override
  void invalidateCache() {
    _cachedNotices = null;
  }
}
