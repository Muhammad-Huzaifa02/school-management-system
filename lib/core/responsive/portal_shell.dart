import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../settings/app_settings_provider.dart';
import '../theme/app_colors.dart';
import '../theme/liquid_glass.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../widgets/swiss_science_school_logo.dart';
import 'global_search_dialog.dart';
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

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.selectedIndex;
  }

  List<NavItem> _getNavItemsForRole(UserRole? role) {
    return [
      const NavItem(
        label: 'Dashboard',
        icon: Icons.dashboard_rounded,
        route: '/dashboard',
      ),
      const NavItem(
        label: 'Admissions & Students',
        icon: Icons.people_alt_rounded,
        route: '/students',
      ),
      const NavItem(
        label: 'Academics & Attendance',
        icon: Icons.menu_book_rounded,
        route: '/academics',
      ),
      const NavItem(
        label: 'Examinations & Marks',
        icon: Icons.assessment_rounded,
        route: '/examinations',
      ),
      const NavItem(
        label: 'Fees & Accounts',
        icon: Icons.account_balance_wallet_rounded,
        route: '/finance',
      ),
      const NavItem(
        label: 'Staff & Payroll',
        icon: Icons.badge_rounded,
        route: '/staff',
      ),
      const NavItem(
        label: 'Library Management',
        icon: Icons.local_library_rounded,
        route: '/library',
      ),
      const NavItem(
        label: 'Transport & Fleet',
        icon: Icons.directions_bus_rounded,
        route: '/transport',
      ),
      const NavItem(
        label: 'Governed AI Assistant',
        icon: Icons.auto_awesome_rounded,
        route: '/ai-assistant',
      ),
      const NavItem(
        label: 'System & Audit Logs',
        icon: Icons.admin_panel_settings_rounded,
        route: '/audit',
      ),
    ];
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
                    if (isDesktop) _buildDesktopSidebar(navItems, isDark),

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
          if (!ResponsiveLayout.isDesktop(context))
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
          // School Crest & Branding Logo
          const SwissScienceSchoolLogo(size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                schoolConfig.schoolName,
                style: TextStyle(
                  fontSize: ResponsiveLayout.isMobile(context) ? 13 : 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (ResponsiveLayout.isDesktop(context))
                Text(
                  schoolConfig.tagline,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          const Spacer(),

          // Global Search Trigger (Responsive Icon on Mobile / Capsule on Desktop)
          if (ResponsiveLayout.isMobile(context))
            IconButton(
              icon: const Icon(Icons.search_rounded, size: 20),
              tooltip: 'Search',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const GlobalSearchDialog(),
                );
              },
            )
          else
            InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => const GlobalSearchDialog(),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withAlpha(15) : Colors.black.withAlpha(10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white.withAlpha(20) : Colors.black.withAlpha(15),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      'Search... (Ctrl+K)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 12),

          // Active Role Badge / Quick Switcher (Desktop Only to prevent Mobile top bar overflow)
          if (user != null && ResponsiveLayout.isDesktop(context)) ...[
            PopupMenuButton<UserRole>(
              tooltip: 'Switch Portal Role (Demo Mode)',
              offset: const Offset(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: user.role.color.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: user.role.color.withAlpha(80),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(user.role.icon, size: 14, color: user.role.color),
                    const SizedBox(width: 6),
                    Text(
                      '${user.role.displayName} Portal',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: user.role.color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, size: 16, color: user.role.color),
                  ],
                ),
              ),
              itemBuilder: (ctx) => UserRole.values.map((role) {
                return PopupMenuItem<UserRole>(
                  value: role,
                  child: Row(
                    children: [
                      Icon(role.icon, size: 16, color: role.color),
                      const SizedBox(width: 10),
                      Text(
                        role.displayName,
                        style: TextStyle(
                          fontWeight: role == user.role
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: role == user.role ? role.color : null,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onSelected: (role) {
                ref.read(authProvider.notifier).loginAsRole(role);
              },
            ),
            const SizedBox(width: 12),
          ],

          // Theme Toggle (Light / Dark)
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 20,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),

          // User Profile & Logout
          if (user != null) ...[
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              offset: const Offset(0, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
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
                  if (ResponsiveLayout.isDesktop(context)) ...[
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          user.department,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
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
                  value: 'logout',
                  child: const Row(
                    children: [
                      Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
                      SizedBox(width: 10),
                      Text('Sign Out', style: TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
              onSelected: (val) {
                if (val == 'logout') {
                  ref.read(authProvider.notifier).logout();
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(List<NavItem> navItems, bool isDark) {
    return Container(
      width: 260,
      margin: const EdgeInsets.all(16),
      child: LiquidGlassContainer(
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                'NAVIGATION PORTALS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: navItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = navItems[index];
                  final isSelected = _currentIndex == index;

                  return _buildNavTile(
                    item: item,
                    isSelected: isSelected,
                    isDark: isDark,
                    onTap: () {
                      setState(() => _currentIndex = index);
                      widget.onDestinationSelected?.call(index);
                    },
                  );
                },
              ),
            ),
            const Divider(height: 24),
            // AI Assistant Quick Status Pill
            LiquidGlassContainer(
              borderRadius: 12,
              padding: const EdgeInsets.all(12),
              surfaceColor: AppColors.accent.withAlpha(20),
              borderColor: AppColors.accent.withAlpha(60),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: AppColors.accent, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Sentinel Active',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                        Text(
                          'RBAC Guarded',
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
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
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: isSelected ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Color.lerp(
                Colors.transparent,
                AppColors.primaryLight.withAlpha(isDark ? 60 : 35),
                value,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryLight.withAlpha(30),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
              border: Border.all(
                color: Color.lerp(
                      Colors.transparent,
                      AppColors.primaryLight.withAlpha(120),
                      value,
                    ) ??
                    Colors.transparent,
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Transform.scale(
                  scale: 1.0 + (value * 0.15),
                  child: Icon(
                    item.icon,
                    size: 20,
                    color: Color.lerp(
                      isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      AppColors.primaryLight,
                      value,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                      color: Color.lerp(
                        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        isDark ? Colors.white : AppColors.primary,
                        value,
                      ),
                    ),
                  ),
                ),
                if (isSelected)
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
            ),
          ),
        );
      },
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
            const SwissScienceSchoolLogo(size: 56, showText: true),
            const SizedBox(height: 16),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                children: [
                  ...navItems.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    final isSelected = _currentIndex == idx;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryLight.withAlpha(isDark ? 60 : 35)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: isSelected
                            ? Border.all(color: AppColors.primaryLight.withAlpha(100), width: 1.2)
                            : null,
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        leading: Icon(
                          item.icon,
                          color: isSelected ? AppColors.primaryLight : null,
                        ),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? AppColors.primaryLight : null,
                          ),
                        ),
                        selected: isSelected,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = idx);
                          widget.onDestinationSelected?.call(idx);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
