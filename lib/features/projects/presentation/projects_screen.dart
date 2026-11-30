import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'project_controller.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _objectivesController = TextEditingController();
  final _techController = TextEditingController();
  final _teamSizeController = TextEditingController(text: '4');
  String _category = 'software';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _objectivesController.dispose();
    _techController.dispose();
    _teamSizeController.dispose();
    super.dispose();
  }

  void _showCreateProjectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Pitch New Project',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryNavy,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Project Title',
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _objectivesController,
                decoration: const InputDecoration(
                  labelText: 'Objectives',
                  prefixIcon: Icon(Icons.flag),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _techController,
                decoration: const InputDecoration(
                  labelText: 'Technologies (comma separated)',
                  prefixIcon: Icon(Icons.code),
                  helperText: 'e.g. Flutter, Supabase, Python',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _teamSizeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Team Size',
                  prefixIcon: Icon(Icons.group),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final techList = _techController.text
                  .split(',')
                  .map((t) => t.trim())
                  .where((t) => t.isNotEmpty)
                  .toList();

              final success = await ref
                  .read(projectControllerProvider.notifier)
                  .createProject(
                    title: _titleController.text.trim(),
                    description: _descriptionController.text.trim(),
                    objectives: _objectivesController.text.trim(),
                    technologies: techList,
                    teamSize: int.tryParse(_teamSizeController.text.trim()) ?? 4,
                    category: _category,
                  );

              if (success && dialogContext.mounted) {
                _titleController.clear();
                _descriptionController.clear();
                _objectivesController.clear();
                _techController.clear();
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Publish Pitch'),
          ),
        ],
      ),
    );
  }

  void _showApplyDialog(BuildContext context, String projectId) {
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Join Project',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryNavy,
          ),
        ),
        content: TextField(
          controller: messageController,
          decoration: const InputDecoration(
            labelText: 'Why do you want to join? (Message)',
            prefixIcon: Icon(Icons.message),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await ref
                  .read(projectControllerProvider.notifier)
                  .applyToProject(projectId, messageController.text.trim());
              if (success && dialogContext.mounted) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Application submitted successfully!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Submit Application'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectControllerProvider);

    return ResponsiveScaffold(
      title: 'Project Collaboration Hub',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () => _showCreateProjectDialog(context),
              icon: const Icon(Icons.rocket_launch),
              label: const Text('Pitch New Project Team'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryNavy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: state.isLoading && state.projects.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.projects.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.work_outline,
                      title: 'No Active Projects',
                      message: 'Pitch a project idea to recruit student collaborators.',
                      onAction: () => _showCreateProjectDialog(context),
                      actionLabel: 'Pitch Project',
                    )
                  : ListView.builder(
                      itemCount: state.projects.length,
                      itemBuilder: (context, index) {
                        final proj = state.projects[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.cardBorder),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        proj.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: AppColors.primaryNavy,
                                        ),
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        proj.status.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      backgroundColor: AppColors.secondaryTeal,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lead by: ${proj.creatorName}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  proj.description,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: proj.technologies.map((tech) {
                                    return Chip(
                                      label: Text(tech),
                                      backgroundColor:
                                          AppColors.accentLightBlue.withValues(
                                            alpha: 0.2,
                                          ),
                                      labelStyle: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primaryNavy,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _showApplyDialog(context, proj.id),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.secondaryTeal,
                                      foregroundColor: Colors.white,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Apply to Join'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
