import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/ajrak_header_accent.dart';
import '../../auth/presentation/auth_controller.dart';
import 'profile_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _semesterController = TextEditingController();
  final _batchController = TextEditingController();
  final _githubController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _portfolioController = TextEditingController();
  final _newSkillController = TextEditingController();
  String? _profileImageUrl;
  bool _initialized = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _semesterController.dispose();
    _batchController.dispose();
    _githubController.dispose();
    _linkedinController.dispose();
    _portfolioController.dispose();
    _newSkillController.dispose();
    super.dispose();
  }

  void _initFields(profile) {
    if (!_initialized && profile != null) {
      _fullNameController.text = profile.fullName;
      _usernameController.text = profile.username ?? '';
      _bioController.text = profile.bio ?? '';
      _semesterController.text = profile.semester?.toString() ?? '';
      _batchController.text = profile.batch ?? '';
      _githubController.text = profile.githubUrl ?? '';
      _linkedinController.text = profile.linkedinUrl ?? '';
      _portfolioController.text = profile.portfolioUrl ?? '';
      _profileImageUrl = profile.profileImage;
      _initialized = true;

      Future.microtask(() {
        ref.read(profileControllerProvider.notifier).loadUserData(profile.id);
      });
    }
  }

  void _pickAndUploadImage(String userId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.isNotEmpty && result.files.first.bytes != null) {
      final file = result.files.first;
      final url = await ref
          .read(profileControllerProvider.notifier)
          .uploadImage(userId, file.bytes!, file.name);
      if (url != null) {
        setState(() {
          _profileImageUrl = url;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile image uploaded! Click Save to update.'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;
    final profileState = ref.watch(profileControllerProvider);

    _initFields(profile);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ResponsiveScaffold(
      title: 'Profile & Skills Management',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card with Avatar
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  const AjrakHeaderAccent(height: 5),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: AppColors.primaryNavy,
                              backgroundImage: _profileImageUrl != null
                                  ? NetworkImage(_profileImageUrl!)
                                  : null,
                              child: _profileImageUrl == null
                                  ? Text(
                                      profile.fullName.isNotEmpty
                                          ? profile.fullName[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontSize: 36,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircleAvatar(
                                backgroundColor: AppColors.secondaryTeal,
                                radius: 18,
                                child: IconButton(
                                  icon: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                  onPressed: () => _pickAndUploadImage(profile.id),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profile.fullName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(
                            profile.role.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: AppColors.secondaryTeal,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Profile Edit Form Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Personal & Academic Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _bioController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Bio / About Me',
                        prefixIcon: Icon(Icons.description),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _semesterController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Semester',
                              prefixIcon: Icon(Icons.school),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _batchController,
                            decoration: const InputDecoration(
                              labelText: 'Batch (e.g. 2021-2025)',
                              prefixIcon: Icon(Icons.date_range),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Professional & Social Links',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _githubController,
                      decoration: const InputDecoration(
                        labelText: 'GitHub URL',
                        prefixIcon: Icon(Icons.code),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _linkedinController,
                      decoration: const InputDecoration(
                        labelText: 'LinkedIn URL',
                        prefixIcon: Icon(Icons.work),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _portfolioController,
                      decoration: const InputDecoration(
                        labelText: 'Portfolio Website',
                        prefixIcon: Icon(Icons.language),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: profileState.isLoading
                          ? null
                          : () async {
                              final success = await ref
                                  .read(profileControllerProvider.notifier)
                                  .updateProfile(
                                    userId: profile.id,
                                    fullName: _fullNameController.text.trim(),
                                    username: _usernameController.text.trim().isEmpty ? null : _usernameController.text.trim(),
                                    bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
                                    semester: int.tryParse(_semesterController.text.trim()),
                                    batch: _batchController.text.trim().isEmpty ? null : _batchController.text.trim(),
                                    githubUrl: _githubController.text.trim().isEmpty ? null : _githubController.text.trim(),
                                    linkedinUrl: _linkedinController.text.trim().isEmpty ? null : _linkedinController.text.trim(),
                                    portfolioUrl: _portfolioController.text.trim().isEmpty ? null : _portfolioController.text.trim(),
                                    profileImage: _profileImageUrl,
                                  );
                              if (success && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profile saved successfully!'),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Save Profile Changes'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Skills Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Skills & Proficiencies',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _newSkillController,
                            decoration: const InputDecoration(
                              labelText: 'Add Skill (e.g. Flutter, Python)',
                              prefixIcon: Icon(Icons.bolt),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            if (_newSkillController.text.trim().isEmpty) return;
                            await ref
                                .read(profileControllerProvider.notifier)
                                .addSkill(
                                  profile.id,
                                  _newSkillController.text.trim(),
                                  'general',
                                );
                            _newSkillController.clear();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryTeal,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: profileState.userSkills.map((us) {
                        final skill = us['skills'] as Map<String, dynamic>?;
                        final skillName = skill?['name'] as String? ?? 'Skill';
                        return Chip(
                          label: Text(skillName),
                          backgroundColor: AppColors.accentLightBlue.withValues(alpha: 0.2),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => ref
                              .read(profileControllerProvider.notifier)
                              .removeSkill(profile.id, us['id'] as String),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
