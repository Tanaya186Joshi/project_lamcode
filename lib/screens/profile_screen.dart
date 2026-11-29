import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/rewards.dart';
import '../widgets/meadow.dart';
import '../widgets/streak_flame.dart';
import 'analytics_screen.dart';
import 'streak_screen.dart';
import 'auth/login_screen.dart';

/// "me" – the student's profile.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final student = AuthService.currentStudent;
    return MeadowScaffold(
      title: 'me',
      hills: .55,
      trees: true,
      farHill: true,
      flowers: 14,
      seed: 141,
      body: FutureBuilder<void>(
        future: Analytics.load(),
        builder: (context, _) {
          final rank = rankFor(currentXp());
          final earned = badges().where((b) => b.earned).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              const Center(child: LamAvatar(size: 116)),
              const SizedBox(height: 8),
              Text(
                (student?.displayName ?? 'student').toLowerCase(),
                textAlign: TextAlign.center,
                style: LamText.h(32),
              ),
              if (student != null)
                Text('@${student.username}', textAlign: TextAlign.center, style: LamText.small(color: LamColors.skyText)),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: LamColors.yellow, borderRadius: BorderRadius.circular(99)),
                  child: Text('level ${rank.level} · ${rank.name}', style: LamText.h(15)),
                ),
              ),
              const SizedBox(height: 18),
              Row(children: [
                _stat(const FlameIcon(size: 24), '${StreakData.current}', 'streak'),
                _stat(const XpCoin(size: 24), formatThousands(rank.xp), 'xp'),
                _stat(const Icon(Icons.star_rounded, size: 28, color: LamColors.yellowDeep), '$earned', 'badges'),
              ]),
              const SizedBox(height: 14),
              LamCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(children: [
                  _row(context, 'my stats', Icons.insights_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen()))),
                  const Divider(height: 1),
                  _row(context, 'streak & badges', Icons.local_fire_department_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StreakScreen()))),
                ]),
              ),
              const SizedBox(height: 18),
              LamPill(
                label: 'log out',
                color: LamColors.coral,
                onTap: () {
                  // same as the hub's log-out: clear the session, back to login
                  final nav = Navigator.of(context);
                  AuthService.logout();
                  nav.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(Widget icon, String value, String label) => Expanded(
        child: LamCard(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(children: [
            icon,
            const SizedBox(height: 4),
            FittedBox(child: Text(value, style: LamText.h(22))),
            Text(label, style: LamText.small()),
          ]),
        ),
      );

  Widget _row(BuildContext context, String title, IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(children: [
            Icon(icon, color: LamColors.ink),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: LamText.h(18))),
            const Icon(Icons.chevron_right_rounded, color: LamColors.ink),
          ]),
        ),
      );
}
