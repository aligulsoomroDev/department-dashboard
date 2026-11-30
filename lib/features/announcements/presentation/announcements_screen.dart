import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'announcements_controller.dart';
import '../../auth/presentation/auth_controller.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    String audience = 'department';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Post Announcement',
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
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Announcement Content',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: audience,
                  decoration: const InputDecoration(
                    labelText: 'Audience Target',
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'department',
                      child: Text('Department-wide'),
                    ),
                    DropdownMenuItem(
                      value: 'class',
                      child: Text('Class Specific'),
                    ),
                    DropdownMenuItem(
                      value: 'subject',
                      child: Text('Subject Specific'),
                    ),
                    DropdownMenuItem(value: 'all', child: Text('All Users')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => audience = val);
                    }
                  },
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
                final success = await ref
                    .read(announcementsControllerProvider.notifier)
                    .createAnnouncement(
                      title: titleController.text.trim(),
                      body: bodyController.text.trim(),
                      audience: audience,
                    );
                if (success && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(announcementsControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final role = authState.profile?.role ?? 'student';
    final canPost = role == 'teacher' || role == 'chairperson' || role == 'cr';

    return ResponsiveScaffold(
      title: 'Department Announcements',
      body: Column(
        children: [
          if (state.errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.error.withValues(alpha: 0.1),
              child: Text(
                state.errorMessage!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          if (state.successMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.success.withValues(alpha: 0.1),
              child: Text(
                state.successMessage!,
                style: const TextStyle(color: AppColors.success),
              ),
            ),
          Expanded(
            child: state.isLoading && state.announcements.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.announcements.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.campaign_outlined,
                    title: 'No Announcements Yet',
                    message: 'Announcements published by Teachers and Department Leadership will appear here.',
                    onAction: canPost
                        ? () => _showCreateDialog(context, ref)
                        : null,
                    actionLabel: canPost ? 'Post Announcement' : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.announcements.length,
                    itemBuilder: (context, index) {
                      final item = state.announcements[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: AppColors.secondaryTeal,
                                    backgroundImage: item.authorImage != null
                                        ? NetworkImage(item.authorImage!)
                                        : null,
                                    child: item.authorImage == null
                                        ? Text(
                                            item.authorName.isNotEmpty
                                                ? item.authorName[0].toUpperCase()
                                                : 'U',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.authorName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          item.authorRole.toUpperCase(),
                                          style: const TextStyle(
                                            color: AppColors.secondaryTeal,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      item.audience.toUpperCase(),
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
                              const SizedBox(height: 14),
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryNavy,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item.body,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Published: ${item.publishedAt.toLocal().toString().split('.').first}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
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
    );
  }
}
