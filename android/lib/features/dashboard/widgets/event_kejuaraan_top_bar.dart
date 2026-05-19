import 'package:flutter/material.dart';
import '../../../core/navigation/sidebar_state.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import 'profile_header_widget.dart';
import 'notification_bell_widget.dart';

class EventKejuaraanTopBar extends StatelessWidget {
  const EventKejuaraanTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (!isMobile) ...[
            InkWell(
              onTap: () => SidebarState.instance.toggle(),
              child: const Icon(LucideIcons.menu, size: 20, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 12),
          ],
          const Spacer(),
          const NotificationBellWidget(),
          const SizedBox(width: 14),
          const ProfileHeaderWidget(),
        ],
      ),
    );
  }
}

