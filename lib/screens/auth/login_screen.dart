import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
import '../../widgets/mr_lam.dart';
import '../teacher/teacher_dashboard_screen.dart';
import '../welcome_screen.dart';

/// Single screen for both "Log in" and "Create account".
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _teacherCodeController = TextEditingController();
  bool _asTeacher = false;

  bool _isRegister = false;
  bool _loading = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _teacherCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    final result = _isRegister
        ? await AuthService.register(
            username,
            password,
            fullName: _nameController.text.trim(),
            teacher: _asTeacher,
            teacherCode: _teacherCodeController.text.trim(),
          )
        : await AuthService.login(username, password);

    if (!mounted) return;

    if (result.success) {
      final teacher = AuthService.currentStudent?.isTeacher ?? false;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => teacher ? const TeacherDashboardScreen() : const WelcomeScreen(),
        ),
      );
    } else {
      setState(() {
        _loading = false;
        _error = result.message;
      });
    }
  }

  void _setMode(bool register) {
    if (_loading || register == _isRegister) return;
    setState(() {
      _isRegister = register;
      _error = null;
    });
  }

  Widget _modeTab(String label, bool register) {
    final active = _isRegister == register;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setMode(register),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? LamColors.yellow : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            label,
            style: LamText.h(17, color: active ? LamColors.ink : const Color(0xFF7A746A)),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 6, bottom: 6),
        child: Text(text, style: LamText.small()),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LamColors.sky4,
      body: Stack(
        children: [
          const Positioned.fill(child: MeadowBackground(hills: .34, seed: 11, flowers: 16)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'lamcode',
                          textAlign: TextAlign.center,
                          style: LamText.h(54).copyWith(letterSpacing: -1.2, height: .95),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'learn. animate. master',
                          textAlign: TextAlign.center,
                          style: LamText.h(13, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 26),
                        LamCard(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1ECDF),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(children: [
                                  _modeTab('log in', false),
                                  _modeTab('sign up', true),
                                ]),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isRegister
                                    ? 'Create your student account'
                                    : 'Student login',
                                textAlign: TextAlign.center,
                                style: LamText.small(),
                              ),
                              const SizedBox(height: 14),
                              if (_isRegister) ...[
                                _label('full name (optional)'),
                                TextFormField(
                                  controller: _nameController,
                                  textInputAction: TextInputAction.next,
                                  style: LamText.b(16, weight: FontWeight.w700),
                                  decoration: const InputDecoration(
                                    hintText: 'Full name (optional)',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  decoration: BoxDecoration(
                                    color: _asTeacher ? const Color(0xFFFFF4CC) : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: LamColors.ink, width: 2),
                                  ),
                                  child: SwitchListTile(
                                    value: _asTeacher,
                                    onChanged: _loading ? null : (v) => setState(() => _asTeacher = v),
                                    title: Text("i'm a teacher", style: LamText.h(16)),
                                    subtitle: Text('see every student\'s progress & insights',
                                        style: LamText.small()),
                                    secondary: const Icon(Icons.co_present_rounded, color: LamColors.ink),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                  ),
                                ),
                                if (_asTeacher) ...[
                                  const SizedBox(height: 12),
                                  _label('teacher code'),
                                  TextFormField(
                                    controller: _teacherCodeController,
                                    obscureText: true,
                                    style: LamText.b(16, weight: FontWeight.w700),
                                    decoration: const InputDecoration(
                                      hintText: 'Code from your school admin',
                                      prefixIcon: Icon(Icons.key_rounded),
                                    ),
                                    validator: (v) => _isRegister && _asTeacher && (v ?? '').trim().isEmpty
                                        ? 'Enter the teacher code'
                                        : null,
                                  ),
                                ],
                                const SizedBox(height: 12),
                              ],
                              _label('username'),
                              TextFormField(
                                controller: _usernameController,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                style: LamText.b(16, weight: FontWeight.w700),
                                decoration: const InputDecoration(
                                  hintText: 'Username',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (v) {
                                  final value = (v ?? '').trim();
                                  if (value.isEmpty) return 'Enter your username';
                                  if (_isRegister &&
                                      !RegExp(r'^[A-Za-z0-9_.]{3,20}$')
                                          .hasMatch(value)) {
                                    return '3-20 chars: letters, numbers, _ or .';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              _label('password'),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _hidePassword,
                                onFieldSubmitted: (_) => _loading ? null : _submit(),
                                style: LamText.b(16, weight: FontWeight.w700),
                                decoration: InputDecoration(
                                  hintText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _hidePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                    onPressed: () =>
                                        setState(() => _hidePassword = !_hidePassword),
                                  ),
                                ),
                                validator: (v) {
                                  final value = v ?? '';
                                  if (value.isEmpty) return 'Enter your password';
                                  if (_isRegister && value.length < 6) {
                                    return 'At least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFE3E0),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: LamText.b(13.5, weight: FontWeight.w700, color: const Color(0xFFB0342B)),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              LamPill(
                                label: _isRegister ? 'create account' : "let's go",
                                height: 54,
                                fontSize: 22,
                                onTap: _loading ? null : _submit,
                                child: _loading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.8,
                                          color: LamColors.ink,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: _loading ? null : () => _setMode(!_isRegister),
                                child: Text(
                                  _isRegister
                                      ? 'Already have an account? Log in'
                                      : 'New here? Create an account',
                                  style: LamText.b(14, weight: FontWeight.w800).copyWith(
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const MrLamFigure(width: 96),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 70),
                                child: LamBubble(
                                  _isRegister
                                      ? 'a new student! come in, come in.'
                                      : 'welcome back! class is about to begin.',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
