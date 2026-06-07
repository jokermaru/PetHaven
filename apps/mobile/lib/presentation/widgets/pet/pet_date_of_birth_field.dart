import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class PetDateOfBirthField extends StatelessWidget {
  const PetDateOfBirthField({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool enabled;

  static String formatForApi(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static DateTime? tryParseApi(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return null;
    return _dateOnly(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayText = value == null ? null : _formatDisplay(value!);

    return FormField<DateTime>(
      initialValue: value,
      builder: (field) {
        return InkWell(
          onTap: enabled ? () => _openPicker(context) : null,
          borderRadius: BorderRadius.circular(18),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Date of birth',
              hintText: 'Select date',
              suffixIcon: Icon(
                Icons.calendar_month_rounded,
                color: enabled
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              errorText: field.errorText,
            ),
            child: Text(
              displayText ?? 'Select date',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: displayText == null
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onSurface,
                fontWeight: displayText == null ? FontWeight.w500 : FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(today.year - 30);

    final picked = await showCalendarDatePicker2Dialog(
      context: context,
      value: value != null ? [_dateOnly(value!)] : [],
      dialogSize: const Size(340, 430),
      borderRadius: BorderRadius.circular(28),
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single,
        firstDate: firstDate,
        lastDate: today,
        currentDate: today,
        selectedDayHighlightColor: AppTheme.primary,
        selectedDayTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        todayTextStyle: TextStyle(
          color: AppTheme.primary,
          fontWeight: FontWeight.w700,
        ),
        dayTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        weekdayLabelTextStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        controlsTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
        centerAlignModePicker: true,
        dayBorderRadius: BorderRadius.circular(12),
        okButton: Text(
          'Done',
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        cancelButton: Text(
          'Cancel',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );

    if (!context.mounted) return;

    if (picked == null) return;

    final selected = picked.whereType<DateTime>().map(_dateOnly).firstOrNull;
    onChanged(selected);
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _formatDisplay(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
