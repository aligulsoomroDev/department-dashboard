import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../data/resource_repository.dart';
import '../domain/resource_model.dart';

final resourcesControllerProvider =
    StateNotifierProvider<ResourcesController, ResourcesState>((ref) {
      return ResourcesController(ref.watch(resourceRepositoryProvider));
    });

class ResourcesState {
  final bool isLoading;
  final List<ResourceModel> resources;
  final String? errorMessage;
  final String? successMessage;

  const ResourcesState({
    this.isLoading = false,
    this.resources = const [],
    this.errorMessage,
    this.successMessage,
  });

  ResourcesState copyWith({
    bool? isLoading,
    List<ResourceModel>? resources,
    String? errorMessage,
    String? successMessage,
  }) {
    return ResourcesState(
      isLoading: isLoading ?? this.isLoading,
      resources: resources ?? this.resources,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class ResourcesController extends StateNotifier<ResourcesState> {
  final ResourceRepository _repository;

  ResourcesController(this._repository) : super(const ResourcesState()) {
    loadResources();
  }

  Future<void> loadResources({String? subjectId, String? status}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final resources = await _repository.fetchResources(
        subjectId: subjectId,
        status: status,
      );
      state = state.copyWith(isLoading: false, resources: resources);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> uploadResource({
    required String title,
    required String? description,
    required String subjectNameOrId,
    required String department,
    required int semester,
    required Uint8List fileBytes,
    required String fileName,
    required String mimeType,
    required int fileSize,
  }) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      const allowedMimeTypes = [
        'application/pdf',
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'image/png',
        'image/jpeg',
      ];

      if (!allowedMimeTypes.contains(mimeType)) {
        throw Exception(
          'Unsupported file format. Allowed formats: PDF, PPTX, DOCX, PNG, JPG.',
        );
      }

      await _repository.uploadResource(
        title: title,
        description: description,
        subjectNameOrId: subjectNameOrId,
        department: department,
        semester: semester,
        fileBytes: fileBytes,
        fileName: fileName,
        mimeType: mimeType,
        fileSize: fileSize,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Resource uploaded successfully and awaiting approval.',
      );
      await loadResources();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<void> approveResource(String resourceId, String? note) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.approveResource(resourceId, note);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Resource approved successfully.',
      );
      await loadResources();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<void> rejectResource(String resourceId, String reason) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.rejectResource(resourceId, reason);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Resource rejected.',
      );
      await loadResources();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<void> deleteResource(String resourceId, String storagePath) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.deleteResource(resourceId, storagePath);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Resource deleted.',
      );
      await loadResources();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<String?> getSignedUrl(String storagePath) async {
    try {
      return await _repository.getSignedDownloadUrl(storagePath);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to generate download URL: ${AppErrorFormatter.format(e)}',
      );
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchSubjects() async {
    return await _repository.fetchSubjects();
  }
}
