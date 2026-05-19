import 'package:flutter/material.dart';
import '../../../core/navigation/sidebar_state.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/theme/app_colors.dart';
import 'profile_header_widget.dart';
import 'notification_bell_widget.dart';

class PaymentTopBar extends StatelessWidget {
  const PaymentTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;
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
              if (!isMobile) ...[
                const SizedBox(width: 14),
                const ProfileHeaderWidget(),
              ],
            ],
          ),
        );
      },
    );
  }

}

