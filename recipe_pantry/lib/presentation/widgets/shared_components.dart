import 'package:flutter/material.dart';
import '../../app/spacing.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsGeometry.symmetric(vertical: Gap.s),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class ImagePlaceholder extends StatelessWidget {
  final IconData icon;
  final double aspectRatio;
  final String? badgeText;

  const ImagePlaceholder({
    super.key,
    this.icon = Icons.restaurant,
    this.aspectRatio = 16 / 9,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 44, color: scheme.onSecondaryContainer),
            if (badgeText != null)
              Positioned(
                top: Gap.s,
                right: Gap.s,
                child: Chip(
                  label: Text(badgeText!, style: Theme.of(context).textTheme.labelSmall),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


class AttributionFooter extends StatelessWidget {
  const AttributionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsGeometry.symmetric(vertical: Gap.m),
      child: Text('Recipe data provided by TheMealDB - www.themealdb.com',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),), 
    );
  }
}