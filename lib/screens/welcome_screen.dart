import '../widgets/mr_lam.dart';
import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import '../services/tracking_service.dart';
import '../theme/app_theme.dart';
import '../widgets/meadow.dart';
import '../widgets/streak_flame.dart';
import 'analytics_screen.dart';
import 'auth/login_screen.dart';
import 'career_screen.dart';
import 'home_screen.dart';
import 'lab_screen.dart';
import 'profile_screen.dart';
import 'streak_screen.dart';

/// The hub: classroom / code lab / career, with streak, stats and XP.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static void logout(BuildContext context) {
    AuthService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (_) => false,
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('leave class?'),
        content: const Text('Going back will log you out of lamcode.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('stay')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('log out')),
        ],
      ),
    );
    if (ok == true && context.mounted) logout(context);
  }

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    TrackingService.screen = 'home hub';
    final student = AuthService.currentStudent;
    return Scaffold(
      backgroundColor: LamColors.sky4,
      body: Stack(
        children: [
          const Positioned.fill(child: MeadowBackground(hills: .46, seed: 4, flowers: 16)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      children: [
                        // ---------------- header ----------------
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            LamBackButton(onPressed: () => _confirmLogout(context)),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('lamcode', style: LamText.h(38).copyWith(letterSpacing: -1, height: .9)),
                                const SizedBox(height: 3),
                                Text('learn. animate. master', style: LamText.h(10.5, weight: FontWeight.w700)),
                              ],
                            ),
                            const Spacer(),
                            if (student != null)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .88),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    'hi, ${student.displayName.toLowerCase()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: LamText.h(14),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // ---------------- streak / stats / xp ----------------
                        FutureBuilder<void>(
                          future: Analytics.load(),
                          builder: (context, _) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _HubButton(
                                art: HubIcon.streak,
                                label: '${StreakData.current} days',
                                onTap: () => _open(context, const StreakScreen()),
                              ),
                              _HubButton(
                                art: HubIcon.stats,
                                label: 'my stats',
                                onTap: () => _open(context, const AnalyticsScreen()),
                              ),
                              _HubButton(
                                art: HubIcon.xp,
                                label: '${formatThousands(xpFromLog(Analytics.log))} xp',
                                onTap: () => _open(context, const StreakScreen()),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ---------------- main pills ----------------
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Column(
                            children: [
                              LamPill(
                                label: 'classroom',
                                height: 62,
                                fontSize: 32,
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const HomeScreen(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 18),
                              LamPill(
                                label: 'code lab',
                                height: 62,
                                fontSize: 32,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LabScreen(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 18),
                              LamPill(
                                label: 'career',
                                height: 62,
                                fontSize: 32,
                                onTap: () => _open(context, const CareerScreen()),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 150),

                        // ---------------- "me" ----------------
                        Align(
                          alignment: Alignment.bottomRight,
                          child: GestureDetector(
                            onTap: () => _open(context, const ProfileScreen()),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const LamAvatar(size: 64),
                                const SizedBox(height: 2),
                                Text('me', style: LamText.h(17)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const MrLam('login'),
        ],
      ),
    );
  }
}

class _HubButton extends StatelessWidget {
  final HubIcon art;
  final String label;
  final VoidCallback onTap;
  const _HubButton({required this.art, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HubIconArt(art, width: 80),
          const SizedBox(height: 2),
          Text(label, style: LamText.h(14)),
        ],
      ),
    );
  }
}
