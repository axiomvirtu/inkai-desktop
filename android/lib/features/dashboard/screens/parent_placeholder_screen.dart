import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/parent_top_bar.dart';

/// Placeholder layar portal orang tua (desktop).
class ParentPlaceholderScreen extends StatelessWidget {
  final String title;
  final String subtitle;

  const ParentPlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const ParentTopBar(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
