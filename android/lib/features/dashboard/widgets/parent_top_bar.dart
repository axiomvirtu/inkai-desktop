import 'package:flutter/material.dart';
import '../../../core/navigation/sidebar_state.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/theme/app_colors.dart';
import 'profile_header_widget.dart';
import 'notification_bell_widget.dart';
import 'parent_child_switcher.dart';
import 'parent_children_scope.dart';

class ParentTopBar extends StatelessWidget {
  const ParentTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final childrenScope = ParentChildrenScope.maybeOf(context);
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
          InkWell(onTap: () => SidebarState.instance.toggle(), child: const Icon(LucideIcons.menu, size: 20, color: AppColors.textPrimary)),
          if (childrenScope != null && childrenScope.hasMultiple) ...[
            const SizedBox(width: 12),
            const Expanded(child: ParentChildSwitcher()),
          ],
          const Spacer(),
          _NotificationBell(notifier: childrenScope),
          const SizedBox(width: 14),
          const ProfileHeaderWidget(),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  final ParentChildrenNotifier? notifier;

  const _NotificationBell({this.notifier});

  @override
  Widget build(BuildContext context) {
    if (notifier == null) {
      return _bellStack(context, 0);
    }
    return ListenableBuilder(
      listenable: notifier!,
      builder: (context, _) => _bellStack(context, notifier!.selected?.unreadNotifications ?? 0),
    );
  }

  Widget _bellStack(BuildContext context, int unread) {
    return InkWell(
      onTap: () => NotificationBellWidget.showNotificationDialog(context),
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Icon(LucideIcons.bell, size: 16, color: AppColors.textPrimary),
          ),
          if (unread > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 14,
                height: 14,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

