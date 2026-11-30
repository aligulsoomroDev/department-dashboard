import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../data/mentorship_repository.dart';
import '../domain/mentorship_model.dart';

final mentorshipControllerProvider =
    StateNotifierProvider<MentorshipController, MentorshipState>((ref) {
      return MentorshipController(ref.watch(mentorshipRepositoryProvider));
    });

class MentorshipState {
  final bool isLoading;
  final List<MentorshipModel> requests;
  final String? errorMessage;
  final String? successMessage;

  const MentorshipState({
    this.isLoading = false,
    this.requests = const [],
    this.errorMessage,
    this.successMessage,
  });

  MentorshipState copyWith({
    bool? isLoading,
    List<MentorshipModel>? requests,
    String? errorMessage,
    String? successMessage,
  }) {
    return MentorshipState(
      isLoading: isLoading ?? this.isLoading,
      requests: requests ?? this.requests,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class MentorshipController extends StateNotifier<MentorshipState> {
  final MentorshipRepository _repository;

  MentorshipController(this._repository) : super(const MentorshipState()) {
    loadRequests();
  }

  Future<void> loadRequests() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final requests = await _repository.fetchRequests();
      state = state.copyWith(isLoading: false, requests: requests);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> createRequest({
    required String mentorId,
    required String subject,
    required String message,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.createRequest(
        mentorId: mentorId,
        subject: subject,
        message: message,
      );
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Mentorship request sent successfully.',
      );
      await loadRequests();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<void> updateStatus(String requestId, String status) async {
    try {
      await _repository.updateStatus(requestId, status);
      state = state.copyWith(successMessage: 'Request status updated to $status.');
      await loadRequests();
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
    }
  }
}
