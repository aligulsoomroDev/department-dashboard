import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'resources_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import 'url_launcher_helper.dart';

class ResourcesScreen extends ConsumerStatefulWidget {
  const ResourcesScreen({super.key});

  @override
  ConsumerState<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends ConsumerState<ResourcesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(resourcesControllerProvider.notifier).loadResources(),
    );
  }

  void _showUploadDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final subjectController = TextEditingController();
    PlatformFile? selectedFile;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Upload Resource',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Resource Title',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subjectController,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Subject Name or ID (e.g. Mathematics)',
                    prefixIcon: Icon(Icons.subject),
                    helperText: 'Type subject name or ID text',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: [
                        'pdf',
                        'pptx',
                        'docx',
                        'png',
                        'jpg',
                        'jpeg',
                      ],
                      withData: true,
                    );
                    if (result != null && result.files.isNotEmpty) {
                      setDialogState(() {
                        selectedFile = result.files.first;
                      });
                    }
                  },
                  icon: const Icon(Icons.attach_file),
                  label: Text(
                    selectedFile == null
                        ? 'Select File (PDF, PPTX, DOCX, PNG, JPG)'
                        : 'Selected: ${selectedFile!.name}',
                    overflow: TextOverflow.ellipsis,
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
              onPressed: selectedFile == null ||
                      selectedFile!.bytes == null ||
                      subjectController.text.trim().isEmpty
                  ? null
                  : () async {
                      final authState = ref.read(authControllerProvider);
                      final profile = authState.profile;
                      if (profile == null) return;

                      final success = await ref
                          .read(resourcesControllerProvider.notifier)
                          .uploadResource(
                            title: titleController.text.trim(),
                            description: descriptionController.text.trim(),
                            subjectNameOrId: subjectController.text.trim(),
                            department: profile.department,
                            semester: profile.semester ?? 1,
                            fileBytes: selectedFile!.bytes!,
                            fileName: selectedFile!.name,
                            mimeType: _getMimeType(selectedFile!.extension),
                            fileSize: selectedFile!.size,
                          );

                      if (success && dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                    },
              child: const Text('Upload'),
            ),
          ],
        ),
      ),
    );
  }

  String _getMimeType(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resourcesControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final userRole = authState.profile?.role ?? 'student';

    return ResponsiveScaffold(
      title: 'Academic Resources',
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
            child: state.isLoading && state.resources.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.resources.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.folder_open_outlined,
                    title: 'No Academic Resources Available',
                    message: 'Resources uploaded by Students and Teachers will appear here after approval.',
                    onAction: () => _showUploadDialog(context),
                    actionLabel: 'Upload Resource',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.resources.length,
                    itemBuilder: (context, index) {
                      final resource = state.resources[index];
                      final isApproved = resource.status == 'approved';
                      final isPending = resource.status == 'pending';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isApproved
                                  ? AppColors.success.withValues(alpha: 0.1)
                                  : (isPending
                                        ? AppColors.warning.withValues(
                                            alpha: 0.1,
                                          )
                                        : AppColors.error.withValues(
                                            alpha: 0.1,
                                          )),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getFileIcon(resource.mimeType),
                              color: isApproved
                                  ? AppColors.success
                                  : (isPending
                                        ? AppColors.warning
                                        : AppColors.error),
                              size: 28,
                            ),
                          ),
                          title: Text(
                            resource.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (resource.description != null &&
                                  resource.description!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  resource.description!,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                'File: ${resource.originalFilename} (${(resource.fileSize / 1024).toStringAsFixed(1)} KB)',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Chip(
                                label: Text(
                                  resource.status.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: isApproved
                                    ? AppColors.success
                                    : (isPending
                                          ? AppColors.warning
                                          : AppColors.error),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isApproved)
                                IconButton(
                                  icon: const Icon(
                                    Icons.download,
                                    color: AppColors.secondaryTeal,
                                  ),
                                  onPressed: () async {
                                    final url = await ref
                                        .read(
                                          resourcesControllerProvider.notifier,
                                        )
                                        .getSignedUrl(resource.storagePath);
                                    if (url != null) {
                                      launchUrlExternal(url);
                                    }
                                  },
                                  tooltip: 'Download File',
                                ),
                              if ((userRole == 'teacher' ||
                                      userRole == 'chairperson' ||
                                      userRole == 'cr') &&
                                  isPending) ...[
                                IconButton(
                                  icon: const Icon(
                                    Icons.check_circle,
                                    color: AppColors.success,
                                  ),
                                  onPressed: () => ref
                                      .read(
                                        resourcesControllerProvider.notifier,
                                      )
                                      .approveResource(
                                        resource.id,
                                        'Approved by $userRole',
                                      ),
                                  tooltip: 'Approve',
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: AppColors.error,
                                  ),
                                  onPressed: () => ref
                                      .read(
                                        resourcesControllerProvider.notifier,
                                      )
                                      .rejectResource(
                                        resource.id,
                                        'Does not meet guidelines',
                                      ),
                                  tooltip: 'Reject',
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
    );
  }

  IconData _getFileIcon(String mimeType) {
    if (mimeType.contains('pdf')) {
      return Icons.picture_as_pdf;
    }
    if (mimeType.contains('presentation') || mimeType.contains('powerpoint')) {
      return Icons.slideshow;
    }
    if (mimeType.contains('word')) {
      return Icons.description;
    }
    if (mimeType.contains('image')) {
      return Icons.image;
    }
    return Icons.insert_drive_file;
  }
}
