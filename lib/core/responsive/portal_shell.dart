import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../settings/app_settings_provider.dart';
import '../theme/app_colors.dart';
import '../theme/liquid_glass.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/change_password_dialog.dart';
import '../../features/notifications/presentation/notifications_dialog.dart';
import '../../features/staff/presentation/apply_leave_dialog.dart';
import '../../features/academics/presentation/class_hub_screen.dart';
import '../../features/examinations/presentation/marks_entry_dialog.dart';
import '../widgets/swiss_science_school_logo.dart';
import 'responsive_layout.dart';

class NavItem {
  final String label;
  final IconData icon;
  final String route;
  final List<UserRole>? permittedRoles;

  const NavItem({
    required this.label,
    required this.icon,
    required this.route,
    this.permittedRoles,
  });
}

class PortalShell extends ConsumerStatefulWidget {
  final Widget child;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  const PortalShell({
    super.key,
    required this.child,
    this.selectedIndex = 0,
    this.onDestinationSelected,
  });

  @override
  ConsumerState<PortalShell> createState() => _PortalShellState();
}

class _PortalShellState extends ConsumerState<PortalShell> {
  int _currentIndex = 0;
  bool _isSidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.selectedIndex;
  }

  List<NavItem> _getNavItemsForRole(UserRole? role) {
    final allItems = [
      const NavItem(
        label: 'Dashboard',
        icon: Icons.dashboard_rounded,
        route: '/dashboard',
        permittedRoles: null, // Always available for all roles
      ),
      const NavItem(
        label: 'Admissions & Students',
        icon: Icons.people_alt_rounded,
        route: '/students',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.admissionsOfficer,
        ],
      ),
      const NavItem(
        label: 'Academics & Attendance',
        icon: Icons.menu_book_rounded,
        route: '/academics',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.examinationController,
        ],
      ),
      const NavItem(
        label: 'Examinations & Marks',
        icon: Icons.assessment_rounded,
        route: '/examinations',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.examinationController,
        ],
      ),
      const NavItem(
        label: 'Fees & Accounts',
        icon: Icons.account_balance_wallet_rounded,
        route: '/finance',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.accountant,
        ],
      ),
      const NavItem(
        label: 'Staff & Payroll',
        icon: Icons.badge_rounded,
        route: '/staff',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.accountant,
        ],
      ),
      const NavItem(
        label: 'Library Management',
        icon: Icons.local_library_rounded,
        route: '/library',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.librarian,
        ],
      ),
      const NavItem(
        label: 'Transport & Fleet',
        icon: Icons.directions_bus_rounded,
        route: '/transport',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
          UserRole.transportManager,
        ],
      ),
      const NavItem(
        label: 'System & Audit Logs',
        icon: Icons.admin_panel_settings_rounded,
        route: '/audit',
        permittedRoles: [
          UserRole.owner,
          UserRole.principal,
        ],
      ),
    ];

    if (role == null) return [allItems.first];

    return allItems.where((item) {
      if (item.permittedRoles == null) return true;
      return item.permittedRoles!.contains(role);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final user = authState.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navItems = _getNavItemsForRole(user?.role);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
          image: DecorationImage(
            image: const NetworkImage(
              'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&q=80&w=2000',
            ),
            fit: BoxFit.cover,
            opacity: isDark ? 0.05 : 0.03,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Liquid Glass Top Navigation Bar
              _buildTopBar(context, user, themeMode, isDark),

              // Main Workspace: Sidebar + Content
              Expanded(
                child: Row(
                  children: [
                    // Desktop / Tablet Glass Sidebar
                    if (isDesktop) _buildDesktopSidebar(context, user, themeMode, navItems, isDark),

                    // Active Screen View
                    Expanded(
                      child: widget.child,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      drawer: isDesktop ? null : _buildMobileDrawer(navItems, isDark),
      bottomNavigationBar: null,
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    dynamic user,
    ThemeMode themeMode,
    bool isDark,
  ) {
    final schoolConfig = ref.watch(schoolConfigProvider);
    return LiquidGlassContainer(
      borderRadius: 0,
      borderWidth: 0,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      surfaceColor: isDark
          ? AppColors.darkGlassSurface.withAlpha(220)
          : AppColors.lightGlassSurface.withAlpha(240),
      child: Row(
        children: [
          // Slidebar Toggle Button - Placed BEFORE the School Logo on all devices
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded, size: 22),
              tooltip: 'Toggle Navigation Sidebar',
              onPressed: () {
                if (ResponsiveLayout.isDesktop(ctx)) {
                  setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
                } else {
                  Scaffold.of(ctx).openDrawer();
                }
              },
            ),
          ),
          const SizedBox(width: 4),

          // School Crest & Branding Logo
          const SwissScienceSchoolLogo(size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              schoolConfig.schoolName,
              style: TextStyle(
                fontSize: ResponsiveLayout.isMobile(context) ? 13 : 15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 4),

          // Notifications Bell Icon
          IconButton(
            tooltip: 'Notifications',
            icon: const Badge(
              label: Text('3'),
              backgroundColor: AppColors.error,
              child: Icon(
                Icons.notifications_outlined,
                size: 20,
              ),
            ),
            onPressed: () {
              NotificationsDialog.show(context);
            },
          ),
          const SizedBox(width: 4),

          // User Profile Avatar with Integrated Theme Switcher & Logout
          if (user != null) ...[
            PopupMenuButton<String>(
              offset: const Offset(0, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: user.role.color.withAlpha(40),
                child: Text(
                  user.name.substring(0, 1),
                  style: TextStyle(
                    color: user.role.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        user.email,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Divider(),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'change_password',
                  child: const Row(
                    children: [
                      Icon(Icons.lock_reset_rounded, size: 18, color: AppColors.primaryLight),
                      SizedBox(width: 10),
                      Text('Change Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'toggle_theme',
                  child: Row(
                    children: [
                      Icon(
                        themeMode == ThemeMode.dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 18,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        themeMode == ThemeMode.dark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: const Row(
                    children: [
                      Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
                      SizedBox(width: 10),
                      Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
              onSelected: (val) {
                if (val == 'change_password') {
                  ChangePasswordDialog.show(context);
                } else if (val == 'toggle_theme') {
                  ref.read(themeModeProvider.notifier).toggleTheme();
                } else if (val == 'logout') {
                  ref.read(authProvider.notifier).logout();
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(
    BuildContext context,
    dynamic user,
    ThemeMode themeMode,
    List<NavItem> navItems,
    bool isDark,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOutCubic,
      width: _isSidebarCollapsed ? 68 : 215,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: LiquidGlassContainer(
        borderRadius: 16,
        padding: EdgeInsets.symmetric(
          vertical: 12,
          horizontal: _isSidebarCollapsed ? 6 : 8,
        ),
        child: Column(
          crossAxisAlignment: _isSidebarCollapsed
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView(
                children: [
                  for (int index = 0; index < navItems.length; index++) ...[
                    _buildNavTile(
                      item: navItems[index],
                      isSelected: _currentIndex == index,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _currentIndex = index);
                        widget.onDestinationSelected?.call(index);
                      },
                    ),
                    const SizedBox(height: 2),
                    // If Dashboard item (index 0) and Teacher role, place Quick Action Icons & Leave Status right after Dashboard!
                    if (index == 0 && user?.role == UserRole.teacher) ...[
                      const SizedBox(height: 6),
                      _buildTeacherQuickActionIcons(context),
                      const SizedBox(height: 6),
                      _buildTeacherLeaveStatusBadge(isDark),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Profile Avatar Tile at the end of the sidebar
            _buildSidebarProfileTile(context, user, themeMode, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTeacherQuickActionIcons(BuildContext context) {
    if (_isSidebarCollapsed) {
      return PopupMenuButton<String>(
        tooltip: 'Quick Faculty Actions',
        offset: const Offset(50, 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withAlpha(80)),
          ),
          child: const Icon(Icons.bolt_rounded, size: 18, color: AppColors.primaryLight),
        ),
        itemBuilder: (ctx) => [
          const PopupMenuItem(
            value: 'attendance',
            child: Row(
              children: [
                Icon(Icons.fact_check_rounded, size: 18, color: AppColors.success),
                SizedBox(width: 8),
                Text('Quick Attendance (10-A)', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'marks',
            child: Row(
              children: [
                Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primaryLight),
                SizedBox(width: 8),
                Text('Marks Entry', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'leave',
            child: Row(
              children: [
                Icon(Icons.event_busy_rounded, size: 18, color: AppColors.warning),
                SizedBox(width: 8),
                Text('Apply for Leave', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
        onSelected: (val) {
          if (val == 'attendance') {
            ClassHubScreen.navigateTo(
              context,
              grade: 'Grade 10',
              section: 'A',
              subject: 'Physics',
            );
          } else if (val == 'marks') {
            MarksEntryDialog.show(
              context,
              grade: 'Grade 10',
              section: 'A',
              subject: 'Physics',
            );
          } else if (val == 'leave') {
            ApplyLeaveDialog.show(context);
          }
        },
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withAlpha(50)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _HoverIconButton(
            icon: Icons.fact_check_rounded,
            color: AppColors.success,
            tooltip: 'Quick Attendance (Grade 10-A)',
            onPressed: () => ClassHubScreen.navigateTo(
              context,
              grade: 'Grade 10',
              section: 'A',
              subject: 'Physics',
            ),
          ),
          _HoverIconButton(
            icon: Icons.edit_note_rounded,
            color: AppColors.primaryLight,
            tooltip: 'Marks Entry',
            onPressed: () => MarksEntryDialog.show(
              context,
              grade: 'Grade 10',
              section: 'A',
              subject: 'Physics',
            ),
          ),
          _HoverIconButton(
            icon: Icons.event_busy_rounded,
            color: AppColors.warning,
            tooltip: 'Apply for Leave',
            onPressed: () => ApplyLeaveDialog.show(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherLeaveStatusBadge(bool isDark) {
    if (_isSidebarCollapsed) {
      return Tooltip(
        message: 'Leave Request: Pending VP/Principal Approval',
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.warning.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.warning.withAlpha(80)),
          ),
          child: const Icon(Icons.time_to_leave_rounded, size: 16, color: AppColors.warning),
        ),
      );
    }

    return _HoverAnimatedBadge(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.warning.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.warning.withAlpha(70)),
        ),
        child: const Row(
          children: [
            Icon(Icons.time_to_leave_rounded,
                size: 14, color: AppColors.warning),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Leave Request: Pending VP/Principal Approval',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTile({
    required NavItem item,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return _HoverAnimatedNavTile(
      item: item,
      isSelected: isSelected,
      isDark: isDark,
      isCollapsed: _isSidebarCollapsed,
      onTap: onTap,
    );
  }

  Widget _buildMobileDrawer(List<NavItem> navItems, bool isDark) {
    return Drawer(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const SwissScienceSchoolLogo(size: 52, showText: true),
            const SizedBox(height: 16),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                itemCount: navItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  final item = navItems[index];
                  final isSelected = _currentIndex == index;

                  return _HoverAnimatedNavTile(
                    item: item,
                    isSelected: isSelected,
                    isDark: isDark,
                    isCollapsed: false,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = index);
                      widget.onDestinationSelected?.call(index);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: _buildSidebarProfileTile(context, ref.read(authProvider).user, ref.read(themeModeProvider), isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarProfileTile(
    BuildContext context,
    dynamic user,
    ThemeMode themeMode,
    bool isDark,
  ) {
    if (user == null) return const SizedBox.shrink();

    return PopupMenuButton<String>(
      offset: const Offset(0, -180),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: _isSidebarCollapsed ? 8 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: user.role.color.withAlpha(isDark ? 30 : 18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: user.role.color.withAlpha(70),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: _isSidebarCollapsed
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: user.role.color.withAlpha(50),
              child: Text(
                user.name.substring(0, 1),
                style: TextStyle(
                  color: user.role.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            if (!_isSidebarCollapsed) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      user.role.displayName,
                      style: TextStyle(
                        fontSize: 10,
                        color: user.role.color,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.unfold_more_rounded,
                size: 16,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ],
          ],
        ),
      ),
      itemBuilder: (ctx) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                user.email,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const Divider(),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'change_password',
          child: const Row(
            children: [
              Icon(Icons.lock_reset_rounded, size: 18, color: AppColors.primaryLight),
              SizedBox(width: 10),
              Text('Change Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'toggle_theme',
          child: Row(
            children: [
              Icon(
                themeMode == ThemeMode.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                size: 18,
                color: AppColors.primaryLight,
              ),
              const SizedBox(width: 10),
              Text(
                themeMode == ThemeMode.dark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: const Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
              SizedBox(width: 10),
              Text('Sign Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
      onSelected: (val) {
        if (val == 'change_password') {
          ChangePasswordDialog.show(context);
        } else if (val == 'toggle_theme') {
          ref.read(themeModeProvider.notifier).toggleTheme();
        } else if (val == 'logout') {
          ref.read(authProvider.notifier).logout();
        }
      },
    );
  }
}

class _HoverAnimatedNavTile extends StatefulWidget {
  final NavItem item;
  final bool isSelected;
  final bool isDark;
  final bool isCollapsed;
  final VoidCallback onTap;

  const _HoverAnimatedNavTile({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.isCollapsed,
    required this.onTap,
  });

  @override
  State<_HoverAnimatedNavTile> createState() => _HoverAnimatedNavTileState();
}

class _HoverAnimatedNavTileState extends State<_HoverAnimatedNavTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Tooltip(
        message: widget.isCollapsed ? widget.item.label : '',
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: widget.isSelected
                  ? AppColors.primaryLight.withAlpha(widget.isDark ? 60 : 35)
                  : (_isHovered
                      ? AppColors.primaryLight.withAlpha(widget.isDark ? 30 : 15)
                      : Colors.transparent),
              border: Border.all(
                color: widget.isSelected
                    ? AppColors.primaryLight.withAlpha(120)
                    : (_isHovered
                        ? AppColors.primaryLight.withAlpha(50)
                        : Colors.transparent),
                width: 1.1,
              ),
              boxShadow: widget.isSelected || _isHovered
                  ? [
                      BoxShadow(
                        color: AppColors.primaryLight.withAlpha(widget.isSelected ? 25 : 12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisAlignment: widget.isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                AnimatedScale(
                  scale: _isHovered ? 1.2 : (widget.isSelected ? 1.1 : 1.0),
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedRotation(
                    turns: _isHovered ? -0.04 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      widget.item.icon,
                      size: 17,
                      color: widget.isSelected || _isHovered
                          ? AppColors.primaryLight
                          : (widget.isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                  ),
                ),
                if (!widget.isCollapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.item.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: widget.isSelected || _isHovered
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: widget.isSelected
                            ? (widget.isDark ? Colors.white : AppColors.primary)
                            : (_isHovered
                                ? AppColors.primaryLight
                                : (widget.isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary)),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.isSelected)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryLight,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryLight.withAlpha(150),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HoverIconButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _HoverIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.25 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedRotation(
          turns: _isHovered ? -0.05 : 0.0,
          duration: const Duration(milliseconds: 180),
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Icon(widget.icon, size: 18, color: widget.color),
            tooltip: widget.tooltip,
            onPressed: widget.onPressed,
          ),
        ),
      ),
    );
  }
}

class _HoverAnimatedBadge extends StatefulWidget {
  final Widget child;

  const _HoverAnimatedBadge({required this.child});

  @override
  State<_HoverAnimatedBadge> createState() => _HoverAnimatedBadgeState();
}

class _HoverAnimatedBadgeState extends State<_HoverAnimatedBadge> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.025 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: widget.child,
      ),
    );
  }
}
