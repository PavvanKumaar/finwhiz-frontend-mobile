// lib/features/auth/presentation/widgets/signup_step_security_questions.dart
//
// §4.4  Form 3 (Security Questions) — replaces the old password-only
// Security step (password is already collected in Form 1/Identity). By the
// time this step is reached in the email flow, tokens already exist (from
// verifyOtp()'s internal login), so this calls the setup API directly and
// doesn't touch SignupProvider. Skippable — "Skip for now" just advances;
// anyone who skips is caught later by the post-login setup prompt.

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../../../shared/widgets/security_question_field.dart';
import '../../data/security_questions_api.dart';

class SignupStepSecurityQuestions extends StatefulWidget {
  const SignupStepSecurityQuestions({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<SignupStepSecurityQuestions> createState() => _SignupStepSecurityQuestionsState();
}

class _SignupStepSecurityQuestionsState extends State<SignupStepSecurityQuestions> {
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

  Future<void> _onContinue() async {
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
      if (mounted) widget.onContinue();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;

    if (_loadingCatalog) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Security Questions', style: sc.headlineLG),
        const SizedBox(height: 6),
        Text(
          'Set up 2 security questions to help recover your account if you forget your password.',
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
        AnimatedButton(label: 'Continue', onPressed: _onContinue, isLoading: _submitting),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _submitting ? null : widget.onContinue,
          child: Text('Skip for now', style: sc.labelSM.copyWith(color: sc.onSurfaceVariant)),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
