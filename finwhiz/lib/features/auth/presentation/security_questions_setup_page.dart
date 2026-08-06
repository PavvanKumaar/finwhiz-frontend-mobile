// lib/features/auth/presentation/security_questions_setup_page.dart
//
// Route /security-questions-setup. Post-login one-time prompt for existing
// users who don't have security questions configured yet — reached via the
// router redirect in app_router.dart. Self-contained (no dedicated provider),
// mirrors signup_step_profile.dart's style.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/animated_button.dart';
import '../../../shared/widgets/responsive_auth_scaffold.dart';
import '../../../shared/widgets/security_question_field.dart';
import '../data/security_questions_api.dart';

class SecurityQuestionsSetupPage extends StatefulWidget {
  const SecurityQuestionsSetupPage({super.key});

  @override
  State<SecurityQuestionsSetupPage> createState() => _SecurityQuestionsSetupPageState();
}

class _SecurityQuestionsSetupPageState extends State<SecurityQuestionsSetupPage> {
  final _api = SecurityQuestionsApiImpl();
  final _answer1Ctrl = TextEditingController();
  final _answer2Ctrl = TextEditingController();

  List<SecurityQuestionPrompt> _catalog = [];
  String? _question1Id;
  String? _question2Id;
  bool _loadingCatalog = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _answer1Ctrl.dispose();
    _answer2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    try {
      final catalog = await _api.getCatalog();
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _loadingCatalog = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingCatalog = false;
      });
    }
  }

  void _skip() {
    AppRouter.securityQuestionsPromptDismissedThisSession = true;
    context.go('/home');
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    if (_question1Id == null || _question2Id == null) {
      setState(() => _error = 'Please select both security questions.');
      return;
    }
    if (_question1Id == _question2Id) {
      setState(() => _error = 'Please choose two different questions.');
      return;
    }
    if (_answer1Ctrl.text.trim().isEmpty || _answer2Ctrl.text.trim().isEmpty) {
      setState(() => _error = 'Please answer both questions.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await _api.setupQuestions([
        SecurityQuestionAnswer(questionId: _question1Id!, answer: _answer1Ctrl.text.trim()),
        SecurityQuestionAnswer(questionId: _question2Id!, answer: _answer2Ctrl.text.trim()),
      ]);
      if (!mounted) return;
      context.read<AuthProvider>().markSecurityQuestionsConfigured();
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;

    return ResponsiveAuthScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: _loadingCatalog
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(child: CircularProgressIndicator()),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 24),
                    Icon(Icons.shield_outlined, size: 56, color: sc.primary),
                    const SizedBox(height: 16),
                    Text('Secure Your Account', style: sc.headlineLG, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(
                      'Set up 2 security questions so you can recover your account if you forget your password.',
                      style: sc.bodySM,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    SecurityQuestionField(
                      label: 'Question 1',
                      value: _question1Id,
                      excludeId: _question2Id,
                      catalog: _catalog,
                      answerController: _answer1Ctrl,
                      onChanged: (v) => setState(() => _question1Id = v),
                    ),
                    const SizedBox(height: 16),
                    SecurityQuestionField(
                      label: 'Question 2',
                      value: _question2Id,
                      excludeId: _question1Id,
                      catalog: _catalog,
                      answerController: _answer2Ctrl,
                      onChanged: (v) => setState(() => _question2Id = v),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: sc.bodySM.copyWith(color: sc.error), textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 24),
                    AnimatedButton(label: 'Complete Setup', onPressed: _submit, isLoading: _submitting),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _submitting ? null : _skip,
                      child: Text('Skip for now', style: sc.labelSM.copyWith(color: sc.onSurfaceVariant)),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
        ),
      ),
    );
  }
}
