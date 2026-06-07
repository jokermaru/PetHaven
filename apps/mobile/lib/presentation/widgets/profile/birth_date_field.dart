import 'package:flutter/material.dart';

class BirthDateField {
  BirthDateField._();

  static String format(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static DateTime? parse(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  static Future<DateTime?> pick({
    required BuildContext context,
    DateTime? initialDate,
  }) async {
    final now = DateTime.now();

    return showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
  }
}

class BirthDatePickerButton extends StatelessWidget {
  const BirthDatePickerButton({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await BirthDateField.pick(
      context: context,
      initialDate: value,
    );

    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = value == null
        ? 'Select date of birth'
        : BirthDateField.format(value!);

    return OutlinedButton.icon(
      onPressed: enabled ? () => _pick(context) : null,
      icon: const Icon(Icons.calendar_month_outlined),
      label: Text(label),
    );
  }
}
