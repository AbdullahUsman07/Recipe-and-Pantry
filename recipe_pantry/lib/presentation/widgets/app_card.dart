
import 'package:flutter/material.dart';
import '../../app/spacing.dart';

class AppCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.circle,
    this.iconColor,
    this.trailing,
    this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return Card(  
      margin: const EdgeInsets.only(bottom: Gap.s),
      child: ListTile(
        leading: Icon(icon, color: iconColor,),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}