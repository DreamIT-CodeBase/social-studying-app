import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:social_study_app/core/constants/spacing.dart';
import 'package:social_study_app/core/routing/routes.dart';
import 'package:social_study_app/core/theme/theme_manager.dart';
import 'package:social_study_app/features/auth/presentation/auth_notifier.dart';
import 'package:social_study_app/features/screen_time/widgets/accessibility_disclosure_dialog.dart';
import 'package:social_study_app/shared/models/user.dart';
import 'package:social_study_app/shared/services/app_feedback_service.dart';
import 'package:social_study_app/shared/widgets/delete_account_dialog.dart';

Future<void> _openProfileAction(
  BuildContext context,
  Future<bool> Function() action,
  String errorMessage,
) async {
  try {
    if (await action()) return;
  } catch (_) {
    // The platform can reject an intent when no compatible app is installed.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage)),
    );
  }
}

// ─── Colours matching the reference exactly ───────────────────────────────
const _kSkyTop = Color(0xFFB8EBF7); // pale sky blue
const _kSkyBottom = Color(0xFF7DD5EE); // deeper sky at horizon
const _kCream = Color(0xFFFFFFFF); // clean white body
const _kAmberL = Color(0xFFFFBF3C); // amber card left
const _kAmberR = Color(0xFFFFD86B); // amber card right (lighter)
const _kMenuBg = Color(0xFFFFFFFF);
const _kMenuText = Color(0xFF2C2C2C);
const _kChevron = Color(0xFFCCCCCC);
const _kNameColor = Color(0xFF1A1A2E);
const _kSubColor = Color(0xFF7A7A8C);
const _kTreeGreen = Color(0xFF4CAF50);
const _kTreeDark = Color(0xFF388E3C);
const _kTrunk = Color(0xFF8D6E63);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(appThemeModeProvider) == AppThemeMode.mature) {
      return const _CollegeProfileScreen();
    }

    final authState = ref.watch(authNotifierProvider).valueOrNull;
    final currentUser = authState?.maybeWhen(
      authenticated: (user) => user,
      orElse: () => null,
    );

    final displayName = currentUser?.displayName ?? 'User';
    final email = currentUser?.email ?? 'user@example.com';
    final gradeLevel = currentUser?.gradeLevel;

    // avatar initial
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark ? const Color(0xFF070714) : _kCream;

    // Sky section height
    const double skyH = 260;
    // Avatar radius
    const double avatarR = 48.0;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // ── Cream body (full height) ───────────────────────────────────
          Positioned.fill(
            child: Container(color: bgColor),
          ),

          // ── Sky header ────────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: skyH,
            child: CustomPaint(
              painter: _SkyPainter(isDark: isDark),
            ),
          ),

          // ── Left tree decoration ──────────────────────────────────────
          Positioned(
            top: skyH - 100,
            left: -10,
            child: _TreeDecoration(mirrored: false, isDark: isDark),
          ),

          // ── Right tree decoration ─────────────────────────────────────
          Positioned(
            top: skyH - 100,
            right: -10,
            child: _TreeDecoration(mirrored: true, isDark: isDark),
          ),

          // ── Content ───────────────────────────────────────────────────
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // top bar sits inside sky area
                  SizedBox(
                    height: MediaQuery.of(context).padding.top + 14,
                  ),
                  _TopBar(
                    onBack: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                    onEdit: () =>
                        _showEditProfileDialog(context, ref, currentUser),
                  ),

                  // space before avatar — leaves room for sky section
                  const SizedBox(height: 36),

                  // Avatar centred with edit badge
                  GestureDetector(
                    onTap: () =>
                        _showEditProfileDialog(context, ref, currentUser),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _AvatarBadge(
                            initial: initial, radius: avatarR, isDark: isDark),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF070714)
                                    : Colors.white,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Name with edit pencil
                  InkWell(
                    onTap: () =>
                        _showEditProfileDialog(context, ref, currentUser),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : _kNameColor,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: isDark ? Colors.white54 : _kSubColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Email
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? const Color(0xFF8888AA) : _kSubColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Grade Level Badge
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () =>
                        _showEditProfileDialog(context, ref, currentUser),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF312E81).withValues(alpha: 0.5)
                            : const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF4F46E5)
                              : const Color(0xFFC7D2FE),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.school_rounded,
                            size: 14,
                            color: isDark
                                ? const Color(0xFFA5B4FC)
                                : const Color(0xFF4F46E5),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            gradeLevel != null
                                ? _formatGradeLevel(gradeLevel)
                                : 'Tap to set grade level',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFA5B4FC)
                                  : const Color(0xFF4F46E5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: Spacing.xl + 4),

                  // ── Amber promo card ─────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _PromoCard(isDark: isDark),
                  ),

                  const SizedBox(height: Spacing.xl),

                  // ── Menu list ────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _MenuCard(
                      isDark: isDark,
                      items: [
                        _MenuItem(
                          icon: Icons.person_outline_rounded,
                          label: 'Edit Profile & Grade Level',
                          onTap: () =>
                              _showEditProfileDialog(context, ref, currentUser),
                        ),
                        _MenuItem(
                          icon: Icons.palette_rounded,
                          label: 'Experience Style',
                          onTap: () => context.push(AppRoutes.themeSelection),
                        ),
                        _MenuItem(
                          icon: Icons.accessibility_new_rounded,
                          label: 'Accessibility & Study Protection',
                          onTap: () {
                            showAccessibilityProminentDisclosureDialog(
                              context,
                              onAccept: () {
                                context
                                    .push(AppRoutes.studentScreenTimeSettings);
                              },
                            );
                          },
                        ),
                        _MenuItem(
                          icon: Icons.screen_lock_portrait_rounded,
                          label: 'Screen Time & Focus Controls',
                          onTap: () =>
                              context.push(AppRoutes.studentScreenTimeSettings),
                        ),
                        if (AppFeedbackService.hasPlayListing) ...[
                          _MenuItem(
                            icon: Icons.star_outline_rounded,
                            label: 'Rate the app',
                            onTap: () => _openProfileAction(
                              context,
                              AppFeedbackService.rateApp,
                              'Could not open the Play Store listing.',
                            ),
                          ),
                          _MenuItem(
                            icon: Icons.share_outlined,
                            label: 'Share the app',
                            onTap: () => _openProfileAction(
                              context,
                              () async {
                                await AppFeedbackService.shareApp();
                                return true;
                              },
                              'Could not open sharing options.',
                            ),
                          ),
                        ],
                        _MenuItem(
                          icon: Icons.feedback_outlined,
                          label: 'Send feedback',
                          onTap: () => _openProfileAction(
                            context,
                            AppFeedbackService.sendFeedback,
                            'No email app is available to send feedback.',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: Spacing.xl),

                  // ── Sign out ─────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _SignOutTile(
                      onTap: () => _confirmSignOut(context, ref),
                    ),
                  ),

                  const SizedBox(height: Spacing.md),

                  // ── Delete Account & Data ─────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _DeleteAccountTile(
                      onTap: () => showDeleteAccountDialog(context, ref),
                    ),
                  ),

                  SizedBox(
                    height: MediaQuery.of(context).padding.bottom + 28,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
              ref.read(authNotifierProvider.notifier).signOut();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

/// A quiet, professional account page for the Teen & College experience.
/// The kids experience intentionally keeps the illustrated profile above.
class _CollegeProfileScreen extends ConsumerWidget {
  const _CollegeProfileScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider).valueOrNull;
    final currentUser = authState?.maybeWhen(
      authenticated: (user) => user,
      orElse: () => null,
    );
    final displayName = currentUser?.displayName ?? 'User';
    final email = currentUser?.email ?? 'user@example.com';
    final gradeLevel = currentUser?.gradeLevel;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF0F172A) : Colors.white;
    final surface = isDark ? const Color(0xFF172033) : Colors.white;
    final border = isDark ? const Color(0xFF26344D) : const Color(0xFFE2E8F0);
    final primaryText = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryText =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        title: const Text('Profile',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showEditProfileDialog(context, ref, currentUser),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.account_circle_rounded,
                      size: 46, color: Color(0xFF2563EB)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: primaryText)),
                      const SizedBox(height: 4),
                      Text(email,
                          style: TextStyle(fontSize: 13, color: secondaryText),
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () =>
                            _showEditProfileDialog(context, ref, currentUser),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.school_rounded,
                                  size: 12, color: secondaryText),
                              const SizedBox(width: 4),
                              Text(
                                gradeLevel != null
                                    ? _formatGradeLevel(gradeLevel)
                                    : 'Set study level',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      _showEditProfileDialog(context, ref, currentUser),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit Profile',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Preferences',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: secondaryText)),
          const SizedBox(height: 8),
          _CollegeSettingsCard(
            surface: surface,
            border: border,
            children: [
              _CollegeSettingsTile(
                icon: Icons.badge_outlined,
                title: 'Edit Profile & Grade Level',
                subtitle: 'Update your display name and academic level',
                onTap: () => _showEditProfileDialog(context, ref, currentUser),
              ),
              _CollegeSettingsTile(
                icon: Icons.palette_outlined,
                title: 'Experience style',
                subtitle: 'Change your study environment',
                onTap: () => context.push(AppRoutes.themeSelection),
              ),
              _CollegeSettingsTile(
                icon: Icons.accessibility_new_rounded,
                title: 'Accessibility & Study Protection',
                subtitle: 'View permission disclosure & focus settings',
                onTap: () {
                  showAccessibilityProminentDisclosureDialog(
                    context,
                    onAccept: () {
                      context.push(AppRoutes.studentScreenTimeSettings);
                    },
                  );
                },
              ),
              _CollegeSettingsTile(
                icon: Icons.screen_lock_portrait_outlined,
                title: 'Screen Time & Focus Controls',
                subtitle: 'Manage apps, shields, and study conversion',
                onTap: () => context.push(AppRoutes.studentScreenTimeSettings),
              ),
              if (AppFeedbackService.hasPlayListing) ...[
                _CollegeSettingsTile(
                  icon: Icons.star_outline_rounded,
                  title: 'Rate the app',
                  subtitle: 'Share your review on Google Play',
                  onTap: () => _openProfileAction(
                    context,
                    AppFeedbackService.rateApp,
                    'Could not open the Play Store listing.',
                  ),
                ),
                _CollegeSettingsTile(
                  icon: Icons.share_outlined,
                  title: 'Share the app',
                  subtitle: 'Invite someone to study with you',
                  onTap: () => _openProfileAction(
                    context,
                    () async {
                      await AppFeedbackService.shareApp();
                      return true;
                    },
                    'Could not open sharing options.',
                  ),
                ),
              ],
              _CollegeSettingsTile(
                icon: Icons.feedback_outlined,
                title: 'Send feedback',
                subtitle: 'Tell us what could work better',
                onTap: () => _openProfileAction(
                  context,
                  AppFeedbackService.sendFeedback,
                  'No email app is available to send feedback.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _CollegeSettingsCard(
            surface: surface,
            border: border,
            children: [
              _CollegeSettingsTile(
                icon: Icons.logout_rounded,
                title: 'Sign out',
                subtitle: 'Sign out of this account',
                isDestructive: true,
                onTap: () => _confirmSignOut(context, ref),
              ),
              _CollegeSettingsTile(
                icon: Icons.delete_forever_rounded,
                title: 'Delete Account & Data',
                subtitle:
                    'Permanently remove your account and all associated data',
                isDestructive: true,
                onTap: () => showDeleteAccountDialog(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626)),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
              ref.read(authNotifierProvider.notifier).signOut();
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _CollegeSettingsCard extends StatelessWidget {
  const _CollegeSettingsCard(
      {required this.surface, required this.border, required this.children});
  final Color surface;
  final Color border;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
        color: surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
        child: Column(children: children),
      );
}

class _CollegeSettingsTile extends StatelessWidget {
  const _CollegeSettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDestructive
        ? const Color(0xFFDC2626)
        : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155));
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: color),
      title: Text(title,
          style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right_rounded,
          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
    );
  }
}

// ─── Sky painter ───
class _SkyPainter extends CustomPainter {
  const _SkyPainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final skyTop = isDark ? const Color(0xFF13132A) : _kSkyTop;
    final skyBottom = isDark ? const Color(0xFF1E1B4B) : _kSkyBottom;

    final gradient = LinearGradient(
      colors: [skyTop, skyBottom],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 28)
      ..quadraticBezierTo(size.width / 2, size.height + 10, 0, size.height - 28)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── Decorative tree ────────────────────────────────────────────────────────
class _TreeDecoration extends StatelessWidget {
  const _TreeDecoration({required this.mirrored, required this.isDark});
  final bool mirrored;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: mirrored ? -1 : 1,
      child: CustomPaint(
        size: const Size(80, 110),
        painter: _TreePainter(isDark: isDark),
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  const _TreePainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final trunkPaint = Paint()
      ..color = isDark ? const Color(0xFF475569) : _kTrunk;
    final leafPaint1 = Paint()
      ..color = isDark ? const Color(0xFF312E81) : _kTreeGreen;
    final leafPaint2 = Paint()
      ..color = isDark ? const Color(0xFF1E1B4B) : _kTreeDark;

    // trunk
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.44, size.height * 0.6, size.width * 0.12,
            size.height * 0.4),
        const Radius.circular(4),
      ),
      trunkPaint,
    );

    // Bottom foliage layer (widest)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.7),
        width: size.width * 0.9,
        height: size.height * 0.35,
      ),
      leafPaint1,
    );

    // Middle foliage
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.52),
        width: size.width * 0.7,
        height: size.height * 0.32,
      ),
      leafPaint2,
    );

    // Top foliage
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.32),
        width: size.width * 0.5,
        height: size.height * 0.28,
      ),
      leafPaint1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── Top bar ────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onEdit});
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleCol = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final btnIconCol = isDark ? Colors.white : const Color(0xFF2C2C2C);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _CircleBtn(
            onTap: onBack,
            child:
                Icon(Icons.chevron_left_rounded, color: btnIconCol, size: 24),
          ),
          Expanded(
            child: Text(
              'Profile',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: titleCol,
              ),
            ),
          ),
          _CircleBtn(
            onTap: onEdit,
            child: Icon(Icons.edit_outlined, color: btnIconCol, size: 18),
          ),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol =
        isDark ? const Color(0xFF1A1A3A) : Colors.white.withValues(alpha: 0.55);
    final borderColor = isDark ? const Color(0xFF2A2A50) : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: bgCol,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: isDark ? 1.2 : 0.0),
          boxShadow: const [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

// ─── Avatar ─────────────────────────────────────────────────────────────────
class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge(
      {required this.initial, required this.radius, required this.isDark});
  final String initial;
  final double radius;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ringBg = isDark ? const Color(0xFF1E1B4B) : Colors.white;
    final badgeBg = isDark ? const Color(0xFF312E81) : const Color(0xFFFDE8C8);
    final textCol = isDark ? const Color(0xFF818CF8) : const Color(0xFFE65100);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ringBg,
        boxShadow: const [
          BoxShadow(
              color: Color(0x30000000), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      padding: const EdgeInsets.all(5),
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: badgeBg,
        ),
        child: Center(
          child: Text(
            initial,
            style: TextStyle(
              fontSize: radius * 0.9,
              fontWeight: FontWeight.w900,
              color: textCol,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Promo amber card ───────────────────────────────────────────────────────
class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final gradientColors = isDark
        ? const [Color(0xFF3B0764), Color(0xFF1E1B4B)]
        : const [_kAmberL, _kAmberR];

    final shadowColor = isDark
        ? const Color(0xFF3B0764).withValues(alpha: 0.4)
        : const Color(0x55FFA000);

    final titleCol = isDark ? Colors.white : const Color(0xFF3E2000);
    final descCol = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF5A3300);
    final btnBg = isDark ? const Color(0xFF7C5CFC) : Colors.white;
    final btnText = isDark ? Colors.white : const Color(0xFFCC6B00);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text('⭐ ', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 4),
              Text(
                'Grow Your Study Power',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: titleCol,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Unlock your full study superpower! Get access to\nAI questions, adaptive flashcards, and live\nanalytics from the engine.',
            style: TextStyle(
              fontSize: 12,
              color: descCol,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: btnBg,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 6,
                      offset: Offset(0, 2)),
                ],
              ),
              child: Text(
                'Start My Quest Now',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: btnText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Menu card ──────────────────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items, required this.isDark});
  final List<_MenuItem> items;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF13132A) : _kMenuBg;
    final borderColor =
        isDark ? const Color(0xFF2A2A50) : const Color(0xFFF0F0F0);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: isDark ? 1.5 : 0.0),
        boxShadow: const [
          BoxShadow(
              color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1)
              Divider(height: 1, thickness: 1, color: borderColor, indent: 54),
          ],
        ],
      ),
    );
  }
}

// ─── Menu item ──────────────────────────────────────────────────────────────
class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final iconBg = isDark ? const Color(0xFF1A1A3A) : const Color(0xFFF2F2F2);
    final iconCol = isDark ? const Color(0xFFA78BFA) : const Color(0xFF555555);
    final textCol = isDark ? Colors.white : _kMenuText;
    final chevronCol = isDark ? const Color(0xFF475569) : _kChevron;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: iconCol),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textCol,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: chevronCol, size: 22),
          ],
        ),
      ),
    );
  }
}

// ─── Sign-out tile ───────────────────────────────────────────────────────────
class _SignOutTile extends StatelessWidget {
  const _SignOutTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF13132A) : _kMenuBg;
    final borderColor =
        isDark ? const Color(0xFF2A2A50) : const Color(0xFFF0F0F0);
    final iconBg = isDark ? const Color(0xFF451A1A) : const Color(0xFFFEEAEA);
    const iconColor = Color(0xFFE53935);
    const textCol = Color(0xFFE53935);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: isDark ? 1.5 : 0.0),
          boxShadow: const [
            BoxShadow(
                color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.logout_rounded, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Sign Out',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textCol,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: isDark ? const Color(0xFF475569) : _kChevron, size: 22),
          ],
        ),
      ),
    );
  }
}

// ─── Delete Account tile ───────────────────────────────────────────────────
class _DeleteAccountTile extends StatelessWidget {
  const _DeleteAccountTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF13132A) : _kMenuBg;
    final borderColor =
        isDark ? const Color(0xFF2A2A50) : const Color(0xFFF0F0F0);
    final iconBg = isDark ? const Color(0xFF451A1A) : const Color(0xFFFEEAEA);
    const iconColor = Color(0xFFDC2626);
    const textCol = Color(0xFFDC2626);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: isDark ? 1.5 : 0.0),
          boxShadow: const [
            BoxShadow(
                color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete_forever_rounded,
                  size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delete Account & Data',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textCol,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Permanently delete account and all study data',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: isDark ? const Color(0xFF475569) : _kChevron, size: 22),
          ],
        ),
      ),
    );
  }
}

// ─── Profile editing helpers ──────────────────────────────────────────────────

String _formatGradeLevel(int grade) {
  if (grade <= 5) return 'Grade 5 (Elementary)';
  if (grade <= 8) return 'Middle School (Grade $grade)';
  if (grade == 9) return 'Grade 9 (Freshman)';
  if (grade <= 12) return 'Grade $grade';
  if (grade == 13) return 'College / University';
  return 'Adult Learner';
}

void _showEditProfileDialog(
  BuildContext context,
  WidgetRef ref,
  User? user,
) {
  final nameController = TextEditingController(text: user?.displayName ?? '');
  int? selectedGrade = user?.gradeLevel;

  showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      return StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final grades = <int, String>{
            5: 'Grade 5 / Year 6 (Elementary)',
            6: 'Grade 6 / Year 7',
            7: 'Grade 7 / Year 8',
            8: 'Grade 8 / Year 9',
            9: 'Grade 9 / Year 10 (Freshman)',
            10: 'Grade 10 / Year 11 (Sophomore)',
            11: 'Grade 11 / Year 12 (Junior)',
            12: 'Grade 12 / Year 13 (Senior)',
            13: 'College / University',
            14: 'Lifelong / Adult Learner',
          };

          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.edit_note_rounded, color: Color(0xFF6366F1)),
                SizedBox(width: 8),
                Text('Edit Profile',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Display Name',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Enter your name',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Grade / Study Level',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Calibrates AI questions and automatically switches your experience theme.',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: grades.containsKey(selectedGrade)
                        ? selectedGrade
                        : null,
                    decoration: InputDecoration(
                      hintText: 'Select your grade level',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    items: grades.entries
                        .map(
                          (entry) => DropdownMenuItem<int>(
                            value: entry.key,
                            child: Text(entry.value,
                                style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedGrade = val;
                      });
                    },
                  ),
                  if (selectedGrade != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: selectedGrade! <= 9
                            ? const Color(0xFF10B981).withValues(alpha: 0.12)
                            : const Color(0xFF6366F1).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedGrade! <= 9
                              ? const Color(0xFF10B981).withValues(alpha: 0.3)
                              : const Color(0xFF6366F1).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedGrade! <= 9
                                ? Icons.child_care_rounded
                                : Icons.school_rounded,
                            size: 18,
                            color: selectedGrade! <= 9
                                ? const Color(0xFF10B981)
                                : const Color(0xFF6366F1),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedGrade! <= 9
                                  ? 'Auto Theme: Kids Mascot Mode (Playful & Bronto 🦕)'
                                  : 'Auto Theme: Mature Normal Mode (Clean & Focused 🎓)',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: selectedGrade! <= 9
                                    ? (isDark
                                        ? const Color(0xFF34D399)
                                        : const Color(0xFF065F46))
                                    : (isDark
                                        ? const Color(0xFFA5B4FC)
                                        : const Color(0xFF3730A3)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final newName = nameController.text.trim();
                  if (newName.isNotEmpty) {
                    await ref.read(authNotifierProvider.notifier).updateProfile(
                          displayName: newName,
                          gradeLevel: selectedGrade,
                        );

                    if (selectedGrade != null) {
                      await ref
                          .read(appThemeModeProvider.notifier)
                          .setThemeModeFromGradeLevel(selectedGrade);
                    }

                    if (context.mounted) {
                      final themeText =
                          (selectedGrade != null && selectedGrade! <= 9)
                              ? 'Kids Mascot Mode'
                              : 'Mature Mode';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            selectedGrade != null
                                ? 'Profile updated! Theme switched to $themeText.'
                                : 'Profile updated successfully!',
                          ),
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    }
                  }
                  if (dialogCtx.mounted) {
                    Navigator.of(dialogCtx).pop();
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      );
    },
  );
}
