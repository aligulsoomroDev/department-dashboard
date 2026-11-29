import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failures.dart';
import '../data/notification_repository.dart';
import '../domain/notification_model.dart';
import '../../auth/presentation/auth_controller.dart';

final notificationsControllerProvider =
    StateNotifierProvider<NotificationsController, NotificationsState>((ref) {
      final repository = ref.watch(notificationRepositoryProvider);
      final authState = ref.watch(authControllerProvider);
      return NotificationsController(repository, authState.profile?.id);
    });

class NotificationsState {
  final bool isLoading;
  final List<NotificationModel> notifications;
  final String? errorMessage;

  const NotificationsState({
    this.isLoading = false,
    this.notifications = const [],
    this.errorMessage,
  });

  NotificationsState copyWith({
    bool? isLoading,
    List<NotificationModel>? notifications,
    String? errorMessage,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage,
    );
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;
}

class NotificationsController extends StateNotifier<NotificationsState> {
  final NotificationRepository _repository;
  final String? _userId;
  RealtimeChannel? _subscription;

  NotificationsController(this._repository, this._userId)
    : super(const NotificationsState()) {
    if (_userId != null) {
      loadNotifications();
      _initRealtimeSubscription();
    }
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final notifications = await _repository.fetchNotifications();
      state = state.copyWith(isLoading: false, notifications: notifications);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);
      final updated = state.notifications.map((n) {
        if (n.id == notificationId) {
          return NotificationModel(
            id: n.id,
            recipientId: n.recipientId,
            title: n.title,
            body: n.body,
            notificationType: n.notificationType,
            relatedId: n.relatedId,
            readAt: DateTime.now(),
            createdAt: n.createdAt,
          );
        }
        return n;
      }).toList();
      state = state.copyWith(notifications: updated);
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }

  void _initRealtimeSubscription() {
    if (_userId == null) return;
    _subscription = _repository.subscribeToNotifications(_userId, () {
      loadNotifications();
    });
  }

  @override
  void dispose() {
    _subscription?.unsubscribe();
    super.dispose();
  }
}
