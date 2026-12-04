import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_fonts.dart';
import '../../../core/theme/app_motion.dart';
import '../../../shared/widgets/qb_logo.dart';
import '../../auth/widgets/login_dialog.dart';

/// Pre-login landing page for the Queen Builders Construction Project
/// Management System, designed around the Ikebana Ma Alcove visual system:
/// warm plaster ground, generous negative space (ma), weathered charcoal ink,
/// dark bronze architectural rules, and iris-blue primary actions.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

/// The sections the navigation bar and footer can jump to.
enum LandingSection {
  home('Overview'),
  capabilities('Capabilities'),
  roles('Roles'),
  faq('FAQs');

  const LandingSection(this.label);
  final String label;
}

// ---------------------------------------------------------------------------
// Palette & typography tokens (Ikebana Ma Alcove)
// ---------------------------------------------------------------------------

abstract final class _Alcove {
  static const plaster = Color(0xFFF3EFEA);
  static const plasterDeep = Color(0xFFE9E3DA);
  static const ink = Color(0xFF2B2723);
  static const inkMuted = Color(0xFF6B635B);
  static const iris = Color(0xFF254E9B);
  static const irisHover = Color(0xFF1D3F7E);
  static const bronze = Color(0xFF6E563F);
  static const bronzeRule = Color(0xFFD5CCC0);

  static const _fallback = AppFonts.fallback;

  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = ink,
    double height = 1.02,
    double letterSpacing = -0.6,
  }) => TextStyle(
    fontFamily: 'BarlowCondensed',
    fontFamilyFallback: _fallback,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = ink,
    double height = 1.55,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: 'Barlow',
    fontFamilyFallback: _fallback,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

const _still = bool.fromEnvironment('LANDING_STILL');
const _navHeight = 72.0;
const _wideBreak = 900.0;
const _maxContentWidth = 1240.0;

bool _isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= _wideBreak;

bool _calm(BuildContext context) =>
    _still || MediaQuery.disableAnimationsOf(context);

// ---------------------------------------------------------------------------
// Page scaffold
// ---------------------------------------------------------------------------

class _LandingPageState extends State<LandingPage> {
  final _scroll = ScrollController();
  final _keys = {for (final s in LandingSection.values) s: GlobalKey()};
  bool _scrolled = false;
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled = _scroll.hasClients && _scroll.offset > 8;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(LandingSection section) {
    if (_menuOpen) setState(() => _menuOpen = false);
    final box =
        _keys[section]!.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !_scroll.hasClients) return;
    final target = section == LandingSection.home
        ? 0.0
        : (_scroll.offset + box.localToGlobal(Offset.zero).dy - _navHeight - 24)
              .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(
      target,
      duration: _calm(context)
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 600),
      curve: Curves.easeOutQuart,
    );
  }

  void _login() {
    if (_menuOpen) setState(() => _menuOpen = false);
    showLoginDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    Widget keyed(LandingSection s, Widget child) =>
        KeyedSubtree(key: _keys[s], child: child);

    return Scaffold(
      backgroundColor: _Alcove.plaster,
      body: Stack(
        children: [
          ScrollbarTheme(
            data: ScrollbarThemeData(
              thumbColor: WidgetStatePropertyAll(
                _Alcove.bronze.withValues(alpha: 0.35),
              ),
              thickness: const WidgetStatePropertyAll(6),
              radius: const Radius.circular(3),
            ),
            child: Scrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: _navHeight),
                    keyed(
                      LandingSection.home,
                      _HeroSection(
                        onLogin: _login,
                        onExplore: () => _goTo(LandingSection.capabilities),
                      ),
                    ),
                    keyed(
                      LandingSection.capabilities,
                      const _CapabilitiesSection(),
                    ),
                    keyed(LandingSection.roles, const _RolesWorkflowSection()),
                    keyed(LandingSection.faq, const _FaqSection()),
                    _FooterSection(onLogin: _login, onNavigate: _goTo),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(
              elevated: _scrolled || _menuOpen,
              isWide: wide,
              menuOpen: _menuOpen,
              onLogin: _login,
              onNavigate: _goTo,
              onMenuToggle: () => setState(() => _menuOpen = !_menuOpen),
            ),
          ),
          if (!wide)
            Positioned(
              top: _navHeight,
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: !_menuOpen,
                child: AnimatedSwitcher(
                  duration: AppMotion.medium,
                  switchInCurve: AppMotion.switchIn,
                  switchOutCurve: AppMotion.switchOut,
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: _menuOpen
                      ? _MobileMenu(
                          key: const ValueKey('menu'),
                          onLogin: _login,
                          onNavigate: _goTo,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top navigation bar (preserves NavBar + tappable "Login" contract)
// ---------------------------------------------------------------------------

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.elevated,
    required this.isWide,
    required this.menuOpen,
    required this.onLogin,
    required this.onNavigate,
    required this.onMenuToggle,
  });

  final bool elevated, isWide, menuOpen;
  final VoidCallback onLogin, onMenuToggle;
  final ValueChanged<LandingSection> onNavigate;

  @override
  Widget build(BuildContext context) {
    final horizontalPad = isWide ? 48.0 : 20.0;
    return AnimatedContainer(
      duration: AppMotion.fast,
      height: _navHeight,
      decoration: BoxDecoration(
        color: _Alcove.plaster.withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: _Alcove.bronzeRule, width: 1),
        ),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: _Alcove.ink.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _BrandMark(
                      onPressed: () => onNavigate(LandingSection.home),
                    ),
                  ),
                ),
                if (isWide) ...[
                  const SizedBox(width: 12),
                  for (final s in LandingSection.values) ...[
                    _NavLink(label: s.label, onPressed: () => onNavigate(s)),
                    const SizedBox(width: 24),
                  ],
                  const SizedBox(width: 8),
                  _PrimaryButton(
                    label: 'Login',
                    compact: true,
                    onPressed: onLogin,
                  ),
                ] else ...[
                  const SizedBox(width: 8),
                  _PrimaryButton(
                    label: 'Login',
                    compact: true,
                    onPressed: onLogin,
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: menuOpen ? 'Close menu' : 'Open menu',
                    onPressed: onMenuToggle,
                    icon: Icon(
                      menuOpen ? Icons.close_rounded : Icons.menu_rounded,
                      color: _Alcove.ink,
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

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _InteractiveRegion(
      semanticLabel: 'Queen Builders home',
      onPressed: onPressed,
      builder: (hovered, focused) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            QbLogo.asset,
            height: 34,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Queen Builders logo',
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'QUEEN BUILDERS',
                style: _Alcove.display(
                  20,
                  weight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: hovered || focused ? _Alcove.iris : _Alcove.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _InteractiveRegion(
      semanticLabel: label,
      onPressed: onPressed,
      builder: (hovered, focused) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Text(
          label,
          style:
              _Alcove.body(
                15,
                weight: FontWeight.w500,
                color: hovered || focused ? _Alcove.iris : _Alcove.ink,
              ).copyWith(
                decoration: hovered || focused
                    ? TextDecoration.underline
                    : null,
                decorationColor: _Alcove.iris,
                decorationThickness: 1.5,
              ),
        ),
      ),
    );
  }
}

class _MobileMenu extends StatelessWidget {
  const _MobileMenu({
    super.key,
    required this.onLogin,
    required this.onNavigate,
  });

  final VoidCallback onLogin;
  final ValueChanged<LandingSection> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _Alcove.plaster,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in LandingSection.values)
              InkWell(
                onTap: () => onNavigate(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _Alcove.bronzeRule),
                    ),
                  ),
                  child: Text(
                    s.label,
                    style: _Alcove.display(28, weight: FontWeight.w600),
                  ),
                ),
              ),
            const SizedBox(height: 28),
            _PrimaryButton(
              label: 'SIGN IN TO YOUR WORKSPACE',
              onPressed: onLogin,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero: Asymmetric Alcove Split (comp-1)
// ---------------------------------------------------------------------------

class _HeroSection extends StatefulWidget {
  const _HeroSection({required this.onLogin, required this.onExplore});
  final VoidCallback onLogin, onExplore;

  @override
  State<_HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<_HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  static const _workspaces = [
    ('Project Management', 'Schedules, budgets & approvals'),
    ('Site Operations', 'Daily reports, tasks & deliveries'),
    ('Accounting', 'Payroll, billings & payables'),
    ('Client Portal', 'Verified progress & statements'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_calm(context)) {
      _entrance.value = 1;
    } else if (!_entrance.isAnimating && _entrance.value == 0) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final padX = wide ? 48.0 : 20.0;

    final leftAlcove = FadeTransition(
      opacity: CurvedAnimation(parent: _entrance, curve: Curves.easeOutCubic),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Building better.\nManaging smarter.',
            style: _Alcove.display(
              wide ? 62 : 42,
              weight: FontWeight.w700,
              height: 0.96,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'A quiet, centralized workspace for Queen Builders — keeping '
              'project schedules, site reports, materials, and budgets '
              'aligned from ground-breaking to handover.',
              style: _Alcove.body(wide ? 17 : 15.5, color: _Alcove.inkMuted),
            ),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 20,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _PrimaryButton(
                label: 'SIGN IN TO YOUR WORKSPACE',
                onPressed: widget.onLogin,
              ),
              _SubtleLink(
                label: 'Explore capabilities',
                icon: Icons.south_rounded,
                onPressed: widget.onExplore,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: const [
              _TrustCue('Role-based access'),
              _TrustCue('Single source of truth'),
              _TrustCue('Authorized Queen Builders personnel'),
            ],
          ),
        ],
      ),
    );

    final rightPhoto = Align(
      alignment: wide ? Alignment.centerRight : Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 390 : double.infinity),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _Alcove.bronze, width: 2),
                ),
              ),
              padding: const EdgeInsets.only(bottom: 12),
              child: AspectRatio(
                aspectRatio: wide ? 0.78 : 4 / 3,
                child: ClipRect(
                  child: Image.asset(
                    'assets/images/landing_frame.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.35),
                    filterQuality: FilterQuality.medium,
                    semanticLabel:
                        'Black-and-white photograph of a steel-frame building under construction with a tower crane',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  'Steel frame and tower crane.',
                  style: _Alcove.body(13.5, color: _Alcove.inkMuted),
                ),
                Text(
                  'CPMS // INTERNAL PORTAL',
                  style: _Alcove.body(
                    12,
                    weight: FontWeight.w600,
                    color: _Alcove.bronze,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return _GridBand(
      backgroundColor: _Alcove.plaster,
      pattern: _GridPattern.elevationArcs,
      splitFraction: wide ? 6 / 11 : null,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              padX,
              wide ? 48 : 28,
              padX,
              wide ? 56 : 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: leftAlcove),
                      const SizedBox(width: 64),
                      Expanded(flex: 5, child: rightPhoto),
                    ],
                  )
                else ...[
                  rightPhoto,
                  const SizedBox(height: 32),
                  leftAlcove,
                ],
                SizedBox(height: wide ? 56 : 40),
                Container(
                  padding: const EdgeInsets.only(top: 24),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: _Alcove.bronzeRule)),
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (i, (name, covers))
                                in _workspaces.indexed)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i < _workspaces.length - 1 ? 24 : 0,
                                  ),
                                  child: _WorkspaceItem(
                                    name: name,
                                    covers: covers,
                                  ),
                                ),
                              ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (name, covers) in _workspaces)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _WorkspaceItem(
                                  name: name,
                                  covers: covers,
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustCue extends StatelessWidget {
  const _TrustCue(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, color: _Alcove.iris),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: _Alcove.body(13.5, color: _Alcove.inkMuted),
          ),
        ),
      ],
    );
  }
}

class _WorkspaceItem extends StatelessWidget {
  const _WorkspaceItem({required this.name, required this.covers});
  final String name, covers;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: _Alcove.display(20, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(covers, style: _Alcove.body(14.5, color: _Alcove.inkMuted)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Capabilities
// ---------------------------------------------------------------------------

class _CapabilitiesSection extends StatelessWidget {
  const _CapabilitiesSection();

  static const _capabilities = [
    (
      'Project & Schedule Control',
      'Plan milestones, monitor actual progress against approved schedules, and keep every project phase on track.',
    ),
    (
      'Daily Site Reporting',
      'Foremen submit structured daily progress logs, crew attendance, and site photos directly from the field.',
    ),
    (
      'Materials & Procurement',
      'Track material requests, purchase orders, deliveries, and on-site inventory in one connected chain.',
    ),
    (
      'Budgets, Billings & Payroll',
      'Review contract amounts, variation orders, progress billings, retention, and crew payroll with clear audit trails.',
    ),
    (
      'Team & Role Coordination',
      'Assign managers, foremen, and crews cleanly so every stakeholder sees only the work they own.',
    ),
    (
      'Verified Documentation',
      'Export formal order slips, daily reports, and billing statements from live, approved project records.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final padX = wide ? 48.0 : 20.0;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Everything a construction\nteam needs.',
          style: _Alcove.display(wide ? 44 : 34, weight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Text(
            'One calm operational system replacing scattered spreadsheets, '
            'paper logs, and disconnected updates.',
            style: _Alcove.body(16, color: _Alcove.inkMuted),
          ),
        ),
      ],
    );

    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (title, detail)) in _capabilities.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              border: Border(
                top: i == 0
                    ? const BorderSide(color: _Alcove.bronze, width: 1.5)
                    : BorderSide.none,
                bottom: const BorderSide(color: _Alcove.bronzeRule),
              ),
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 230,
                        child: Text(
                          title,
                          style: _Alcove.display(22, weight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Text(
                          detail,
                          style: _Alcove.body(15.5, color: _Alcove.inkMuted),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _Alcove.display(22, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        detail,
                        style: _Alcove.body(15, color: _Alcove.inkMuted),
                      ),
                    ],
                  ),
          ),
      ],
    );

    return _GridBand(
      backgroundColor: _Alcove.plasterDeep,
      pattern: _GridPattern.scheduleGantt,
      splitFraction: wide ? 4 / 11 : null,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padX,
              vertical: wide ? 80 : 52,
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: heading),
                      const SizedBox(width: 56),
                      Expanded(flex: 7, child: list),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [heading, const SizedBox(height: 32), list],
                  ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Roles & Workflow
// ---------------------------------------------------------------------------

class _RolesWorkflowSection extends StatelessWidget {
  const _RolesWorkflowSection();

  static const _steps = [
    ('Sign in', 'Access your assigned workspace with your company account.'),
    ('Plan & assign', 'Set schedules, budgets, and daily site priorities.'),
    ('Report on site', 'Submit progress logs, attendance, and material needs.'),
    (
      'Review & approve',
      'Verify reports, process payroll, and update clients.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final padX = wide ? 48.0 : 20.0;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Built around the people\nwho build.',
          style: _Alcove.display(wide ? 44 : 34, weight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            'Clear responsibilities from the project office to the construction '
            'site, with dedicated workspaces for Accountants, Clients, and '
            'System Administrators.',
            style: _Alcove.body(16, color: _Alcove.inkMuted),
          ),
        ),
        const SizedBox(height: 36),
        const _RoleBlock(
          title: 'Project Manager',
          summary:
              'Directs overall delivery — coordinating schedules, approvals, procurement, and project budgets from start to close-out.',
          duties: [
            'Oversee schedules, budgets, and resource allocation',
            'Review daily reports, material requests, and approvals',
            'Track progress against planned milestones',
          ],
        ),
        const SizedBox(height: 28),
        const _RoleBlock(
          title: 'Site Foreman',
          summary:
              'Leads daily field execution — supervising crews, logging real progress, and keeping materials moving on site.',
          duties: [
            'Manage daily to-do checklists and crew attendance',
            'Submit site progress reports and photo documentation',
            'Request materials and confirm site deliveries',
          ],
        ),
      ],
    );

    final rightWorkflow = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'How records move to approval',
          style: _Alcove.display(26, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Drafted on site, verified by management, and locked into approved company records.',
          style: _Alcove.body(15, color: _Alcove.inkMuted),
        ),
        const SizedBox(height: 28),
        for (final (i, (step, what)) in _steps.indexed)
          _WorkflowStep(
            step: step,
            detail: what,
            approved: i == _steps.length - 1,
            isLast: i == _steps.length - 1,
          ),
      ],
    );

    return _GridBand(
      backgroundColor: _Alcove.plaster,
      pattern: _GridPattern.structuralTruss,
      splitFraction: wide ? 6 / 11 : null,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padX,
              vertical: wide ? 80 : 52,
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: leftColumn),
                      const SizedBox(width: 64),
                      Expanded(flex: 5, child: rightWorkflow),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      leftColumn,
                      const SizedBox(height: 44),
                      rightWorkflow,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _RoleBlock extends StatelessWidget {
  const _RoleBlock({
    required this.title,
    required this.summary,
    required this.duties,
  });

  final String title, summary;
  final List<String> duties;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _Alcove.bronzeRule)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _Alcove.display(24, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(summary, style: _Alcove.body(15, color: _Alcove.inkMuted)),
          const SizedBox(height: 12),
          for (final duty in duties)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3, right: 10),
                    child: Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: _Alcove.iris,
                    ),
                  ),
                  Expanded(child: Text(duty, style: _Alcove.body(15))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkflowStep extends StatelessWidget {
  const _WorkflowStep({
    required this.step,
    required this.detail,
    required this.approved,
    required this.isLast,
  });

  final String step, detail;
  final bool approved, isLast;

  @override
  Widget build(BuildContext context) {
    final accent = approved ? _Alcove.iris : _Alcove.bronze;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: approved ? _Alcove.iris : _Alcove.plaster,
                    border: Border.all(color: accent, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 1.5, color: _Alcove.bronzeRule),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step,
                    style: _Alcove.display(
                      21,
                      weight: FontWeight.w700,
                      color: approved ? _Alcove.iris : _Alcove.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: _Alcove.body(15, color: _Alcove.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// FAQs
// ---------------------------------------------------------------------------

class _FaqSection extends StatelessWidget {
  const _FaqSection();

  static const _faqs = [
    (
      'Who can access the system?',
      'Access is limited to authorized Queen Builders personnel and invited clients with an active account issued by the system administrator.',
    ),
    (
      'How do I sign in to my workspace?',
      'Click Login at the top of the page and enter your company email and password. If your account holds multiple roles, you can select your active workspace right after signing in.',
    ),
    (
      'What is included in the platform?',
      'Project and schedule tracking, daily site reports, crew attendance and payroll, material requests and site inventory, progress billings, variation orders, and a read-only client portal.',
    ),
    (
      'Need an account or password reset?',
      'Use Forgot password inside the Login dialog, or contact your Queen Builders system administrator for account provisioning.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final padX = wide ? 48.0 : 20.0;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Common questions.',
          style: _Alcove.display(wide ? 44 : 34, weight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            'Straight answers on accessing and working inside the Queen '
            'Builders platform.',
            style: _Alcove.body(16, color: _Alcove.inkMuted),
          ),
        ),
      ],
    );

    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (q, a)) in _faqs.indexed)
          _FaqRow(question: q, answer: a, isFirst: i == 0),
      ],
    );

    return _GridBand(
      backgroundColor: _Alcove.plasterDeep,
      pattern: _GridPattern.axonometricDraft,
      splitFraction: wide ? 4 / 11 : null,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padX,
              vertical: wide ? 80 : 52,
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: heading),
                      const SizedBox(width: 56),
                      Expanded(flex: 7, child: list),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [heading, const SizedBox(height: 32), list],
                  ),
          ),
        ),
      ),
    );
  }
}

class _FaqRow extends StatefulWidget {
  const _FaqRow({
    required this.question,
    required this.answer,
    required this.isFirst,
  });

  final String question, answer;
  final bool isFirst;

  @override
  State<_FaqRow> createState() => _FaqRowState();
}

class _FaqRowState extends State<_FaqRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: widget.isFirst
              ? const BorderSide(color: _Alcove.bronze, width: 1.5)
              : BorderSide.none,
          bottom: const BorderSide(color: _Alcove.bronzeRule),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InteractiveRegion(
            semanticLabel: widget.question,
            expanded: _open,
            onPressed: () => setState(() => _open = !_open),
            builder: (hovered, focused) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question,
                      style: _Alcove.display(
                        21,
                        weight: FontWeight.w600,
                        color: hovered || focused ? _Alcove.iris : _Alcove.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: _open ? 0.125 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: _open ? _Alcove.iris : _Alcove.bronze,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: _calm(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOutQuart,
              alignment: Alignment.topLeft,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(
                        widget.answer,
                        style: _Alcove.body(15.5, color: _Alcove.inkMuted),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Footer
// ---------------------------------------------------------------------------

class _FooterSection extends StatelessWidget {
  const _FooterSection({required this.onLogin, required this.onNavigate});
  final VoidCallback onLogin;
  final ValueChanged<LandingSection> onNavigate;

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final padX = wide ? 48.0 : 20.0;

    return _GridBand(
      backgroundColor: _Alcove.plaster,
      pattern: _GridPattern.titleBlockRuler,
      bottomBorder: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padX, vertical: 40),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 20,
              spacing: 32,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'QUEEN BUILDERS',
                      style: _Alcove.display(
                        20,
                        weight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Construction Project Management System',
                      style: _Alcove.body(14, color: _Alcove.inkMuted),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final s in LandingSection.values)
                      _NavLink(label: s.label, onPressed: () => onNavigate(s)),
                    _SubtleLink(
                      label: 'Sign in to your workspace',
                      icon: Icons.east_rounded,
                      onPressed: onLogin,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section-specific architectural background grids & structural guide rails
// ---------------------------------------------------------------------------

enum _GridPattern {
  /// Hero: elevation datum sheet with crane-swing compass arcs & ruler ticks.
  elevationArcs,

  /// Capabilities: DPWH schedule matrix with dashed phase columns & diamond nodes.
  scheduleGantt,

  /// Roles & Workflow: structural steel bays with diagonal X-bracing & pin joints.
  structuralTruss,

  /// FAQs: 30° axonometric / isometric projection lines & plumb guides.
  axonometricDraft,

  /// Footer: architectural title-block compartments & graduated scale bar.
  titleBlockRuler,
}

class _GridBand extends StatelessWidget {
  const _GridBand({
    required this.backgroundColor,
    required this.pattern,
    required this.child,
    this.splitFraction,
    this.bottomBorder = true,
  });

  final Color backgroundColor;
  final _GridPattern pattern;
  final Widget child;
  final double? splitFraction;
  final bool bottomBorder;

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    return ClipRect(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: bottomBorder
              ? const Border(bottom: BorderSide(color: _Alcove.bronzeRule))
              : null,
        ),
        child: CustomPaint(
          painter: _ArchitecturalGridPainter(
            pattern: pattern,
            isWide: wide,
            splitFraction: splitFraction,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ArchitecturalGridPainter extends CustomPainter {
  const _ArchitecturalGridPainter({
    required this.pattern,
    required this.isWide,
    this.splitFraction,
  });

  final _GridPattern pattern;
  final bool isWide;
  final double? splitFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final faintLine = Paint()
      ..color = _Alcove.bronze.withValues(alpha: 0.06)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final midLine = Paint()
      ..color = _Alcove.bronze.withValues(alpha: 0.13)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final railPaint = Paint()
      ..color = _Alcove.bronze.withValues(alpha: 0.22)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final accentMark = Paint()
      ..color = _Alcove.bronze.withValues(alpha: 0.32)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final irisSubtle = Paint()
      ..color = _Alcove.iris.withValues(alpha: 0.10)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final frameW = size.width < _maxContentWidth
        ? size.width
        : _maxContentWidth;
    final leftFrame = (size.width - frameW) / 2;
    final rightFrame = leftFrame + frameW;
    double? splitX;
    if (isWide && splitFraction != null) {
      final innerLeft = leftFrame + 48.0;
      final innerWidth = frameW - 96.0;
      splitX = innerLeft + innerWidth * splitFraction!;
    }

    switch (pattern) {
      case _GridPattern.elevationArcs:
        _paintElevationArcs(
          canvas,
          size,
          leftFrame,
          rightFrame,
          splitX,
          faintLine,
          midLine,
          irisSubtle,
          accentMark,
        );
      case _GridPattern.scheduleGantt:
        _paintScheduleGantt(
          canvas,
          size,
          leftFrame,
          rightFrame,
          faintLine,
          midLine,
          irisSubtle,
          accentMark,
        );
      case _GridPattern.structuralTruss:
        _paintStructuralTruss(
          canvas,
          size,
          leftFrame,
          rightFrame,
          faintLine,
          midLine,
          accentMark,
        );
      case _GridPattern.axonometricDraft:
        _paintAxonometricDraft(
          canvas,
          size,
          leftFrame,
          rightFrame,
          faintLine,
          midLine,
          accentMark,
        );
      case _GridPattern.titleBlockRuler:
        _paintTitleBlockRuler(
          canvas,
          size,
          leftFrame,
          rightFrame,
          faintLine,
          midLine,
          accentMark,
        );
    }

    // Shared outer sheet rails & column split guide on wide viewports
    if (isWide) {
      canvas.drawLine(
        Offset(leftFrame, 0),
        Offset(leftFrame, size.height),
        railPaint,
      );
      canvas.drawLine(
        Offset(rightFrame, 0),
        Offset(rightFrame, size.height),
        railPaint,
      );
      if (splitX != null) {
        canvas.drawLine(
          Offset(splitX, 0),
          Offset(splitX, size.height),
          midLine,
        );
      }
    }
  }

  /// Section 1 (Hero): Elevation blueprint with concentric crane-swing compass
  /// arcs anchored on the right side, sparse horizontal elevation datum lines,
  /// and graduated ruler ticks down the left rail.
  void _paintElevationArcs(
    Canvas canvas,
    Size size,
    double leftFrame,
    double rightFrame,
    double? splitX,
    Paint faint,
    Paint mid,
    Paint iris,
    Paint mark,
  ) {
    // Horizontal elevation datum lines every 96px
    for (var y = 96.0; y < size.height; y += 96.0) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), faint);
    }

    // Fine 48px blueprint grid confined to the right photo zone (or top on mobile)
    final gridStartX = splitX ?? 0.0;
    for (var x = gridStartX; x < size.width; x += 48.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), faint);
    }

    // Crane-swing compass arcs & radial bearing lines centered in the right zone
    final pivot = Offset(
      isWide ? leftFrame + (rightFrame - leftFrame) * 0.78 : size.width * 0.72,
      size.height * 0.42,
    );
    for (final r in const [180.0, 310.0, 440.0, 580.0]) {
      canvas.drawCircle(pivot, r, r == 310.0 ? iris : mid);
    }
    for (final deg in const [145.0, 180.0, 215.0]) {
      final rad = deg * math.pi / 180.0;
      canvas.drawLine(
        pivot,
        Offset(pivot.dx + math.cos(rad) * 620, pivot.dy + math.sin(rad) * 620),
        faint,
      );
    }

    // Elevation ruler ticks along the left frame rail + corner L-brackets
    if (isWide) {
      for (var y = 24.0; y < size.height; y += 24.0) {
        final major = (y % 96.0) < 0.5;
        canvas.drawLine(
          Offset(leftFrame, y),
          Offset(leftFrame + (major ? 12.0 : 5.0), y),
          major ? mark : mid,
        );
      }
      const b = 18.0;
      // Top-left & top-right corner brackets inside frame
      canvas.drawLine(
        Offset(leftFrame + 12, 16),
        Offset(leftFrame + 12 + b, 16),
        mark,
      );
      canvas.drawLine(
        Offset(leftFrame + 12, 16),
        Offset(leftFrame + 12, 16 + b),
        mark,
      );
      canvas.drawLine(
        Offset(rightFrame - 12, 16),
        Offset(rightFrame - 12 - b, 16),
        mark,
      );
      canvas.drawLine(
        Offset(rightFrame - 12, 16),
        Offset(rightFrame - 12, 16 + b),
        mark,
      );
    }
  }

  /// Section 2 (Capabilities): DPWH Program-of-Works schedule matrix —
  /// horizontal timeline rows, vertical dashed phase columns, subtle Gantt
  /// span bars, and diamond milestone markers.
  void _paintScheduleGantt(
    Canvas canvas,
    Size size,
    double leftFrame,
    double rightFrame,
    Paint faint,
    Paint mid,
    Paint iris,
    Paint mark,
  ) {
    const rowH = 64.0;
    const colW = 160.0;

    // Horizontal timeline rows
    for (var y = rowH; y < size.height; y += rowH) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), faint);
    }

    // Vertical dashed milestone columns
    final centerX = size.width / 2;
    final startX = centerX % colW;
    var colIndex = 0;
    for (var x = startX; x < size.width; x += colW) {
      _drawDashedVertical(
        canvas,
        x,
        size.height,
        colIndex.isEven ? mid : faint,
      );
      colIndex++;
    }

    // Subtle Gantt bar spans & diamond milestone nodes
    final barFill = Paint()
      ..color = _Alcove.iris.withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;

    var rowIndex = 0;
    for (var y = rowH; y + rowH < size.height; y += rowH) {
      final barStart = leftFrame + ((rowIndex * 190) % 520);
      final barWidth = 180.0 + ((rowIndex * 70) % 220);
      if (barStart + barWidth < rightFrame) {
        final rect = Rect.fromLTWH(barStart, y + 20, barWidth, 12);
        canvas.drawRect(rect, barFill);
        canvas.drawLine(rect.topLeft, rect.bottomLeft, iris);
        canvas.drawLine(rect.topRight, rect.bottomRight, iris);
        _drawDiamond(canvas, Offset(rect.right, rect.center.dy), 4.5, mark);
      }
      rowIndex++;
    }
  }

  /// Section 3 (Roles & Workflow): Structural steel frame lattice —
  /// wide structural bays, diagonal wind-bracing X-trusses, and circular
  /// pin-joint node rings at intersections.
  void _paintStructuralTruss(
    Canvas canvas,
    Size size,
    double leftFrame,
    double rightFrame,
    Paint faint,
    Paint mid,
    Paint mark,
  ) {
    const bayW = 180.0;
    const bayH = 180.0;
    final startX = (size.width / 2) % bayW;

    for (var x = startX; x < size.width; x += bayW) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), faint);
    }
    for (var y = 0.0; y < size.height; y += bayH) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), faint);
    }

    // Diagonal bracing in checkerboard bays + circular pin-joint rings
    var ix = 0;
    for (var x = startX; x < size.width; x += bayW) {
      var iy = 0;
      for (var y = 0.0; y < size.height; y += bayH) {
        // Pin-joint circle at node
        if ((ix + iy).isEven) {
          canvas.drawCircle(Offset(x, y), 3.5, mark);
        }
        // Diagonal truss brace in selected bays
        if ((ix + iy) % 3 == 0) {
          canvas.drawLine(Offset(x, y), Offset(x + bayW, y + bayH), mid);
        } else if ((ix + iy) % 3 == 1) {
          canvas.drawLine(Offset(x + bayW, y), Offset(x, y + bayH), faint);
        }
        iy++;
      }
      ix++;
    }
  }

  /// Section 4 (FAQs): 30° isometric / axonometric drafting projection lines
  /// paired with sparse vertical plumb lines and triangular datum marks.
  void _paintAxonometricDraft(
    Canvas canvas,
    Size size,
    double leftFrame,
    double rightFrame,
    Paint faint,
    Paint mid,
    Paint mark,
  ) {
    // 30° isometric slope: dy = dx * tan(30°) ≈ dx * 0.57735
    const slope = 0.57735;
    const stepY = 84.0;
    final rise = size.width * slope;

    for (var y0 = -rise; y0 < size.height + rise; y0 += stepY) {
      final isMajor = ((y0 / stepY).round() % 3) == 0;
      final p = isMajor ? mid : faint;
      canvas.drawLine(Offset(0, y0), Offset(size.width, y0 + rise), p);
      canvas.drawLine(Offset(0, y0 + rise), Offset(size.width, y0), faint);
    }

    // Sparse vertical plumb lines every 216px
    final startX = (size.width / 2) % 216.0;
    for (var x = startX; x < size.width; x += 216.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), faint);
    }

    // Triangular datum marks along outer rails
    if (isWide) {
      for (var y = stepY; y < size.height; y += stepY * 2) {
        final path = Path()
          ..moveTo(leftFrame - 4, y + 4)
          ..lineTo(leftFrame + 4, y + 4)
          ..lineTo(leftFrame, y - 3)
          ..close();
        canvas.drawPath(path, mark);
      }
    }
  }

  /// Section 5 (Footer): Drawing-sheet title-block compartments & graduated
  /// architectural scale bar along the top edge.
  void _paintTitleBlockRuler(
    Canvas canvas,
    Size size,
    double leftFrame,
    double rightFrame,
    Paint faint,
    Paint mid,
    Paint mark,
  ) {
    // Graduated scale ticks along the top border (y = 0)
    var i = 0;
    for (var x = leftFrame; x <= rightFrame; x += 16.0) {
      final tickH = (i % 8 == 0)
          ? 14.0
          : (i % 4 == 0)
          ? 9.0
          : 5.0;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, tickH),
        (i % 8 == 0) ? mark : mid,
      );
      i++;
    }

    // Subtle horizontal title-block baseline near the bottom + vertical compartments
    if (size.height > 24) {
      canvas.drawLine(
        Offset(leftFrame, size.height - 12),
        Offset(rightFrame, size.height - 12),
        faint,
      );
    }
    if (isWide) {
      for (final frac in const [0.34, 0.68]) {
        final x = leftFrame + (rightFrame - leftFrame) * frac;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), faint);
      }
    }
  }

  void _drawDashedVertical(
    Canvas canvas,
    double x,
    double height,
    Paint paint,
  ) {
    const dash = 6.0;
    const gap = 6.0;
    for (var y = 0.0; y < height; y += dash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + dash, height)),
        paint,
      );
    }
  }

  void _drawDiamond(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArchitecturalGridPainter oldDelegate) =>
      oldDelegate.pattern != pattern ||
      oldDelegate.isWide != isWide ||
      oldDelegate.splitFraction != splitFraction;
}

// ---------------------------------------------------------------------------
// Shared interactive primitives
// ---------------------------------------------------------------------------

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _InteractiveRegion(
      semanticLabel: label,
      onPressed: onPressed,
      builder: (hovered, focused) => AnimatedContainer(
        duration: AppMotion.fast,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 24,
          vertical: compact ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: hovered ? _Alcove.irisHover : _Alcove.iris,
          border: focused ? Border.all(color: _Alcove.ink, width: 2) : null,
        ),
        child: Text(
          label,
          style: _Alcove.body(
            compact ? 14 : 14.5,
            weight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: compact ? 0.2 : 0.6,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _SubtleLink extends StatelessWidget {
  const _SubtleLink({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _InteractiveRegion(
      semanticLabel: label,
      onPressed: onPressed,
      builder: (hovered, focused) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                style:
                    _Alcove.body(
                      15,
                      weight: FontWeight.w600,
                      color: hovered || focused ? _Alcove.iris : _Alcove.ink,
                    ).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: hovered || focused
                          ? _Alcove.iris
                          : _Alcove.bronzeRule,
                      decorationThickness: 1.5,
                    ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              icon,
              size: 16,
              color: hovered || focused ? _Alcove.iris : _Alcove.bronze,
            ),
          ],
        ),
      ),
    );
  }
}

class _InteractiveRegion extends StatefulWidget {
  const _InteractiveRegion({
    required this.semanticLabel,
    required this.onPressed,
    required this.builder,
    this.expanded,
  });

  final String semanticLabel;
  final VoidCallback onPressed;
  final Widget Function(bool hovered, bool focused) builder;
  final bool? expanded;

  @override
  State<_InteractiveRegion> createState() => _InteractiveRegionState();
}

class _InteractiveRegionState extends State<_InteractiveRegion> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: widget.expanded,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: widget.builder(_hovered, _focused),
        ),
      ),
    );
  }
}
