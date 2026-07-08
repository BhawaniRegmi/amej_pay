import 'package:flutter/material.dart';

class SelfieGuidelineCard extends StatelessWidget {
  const SelfieGuidelineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.tertiaryContainer.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.tertiary.withOpacity(0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.tips_and_updates_outlined,
                  color: theme.colorScheme.tertiary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Selfie Guidelines',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildGuideline(context, Icons.face, 'Face should be clearly visible'),
            _buildGuideline(context, Icons.wb_sunny_outlined, 'Good lighting conditions'),
            _buildGuideline(context, Icons.visibility_outlined, 'No sunglasses or hats'),
            _buildGuideline(context, Icons.masks_outlined, 'No face masks'),
            _buildGuideline(context, Icons.texture_outlined, 'Plain background preferred'),
            _buildGuideline(context, Icons.center_focus_strong, 'Look directly at the camera'),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideline(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}