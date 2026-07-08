import 'package:flutter/material.dart';

class SpouseInfoForm extends StatelessWidget {
  final String fullName;
  final String? phoneNumber;
  final String? nationality;
  final ValueChanged<String> onFullNameChanged;
  final ValueChanged<String?> onPhoneNumberChanged;
  final ValueChanged<String?> onNationalityChanged;
  final String? fullNameError;

  const SpouseInfoForm({
    super.key,
    required this.fullName,
    this.phoneNumber,
    this.nationality,
    required this.onFullNameChanged,
    required this.onPhoneNumberChanged,
    required this.onNationalityChanged,
    this.fullNameError,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Spouse Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '* Required (when married)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: fullName,
              decoration: InputDecoration(
                labelText: "Spouse's Full Name *",
                hintText: "Enter spouse's full name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                errorText: fullNameError,
              ),
              onChanged: onFullNameChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: phoneNumber,
              decoration: InputDecoration(
                labelText: "Spouse's Phone Number",
                hintText: 'Optional',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: onPhoneNumberChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: nationality,
              decoration: InputDecoration(
                labelText: "Spouse's Nationality",
                hintText: 'Optional',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: onNationalityChanged,
            ),
          ],
        ),
      ),
    );
  }
}
