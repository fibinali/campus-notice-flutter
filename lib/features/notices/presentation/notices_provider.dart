import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/notice_model.dart';
import '../data/repositories/notice_repository_impl.dart';
import '../domain/repositories/notice_repository.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return NoticeRepositoryImpl();
});

enum NoticeFilter { all, unread }

class NoticesState {
  final List<NoticeModel> notices;
  final bool isLoading;
  final bool isInitialLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final NoticeFilter filter;
  final bool debugFailNext;
  final int currentPage;
  final int itemsPerPage;

  const NoticesState({
    this.notices = const [],
    this.isLoading = false,
    this.isInitialLoading = true,
    this.isLoadingMore = false,
    this.errorMessage,
    this.filter = NoticeFilter.all,
    this.debugFailNext = false,
    this.currentPage = 1,
    this.itemsPerPage = 10,
  });

  NoticesState copyWith({
    List<NoticeModel>? notices,
    bool? isLoading,
    bool? isInitialLoading,
    bool? isLoadingMore,
    String? errorMessage,
    NoticeFilter? filter,
    bool? debugFailNext,
    int? currentPage,
    int? itemsPerPage,
  }) {
    return NoticesState(
      notices: notices ?? this.notices,
      isLoading: isLoading ?? this.isLoading,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
      filter: filter ?? this.filter,
      debugFailNext: debugFailNext ?? this.debugFailNext,
      currentPage: currentPage ?? this.currentPage,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
    );
  }

  List<NoticeModel> get filteredNotices {
    if (filter == NoticeFilter.unread) {
      return notices.where((n) => !n.isRead).toList();
    }
    return notices;
  }

  List<NoticeModel> get paginatedNotices {
    return filteredNotices.take(currentPage * itemsPerPage).toList();
  }

  bool get hasMore => paginatedNotices.length < filteredNotices.length;

  int get unreadCount => notices.where((n) => !n.isRead).length;
}

class NoticesNotifier extends StateNotifier<NoticesState> {
  final NoticeRepository _repository;

  NoticesNotifier(this._repository) : super(const NoticesState()) {
    (_repository as NoticeRepositoryImpl).debugFailNext = true;
    fetchNotices();
  }

  Future<bool> fetchNotices({bool bypassDelay = false}) async {
    state = state.copyWith(
      isLoading: true,
      isInitialLoading: true,
      errorMessage: null,
      currentPage: 1,
    );
    try {
      final notices = await _repository.getNotices(bypassDelay: bypassDelay);
      state = state.copyWith(
        notices: notices,
        isLoading: false,
        isInitialLoading: false,
        errorMessage: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isInitialLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(
      currentPage: state.currentPage + 1,
      isLoadingMore: false,
    );
  }

  void setFilter(NoticeFilter filter) {
    state = state.copyWith(filter: filter, currentPage: 1);
  }

  Future<void> markAsRead(String id, {required Function(String) onError}) async {
    final index = state.notices.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final originalNotice = state.notices[index];
    if (originalNotice.isRead) return;

    final updatedNotices = state.notices.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();

    state = state.copyWith(notices: updatedNotices);

    try {
      await _repository.markAsRead(id);
    } catch (e) {
      final rolledBack = state.notices.map((n) {
        if (n.id == id) originalNotice;
        return n;
      }).toList();
      state = state.copyWith(notices: rolledBack);
      onError(e.toString());
    }
  }

  Future<void> markAsUnread(String id, {required Function(String) onError}) async {
    final index = state.notices.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final originalNotice = state.notices[index];
    if (!originalNotice.isRead) return;

    final updatedNotices = state.notices.map((n) {
      if (n.id == id) return n.copyWith(isRead: false);
      return n;
    }).toList();

    state = state.copyWith(notices: updatedNotices);

    try {
      await (_repository as NoticeRepositoryImpl).markAsUnread(id);
    } catch (e) {
      final rolledBack = state.notices.map((n) {
        if (n.id == id) originalNotice;
        return n;
      }).toList();
      state = state.copyWith(notices: rolledBack);
      onError(e.toString());
    }
  }

  Future<void> markAllRead({required Function(String) onError}) async {
    final originalNotices = List<NoticeModel>.from(state.notices);
    
    final updatedNotices = state.notices.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notices: updatedNotices);

    try {
      await _repository.markAllRead();
    } catch (e) {
      state = state.copyWith(notices: originalNotices);
      onError(e.toString());
    }
  }
}

final noticesProvider = StateNotifierProvider<NoticesNotifier, NoticesState>((ref) {
  final repo = ref.watch(noticeRepositoryProvider);
  return NoticesNotifier(repo);
});
