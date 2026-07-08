import 'package:apay/features/kyc/domain/entities/marital_status.dart';
import 'package:flutter/material.dart';

class MaritalStatusSelector extends StatelessWidget {
  final MaritalStatus? selectedStatus;
  final ValueChanged<MaritalStatus> onChanged;
  final String? errorText;

  const MaritalStatusSelector({
    super.key,
    this.selectedStatus,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Marital Status',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '* Required',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: MaritalStatus.values.map((status) {
            final isSelected = selectedStatus == status;
            return ChoiceChip(
              label: Text(status.displayName),
              selected: isSelected,
              onSelected: (_) => onChanged(status),
              selectedColor: theme.colorScheme.primaryContainer,
              labelStyle: TextStyle(
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
              ),
            );
          }).toList(),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            errorText!,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
