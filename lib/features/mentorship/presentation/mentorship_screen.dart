import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'mentorship_controller.dart';
import '../../auth/presentation/auth_controller.dart';

class MentorshipScreen extends ConsumerStatefulWidget {
  const MentorshipScreen({super.key});

  @override
  ConsumerState<MentorshipScreen> createState() => _MentorshipScreenState();
}

class _MentorshipScreenState extends ConsumerState<MentorshipScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final _mentorIdController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    _mentorIdController.dispose();
    super.dispose();
  }

  void _showRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Request Mentorship',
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
                controller: _mentorIdController,
                decoration: const InputDecoration(
                  labelText: 'Mentor User ID (UUID)',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject / Topic',
                  prefixIcon: Icon(Icons.subject),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Message / Goals',
                  prefixIcon: Icon(Icons.message),
                ),
                maxLines: 3,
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
                  .read(mentorshipControllerProvider.notifier)
                  .createRequest(
                    mentorId: _mentorIdController.text.trim(),
                    subject: _subjectController.text.trim(),
                    message: _messageController.text.trim(),
                  );
              if (success && dialogContext.mounted) {
                _mentorIdController.clear();
                _subjectController.clear();
                _messageController.clear();
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mentorshipControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final currentUserId = authState.profile?.id;

    return ResponsiveScaffold(
      title: 'Mentorship Hub',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () => _showRequestDialog(context),
              icon: const Icon(Icons.school),
              label: const Text('Request New Mentorship'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryNavy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: state.isLoading && state.requests.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.requests.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.people_outline,
                      title: 'No Mentorship Requests',
                      message: 'Request guidance from teachers, seniors, or alumni.',
                      onAction: () => _showRequestDialog(context),
                      actionLabel: 'Request Mentor',
                    )
                  : ListView.builder(
                      itemCount: state.requests.length,
                      itemBuilder: (context, index) {
                        final req = state.requests[index];
                        final isMentor = req.mentorId == currentUserId;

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
                                    Text(
                                      req.subject,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: AppColors.primaryNavy,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        req.status.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      backgroundColor: req.status == 'accepted'
                                          ? AppColors.success
                                          : (req.status == 'rejected'
                                                ? AppColors.error
                                                : AppColors.warning),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isMentor
                                      ? 'Student: ${req.studentName}'
                                      : 'Mentor ID: ${req.mentorId}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  req.message,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (isMentor && req.status == 'pending') ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () => ref
                                            .read(
                                              mentorshipControllerProvider
                                                  .notifier,
                                            )
                                            .updateStatus(req.id, 'rejected'),
                                        child: const Text(
                                          'Decline',
                                          style: TextStyle(
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () => ref
                                            .read(
                                              mentorshipControllerProvider
                                                  .notifier,
                                            )
                                            .updateStatus(req.id, 'accepted'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.secondaryTeal,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Accept'),
                                      ),
                                    ],
                                  ),
                                ],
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
