import '../../data/models/notice_model.dart';

abstract class NoticeRepository {
  Future<List<NoticeModel>> getNotices({bool bypassDelay = false});
  Future<void> markAsRead(String id);
  Future<int> markAllRead();
  void invalidateCache();
}
