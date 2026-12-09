// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'notices_provider.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_skeleton.dart';
import '../../../core/widgets/custom_toast.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final ValueChanged<Locale> onLocaleChanged;

  const NoticesScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
    required this.onLocaleChanged,
  });

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final Set<String> _expandedIds = {};
  bool _hasShownInitialErrorToast = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noticesProvider);
    final notifier = ref.read(noticesProvider.notifier);
    final isBangla = context.locale.languageCode == 'bn';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (state.errorMessage != null && state.notices.isEmpty && !_hasShownInitialErrorToast) {
      _hasShownInitialErrorToast = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        CustomToast.show(
          context,
          message: 'error_loading'.tr(),
          type: ToastType.error,
          retryLabel: 'retry'.tr(),
          onRetry: () async {
            final success = await notifier.fetchNotices();
            if (!mounted) return;
            if (success) {
              CustomToast.show(
                context,
                message: 'notices_loaded_successfully'.tr(),
                type: ToastType.success,
              );
            }
          },
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
              child: Text(
                'AJ',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'student_name'.tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (state.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${state.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'student_dept'.tr(),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      fontWeight: FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Text(
              isBangla ? 'EN' : 'বাং',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            tooltip: 'Toggle Language',
            onPressed: () {
              if (isBangla) {
                widget.onLocaleChanged(const Locale('en'));
              } else {
                widget.onLocaleChanged(const Locale('bn'));
              }
            },
          ),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('all'.tr()),
                        selected: state.filter == NoticeFilter.all,
                        onSelected: (selected) {
                          if (selected) notifier.setFilter(NoticeFilter.all);
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('${'unread'.tr()} (${state.unreadCount})'),
                        selected: state.filter == NoticeFilter.unread,
                        onSelected: (selected) {
                          if (selected) notifier.setFilter(NoticeFilter.unread);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                if (state.unreadCount > 0)
                  Flexible(
                    child: TextButton.icon(
                      onPressed: () {
                        notifier.markAllRead(
                          onError: (msg) {
                            CustomToast.show(
                              context,
                              message: 'failed_to_update'.tr(),
                              type: ToastType.error,
                              retryLabel: 'retry'.tr(),
                              onRetry: () => notifier.markAllRead(onError: (_) {}),
                            );
                          },
                        );
                      },
                      icon: const Icon(Icons.done_all, size: 18),
                      label: Text(
                        'mark_all_read'.tr(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final success = await notifier.fetchNotices();
                if (!mounted) return;
                if (success) {
                  CustomToast.show(
                    context,
                    message: 'notices_loaded_successfully'.tr(),
                    type: ToastType.success,
                  );
                }
              },
              child: _buildBody(state, notifier),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(NoticesState state, NoticesNotifier notifier) {
    if (state.isInitialLoading) {
      return ListView.builder(
        itemCount: 10,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) => const NoticeSkeletonCard(),
      );
    }

    if (state.errorMessage != null && state.notices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_rounded, size: 64, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'error_loading'.tr(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'error_loading_subtitle'.tr(),
                style: TextStyle(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  final success = await notifier.fetchNotices();
                  if (!mounted) return;
                  if (success) {
                    CustomToast.show(
                      context,
                      message: 'notices_loaded_successfully'.tr(),
                      type: ToastType.success,
                    );
                  }
                },
                icon: const Icon(Icons.refresh_rounded),
                label: Text('retry'.tr()),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final paginatedNotices = state.paginatedNotices;

    if (paginatedNotices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'all_caught_up'.tr(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'all_caught_up_subtitle'.tr(),
                style: TextStyle(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: paginatedNotices.length + (state.hasMore ? 1 : 0),
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        if (index == paginatedNotices.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: state.isLoadingMore
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : OutlinedButton(
                      onPressed: () => notifier.loadMore(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('load_more'.tr()),
                    ),
            ),
          );
        }

        final notice = paginatedNotices[index];
        final isExpanded = _expandedIds.contains(notice.id);
        final isBangla = context.locale.languageCode == 'bn';

        return Dismissible(
          key: Key(notice.id),
          background: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.mark_email_read_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text('mark_read'.tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          secondaryBackground: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('mark_read'.tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Icons.mark_email_read_rounded, color: Colors.white),
              ],
            ),
          ),
          confirmDismiss: (direction) async {
            if (!notice.isRead) {
              await notifier.markAsRead(notice.id, onError: (_) {});
              if (!context.mounted) return false;
              CustomToast.show(
                context,
                message: 'notice_marked_read'.tr(),
                type: ToastType.success,
                retryLabel: 'undo'.tr(),
                onRetry: () {
                  notifier.markAsUnread(notice.id, onError: (_) {});
                },
              );
            }
            return false;
          },
          child: NoticeCard(
            notice: notice,
            isExpanded: isExpanded,
            isBangla: isBangla,
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedIds.remove(notice.id);
                } else {
                  _expandedIds.add(notice.id);
                  if (!notice.isRead) {
                    notifier.markAsRead(
                      notice.id,
                      onError: (msg) {
                        CustomToast.show(
                          context,
                          message: 'failed_to_update'.tr(),
                          type: ToastType.error,
                          retryLabel: 'retry'.tr(),
                          onRetry: () => notifier.markAllRead(onError: (_) {}),
                        );
                      },
                    );
                  }
                }
              });
            },
          ),
        );
      },
    );
  }
}
