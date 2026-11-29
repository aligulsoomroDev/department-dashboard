import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../data/announcement_repository.dart';
import '../domain/announcement_model.dart';

final announcementsControllerProvider =
    StateNotifierProvider<AnnouncementsController, AnnouncementsState>((ref) {
      return AnnouncementsController(ref.watch(announcementRepositoryProvider));
    });

class AnnouncementsState {
  final bool isLoading;
  final List<AnnouncementModel> announcements;
  final String? errorMessage;
  final String? successMessage;

  const AnnouncementsState({
    this.isLoading = false,
    this.announcements = const [],
    this.errorMessage,
    this.successMessage,
  });

  AnnouncementsState copyWith({
    bool? isLoading,
    List<AnnouncementModel>? announcements,
    String? errorMessage,
    String? successMessage,
  }) {
    return AnnouncementsState(
      isLoading: isLoading ?? this.isLoading,
      announcements: announcements ?? this.announcements,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class AnnouncementsController extends StateNotifier<AnnouncementsState> {
  final AnnouncementRepository _repository;

  AnnouncementsController(this._repository)
    : super(const AnnouncementsState()) {
    loadAnnouncements();
  }

  Future<void> loadAnnouncements() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final announcements = await _repository.fetchAnnouncements();
      state = state.copyWith(isLoading: false, announcements: announcements);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> createAnnouncement({
    required String title,
    required String body,
    required String audience,
    String? classId,
    String? subjectId,
  }) async {
    if (title.isEmpty || body.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter both title and content for the announcement.',
      );
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      await _repository.createAnnouncement(
        title: title,
        body: body,
        audience: audience,
        classId: classId,
        subjectId: subjectId,
      );
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Announcement published successfully.',
      );
      await loadAnnouncements();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<void> deleteAnnouncement(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.deleteAnnouncement(id);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Announcement deleted successfully.',
      );
      await loadAnnouncements();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }
}
