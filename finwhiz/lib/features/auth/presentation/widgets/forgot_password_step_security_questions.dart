import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../../../shared/widgets/animated_input_field.dart';
import '../../providers/forgot_password_provider.dart';

class ForgotPasswordStepSecurityQuestions extends StatefulWidget {
  const ForgotPasswordStepSecurityQuestions({super.key});

  @override
  State<ForgotPasswordStepSecurityQuestions> createState() =>
      _ForgotPasswordStepSecurityQuestionsState();
}

class _ForgotPasswordStepSecurityQuestionsState extends State<ForgotPasswordStepSecurityQuestions> {
  final Map<String, TextEditingController> _controllers = {};
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers.values) { c.dispose(); }
    super.dispose();
  }

  TextEditingController _controllerFor(String questionId) {
    return _controllers.putIfAbsent(questionId, () => TextEditingController());
  }

  Future<void> _onSubmit() async {
    setState(() => _error = null);
    final provider = context.read<ForgotPasswordProvider>();

    final answers = <String, String>{};
    for (final q in provider.securityQuestions) {
      final answer = _controllerFor(q.questionId).text.trim();
      if (answer.isEmpty) {
        setState(() => _error = 'Please answer both security questions.');
        return;
      }
      answers[q.questionId] = answer;
    }

    final success = await provider.verifySecurityAnswers(answers);
    if (!mounted) return;
    if (!success) {
      setState(() => _error = provider.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<ForgotPasswordProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Answer Your Security Questions', style: sc.headlineLG, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(
          'For extra security, answer both questions you set up earlier.',
          style: sc.bodySM,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        ...provider.securityQuestions.map((q) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q.prompt, style: sc.labelSM.copyWith(color: sc.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  AnimatedInputField(
                    controller: _controllerFor(q.questionId),
                    hint: 'Your answer',
                    prefixIcon: Icons.help_outline_rounded,
                    textInputAction: TextInputAction.next,
                  ),
                ],
              ),
            )),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: sc.bodySM.copyWith(color: sc.error), textAlign: TextAlign.center),
        ],
        const SizedBox(height: 16),
        AnimatedButton(label: 'Continue', onPressed: _onSubmit, isLoading: provider.isLoading),
      ],
    );
  }
}
