import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'notifications_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsControllerProvider);

    return ResponsiveScaffold(
      title: 'Realtime Notifications',
      body: state.isLoading && state.notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.notifications.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.notifications_none_outlined,
              title: 'No Notifications Yet',
              message: 'Updates regarding announcements and resource submissions will appear here in real time.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.notifications.length,
              itemBuilder: (context, index) {
                final notification = state.notifications[index];
                return Card(
                  elevation: notification.isRead ? 0 : 2,
                  color: notification.isRead
                      ? AppColors.surfaceWhite
                      : AppColors.secondaryTeal.withValues(alpha: 0.06),
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: notification.isRead
                          ? AppColors.cardBorder
                          : AppColors.secondaryTeal.withValues(alpha: 0.3),
                      width: notification.isRead ? 1 : 1.5,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _getNotificationColor(
                          notification.notificationType,
                        ).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getNotificationIcon(notification.notificationType),
                        color: _getNotificationColor(
                          notification.notificationType,
                        ),
                      ),
                    ),
                    title: Text(
                      notification.title,
                      style: TextStyle(
                        fontWeight: notification.isRead
                            ? FontWeight.normal
                            : FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text(
                          notification.body,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatTimestamp(notification.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    trailing: !notification.isRead
                        ? IconButton(
                            icon: const Icon(
                              Icons.mark_email_read,
                              color: AppColors.secondaryTeal,
                            ),
                            onPressed: () => ref
                                .read(notificationsControllerProvider.notifier)
                                .markAsRead(notification.id),
                            tooltip: 'Mark as Read',
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'announcement':
        return Icons.campaign;
      case 'resource_approval':
        return Icons.check_circle;
      case 'resource_rejection':
        return Icons.cancel;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'announcement':
        return Colors.orange.shade800;
      case 'resource_approval':
        return AppColors.success;
      case 'resource_rejection':
        return AppColors.error;
      default:
        return AppColors.primaryNavy;
    }
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }
}
