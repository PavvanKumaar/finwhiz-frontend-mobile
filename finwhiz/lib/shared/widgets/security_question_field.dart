// lib/shared/widgets/security_question_field.dart
//
// A "pick a question from the catalog + answer it" field — used by both the
// signup wizard's Security Questions step and the post-login setup prompt.

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../features/auth/data/security_questions_api.dart';
import 'animated_input_field.dart';

class SecurityQuestionField extends StatelessWidget {
  const SecurityQuestionField({
    super.key,
    required this.label,
    required this.value,
    required this.excludeId,
    required this.catalog,
    required this.answerController,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final String? excludeId;
  final List<SecurityQuestionPrompt> catalog;
  final TextEditingController answerController;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final available = catalog.where((q) => q.questionId != excludeId).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: sc.labelSM.copyWith(color: sc.onSurfaceVariant)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: sc.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sc.outlineVariant),
          ),
          child: DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            style: sc.bodyMD.copyWith(color: sc.onSurface),
            dropdownColor: sc.surfaceContainerLowest,
            icon: Icon(Icons.expand_more_rounded, color: sc.onSurfaceVariant),
            hint: Text('Select a question',
                style: sc.bodySM.copyWith(color: sc.onSurfaceVariant.withValues(alpha: 0.7))),
            items: available
                .map((q) => DropdownMenuItem(value: q.questionId, child: Text(q.prompt, style: sc.bodyMD)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedInputField(
          controller: answerController,
          hint: 'Your answer',
          prefixIcon: Icons.edit_outlined,
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
