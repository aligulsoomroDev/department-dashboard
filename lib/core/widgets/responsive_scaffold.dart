import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/notifications/presentation/notifications_controller.dart';
import 'ajrak_header_accent.dart';

class ResponsiveScaffold extends ConsumerWidget {
  final Widget body;
  final String title;

  const ResponsiveScaffold({
    super.key,
    required this.body,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationState = ref.watch(notificationsControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;
    final isDesktop = MediaQuery.of(context).size.width > 800;

    if (isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            const AjrakHeaderAccent(height: 5),
            Expanded(
              child: Row(
                children: [
                  // Desktop Sidebar
                  Container(
                    width: 250,
                    color: AppColors.primaryNavy,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.school,
                                color: AppColors.accentLightBlue,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'DepartmentConnect',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'Software Engineering',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(color: Colors.white24, height: 1),
                        const SizedBox(height: 12),
                        _buildSidebarItem(
                          context,
                          icon: Icons.dashboard,
                          label: 'Dashboard',
                          route: '/dashboard',
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.announcement,
                          label: 'Announcements',
                          route: '/announcements',
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.folder,
                          label: 'Resources',
                          route: '/resources',
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.notifications,
                          label: 'Notifications',
                          route: '/notifications',
                          badgeCount: notificationState.unreadCount,
                        ),
                        const Spacer(),
                        if (profile != null) ...[
                          const Divider(color: Colors.white24, height: 1),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.secondaryTeal,
                                  child: Text(
                                    profile.fullName.isNotEmpty
                                        ? profile.fullName[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.fullName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        profile.role.toUpperCase(),
                                        style: const TextStyle(
                                          color: AppColors.accentLightBlue,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.logout,
                                    color: Colors.white70,
                                    size: 20,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(authControllerProvider.notifier)
                                        .signOut();
                                    if (context.mounted) context.go('/login');
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Main Desktop Body Content
                  Expanded(
                    child: Scaffold(
                      appBar: AppBar(
                        title: Text(title),
                        automaticallyImplyLeading: false,
                      ),
                      body: body,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile View
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () => context.go('/notifications'),
              ),
              if (notificationState.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${notificationState.unreadCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const AjrakHeaderAccent(height: 4),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getSelectedIndex(context),
        onTap: (index) => _onBottomNavTapped(context, index),
        selectedItemColor: AppColors.primaryNavy,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.announcement),
            label: 'Announcements',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Resources'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
    int badgeCount = 0,
  }) {
    final location = GoRouterState.of(context).matchedLocation;
    final isSelected = location == route;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppColors.accentLightBlue : Colors.white70,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: badgeCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      selected: isSelected,
      onTap: () => context.go(route),
    );
  }

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location == '/announcements') return 1;
    if (location == '/resources') return 2;
    if (location == '/notifications') return 3;
    return 0; // Dashboard
  }

  void _onBottomNavTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/announcements');
        break;
      case 2:
        context.go('/resources');
        break;
      case 3:
        context.go('/notifications');
        break;
    }
  }
}
