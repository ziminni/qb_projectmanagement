import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/models/app_role.dart';
import '../../routes/routes.dart';
import 'project_tabs.dart';

class RoleDestination {
  const RoleDestination(this.label, this.icon, this.path, {this.group});

  final String label;
  final IconData icon;
  final String path;

  /// Heading this destination sits under in the sidebar. Null for the
  /// role's home screen, which sits above every group.
  final String? group;
}

/// Navigation for each role's app shell, from "Screens by role". The first
/// destination is the role's landing screen.
abstract final class RoleNavigation {
  static const _destinations = <AppRole, List<RoleDestination>>{
    AppRole.admin: [
      RoleDestination(
        'Dashboard',
        LucideIcons.layoutDashboard,
        AppRoutes.adminOverview,
        group: 'Overview',
      ),
      RoleDestination(
        'User Management',
        LucideIcons.users,
        AppRoutes.adminUsers,
        group: 'People',
      ),
      RoleDestination(
        'Equipment list',
        LucideIcons.wrench,
        AppRoutes.adminEquipment,
        group: 'Master lists',
      ),
      RoleDestination(
        'Audit log',
        LucideIcons.history,
        AppRoutes.adminAuditLog,
        group: 'System & monitoring',
      ),
      RoleDestination(
        'System health',
        LucideIcons.activity,
        AppRoutes.adminHealth,
        group: 'System & monitoring',
      ),
      RoleDestination(
        'Backups',
        LucideIcons.databaseBackup,
        AppRoutes.adminBackups,
        group: 'System & monitoring',
      ),
      RoleDestination(
        'Security',
        LucideIcons.shieldCheck,
        AppRoutes.adminSecurity,
        group: 'System & monitoring',
      ),
      RoleDestination(
        'Settings',
        LucideIcons.settings,
        AppRoutes.adminSettings,
        group: 'Configuration',
      ),
    ],
    AppRole.owner: [
      RoleDestination(
        'Dashboard',
        LucideIcons.layoutDashboard,
        AppRoutes.dashboard,
        group: 'Overview',
      ),
      RoleDestination(
        'My projects',
        LucideIcons.building2,
        AppRoutes.projects,
        group: 'Projects',
      ),
      RoleDestination(
        'Approvals',
        LucideIcons.inbox,
        AppRoutes.approvals,
        group: 'Projects',
      ),
      RoleDestination(
        'Purchasing',
        LucideIcons.shoppingCart,
        AppRoutes.requestQueue,
        group: 'Procurement',
      ),
      RoleDestination(
        'Billing',
        LucideIcons.receiptText,
        AppRoutes.billings,
        group: 'Finance',
      ),
      RoleDestination(
        'Variation orders',
        LucideIcons.gitCompare,
        AppRoutes.variationOrders,
        group: 'Finance',
      ),
      RoleDestination(
        'Reports',
        LucideIcons.chartColumn,
        AppRoutes.reports,
        group: 'Reports',
      ),
      RoleDestination(
        'Import & export',
        LucideIcons.arrowUpDown,
        AppRoutes.importExport,
        group: 'Reports',
      ),
      RoleDestination(
        'Settings',
        LucideIcons.settings,
        AppRoutes.settings,
        group: 'Account',
      ),
    ],
    AppRole.siteEngineer: [
      RoleDestination(
        'My sites',
        LucideIcons.building2,
        AppRoutes.projects,
        group: 'Overview',
      ),
      RoleDestination(
        'Daily reports',
        LucideIcons.clipboardList,
        AppRoutes.dailyReports,
        group: 'Site work',
      ),
      RoleDestination(
        'To-do checklist',
        LucideIcons.listChecks,
        AppRoutes.schedule,
        group: 'Site work',
      ),
      RoleDestination(
        'Attendance',
        LucideIcons.idCard,
        AppRoutes.attendance,
        group: 'Site work',
      ),
      RoleDestination(
        'Material requests',
        LucideIcons.package,
        AppRoutes.materialRequests,
        group: 'Materials',
      ),
      RoleDestination(
        'Deliveries',
        LucideIcons.truck,
        AppRoutes.deliveries,
        group: 'Materials',
      ),
      RoleDestination(
        'Settings',
        LucideIcons.settings,
        AppRoutes.settings,
        group: 'Account',
      ),
    ],
    AppRole.accountant: [
      RoleDestination(
        'Dashboard',
        LucideIcons.layoutDashboard,
        AppRoutes.accountantDashboard,
        group: 'Overview',
      ),
      RoleDestination(
        'Payroll',
        LucideIcons.wallet,
        AppRoutes.payroll,
        group: 'Labor',
      ),
      RoleDestination(
        'Workers',
        LucideIcons.hardHat,
        AppRoutes.workers,
        group: 'Labor',
      ),
      RoleDestination(
        'Billings and payments',
        LucideIcons.receiptText,
        AppRoutes.billings,
        group: 'Receivables',
      ),
      RoleDestination(
        'Retention',
        LucideIcons.piggyBank,
        AppRoutes.retention,
        group: 'Receivables',
      ),
      RoleDestination(
        'Supplier payables',
        LucideIcons.fileSpreadsheet,
        AppRoutes.payables,
        group: 'Payables',
      ),
      RoleDestination(
        'Expense reports',
        LucideIcons.chartColumn,
        AppRoutes.expenseReports,
        group: 'Reports',
      ),
      RoleDestination(
        'Settings',
        LucideIcons.settings,
        AppRoutes.settings,
        group: 'Account',
      ),
    ],
    AppRole.client: [
      RoleDestination(
        'My projects',
        LucideIcons.building2,
        AppRoutes.clientProjects,
        group: 'Overview',
      ),
      RoleDestination(
        'Progress',
        LucideIcons.trendingUp,
        AppRoutes.clientProgress,
        group: 'Follow the work',
      ),
      RoleDestination(
        'Photos',
        LucideIcons.images,
        AppRoutes.clientPhotos,
        group: 'Follow the work',
      ),
      RoleDestination(
        'Billings',
        LucideIcons.receiptText,
        AppRoutes.clientBillings,
        group: 'Approvals',
      ),
      RoleDestination(
        'Variation orders',
        LucideIcons.gitCompare,
        AppRoutes.clientVariationOrders,
        group: 'Approvals',
      ),
      RoleDestination(
        'Settings',
        LucideIcons.settings,
        AppRoutes.settings,
        group: 'Account',
      ),
    ],
  };

  /// Screens a role reaches from links rather than its navigation, following
  /// the permission matrix.
  static const _linked = <AppRole, List<String>>{
    AppRole.owner: [
      AppRoutes.schedule,
      AppRoutes.todoVerification,
      AppRoutes.dailyReports,
      AppRoutes.materialRequests,
      AppRoutes.purchaseOrders,
      AppRoutes.payroll,
      AppRoutes.workers,
      AppRoutes.retention,
      AppRoutes.expenseReports,
      AppRoutes.suppliers,
      AppRoutes.siteInventory,
      AppRoutes.deliveries,
    ],
    AppRole.siteEngineer: [AppRoutes.variationOrders, AppRoutes.purchaseOrders],
    AppRole.accountant: [AppRoutes.projects, AppRoutes.purchaseOrders],
  };

  /// Screens every user has, reached from the app bar.
  static const common = [
    RoleDestination('Notifications', LucideIcons.bell, AppRoutes.notifications),
    RoleDestination('My profile', LucideIcons.user, AppRoutes.profile),
  ];

  /// Every section of the app, used to title pages a role reaches from a
  /// link rather than its navigation, and to give them a way back.
  static const _sections = [
    RoleDestination('Projects', LucideIcons.building2, AppRoutes.projects),
    RoleDestination('Schedule', LucideIcons.calendarRange, AppRoutes.schedule),
    RoleDestination(
      'To-do verification',
      LucideIcons.fileCheck,
      AppRoutes.todoVerification,
    ),
    RoleDestination(
      'Daily reports',
      LucideIcons.clipboardList,
      AppRoutes.dailyReports,
    ),
    RoleDestination(
      'Material requests',
      LucideIcons.package,
      AppRoutes.materialRequests,
    ),
    RoleDestination(
      'Purchase orders',
      LucideIcons.shoppingCart,
      AppRoutes.purchaseOrders,
    ),
    RoleDestination('Deliveries', LucideIcons.truck, AppRoutes.deliveries),
    RoleDestination('Payroll', LucideIcons.wallet, AppRoutes.payroll),
    RoleDestination('Workers', LucideIcons.hardHat, AppRoutes.workers),
    RoleDestination('Billing', LucideIcons.receiptText, AppRoutes.billings),
    RoleDestination(
      'Variation orders',
      LucideIcons.gitCompare,
      AppRoutes.variationOrders,
    ),
    RoleDestination('Retention', LucideIcons.piggyBank, AppRoutes.retention),
    RoleDestination(
      'Expense reports',
      LucideIcons.chartColumn,
      AppRoutes.expenseReports,
    ),
    ...common,
  ];

  /// The section [location] belongs to, whether or not it is in the
  /// role's navigation.
  static RoleDestination? sectionFor(String location) {
    RoleDestination? best;
    for (final s in _sections) {
      if (_isWithin(location, s.path) &&
          (best == null || s.path.length > best.path.length)) {
        best = s;
      }
    }
    return best;
  }

  /// Only owners create and edit projects.
  static const _projectEditors = [AppRole.owner];

  static List<RoleDestination> forRole(AppRole role) => _destinations[role]!;

  /// Sections [role] opens from links rather than its navigation.
  static List<RoleDestination> linkedFor(AppRole role) => [
    for (final path in _linked[role] ?? const <String>[]) ?sectionFor(path),
  ];

  static String homeFor(AppRole role) => forRole(role).first.path;

  static Iterable<RoleDestination> get all =>
      _destinations.values.expand((d) => d);

  /// Index of the destination [location] belongs to, or -1.
  static int indexFor(AppRole role, String location) {
    final destinations = forRole(role);
    var best = -1;
    var bestLength = -1;
    for (var i = 0; i < destinations.length; i++) {
      final path = destinations[i].path;
      if (_isWithin(location, path) && path.length > bestLength) {
        best = i;
        bestLength = path.length;
      }
    }
    return best;
  }

  /// Whether [role] may open [location].
  static bool allows(AppRole role, String location) {
    final reachable =
        indexFor(role, location) >= 0 ||
        (_linked[role] ?? const []).any((p) => _isWithin(location, p)) ||
        common.any((d) => _isWithin(location, d.path));
    if (!reachable) return false;
    if (_isWithin(location, AppRoutes.projects)) {
      return _allowsProjectPath(role, location);
    }
    return true;
  }

  static bool _allowsProjectPath(AppRole role, String location) {
    final segments = Uri.parse(location).pathSegments;
    // /projects/new and /projects/:id/edit
    if (segments.length >= 2 && segments[1] == 'new') {
      return _projectEditors.contains(role);
    }
    if (segments.length >= 3 && segments[2] == 'edit') {
      return _projectEditors.contains(role);
    }
    // /projects/:id/:tab
    if (segments.length >= 3) {
      final tab = ProjectTab.fromSegment(segments[2]);
      return tab != null && tab.roles.contains(role);
    }
    return true;
  }

  static bool _isWithin(String location, String path) =>
      location == path || location.startsWith('$path/');
}
