import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../data/project_repository.dart';
import '../domain/project_model.dart';

final projectControllerProvider =
    StateNotifierProvider<ProjectController, ProjectState>((ref) {
      return ProjectController(ref.watch(projectRepositoryProvider));
    });

class ProjectState {
  final bool isLoading;
  final List<ProjectModel> projects;
  final String? errorMessage;
  final String? successMessage;

  const ProjectState({
    this.isLoading = false,
    this.projects = const [],
    this.errorMessage,
    this.successMessage,
  });

  ProjectState copyWith({
    bool? isLoading,
    List<ProjectModel>? projects,
    String? errorMessage,
    String? successMessage,
  }) {
    return ProjectState(
      isLoading: isLoading ?? this.isLoading,
      projects: projects ?? this.projects,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class ProjectController extends StateNotifier<ProjectState> {
  final ProjectRepository _repository;

  ProjectController(this._repository) : super(const ProjectState()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final projects = await _repository.fetchProjects();
      state = state.copyWith(isLoading: false, projects: projects);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
    }
  }

  Future<bool> createProject({
    required String title,
    required String description,
    required String objectives,
    required List<String> technologies,
    required int teamSize,
    required String category,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.createProject(
        title: title,
        description: description,
        objectives: objectives,
        technologies: technologies,
        teamSize: teamSize,
        category: category,
      );
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Project pitched and published successfully.',
      );
      await loadProjects();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppErrorFormatter.format(e),
      );
      return false;
    }
  }

  Future<bool> applyToProject(String projectId, String message) async {
    try {
      await _repository.applyToProject(projectId, message);
      state = state.copyWith(successMessage: 'Application submitted successfully.');
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: AppErrorFormatter.format(e));
      return false;
    }
  }
}
