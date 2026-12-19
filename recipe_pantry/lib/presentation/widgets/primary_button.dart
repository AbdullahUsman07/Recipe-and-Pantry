import 'package:flutter/material.dart';
import '../../app/spacing.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isOutlined;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = icon == null 
    ? Text(label)
    : Row(   
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18),
              const SizedBox(width: Gap.s),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
      ],
    );
    return SizedBox(
      width: double.infinity,
      child: isOutlined
      ? OutlinedButton(onPressed: onPressed, child: child)
      : FilledButton(onPressed: onPressed, child: child)
    );
  }
}
