import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/parent_child_model.dart';
import 'parent_children_scope.dart';

/// Pemilih anak — tampil di top bar (horizontal) atau sidebar (vertikal).
class ParentChildSwitcher extends StatelessWidget {
  final bool vertical;

  const ParentChildSwitcher({super.key, this.vertical = false});

  @override
  Widget build(BuildContext context) {
    final notifier = ParentChildrenScope.of(context);
    if (!notifier.hasMultiple) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        if (vertical) {
          return _VerticalList(children: notifier.children, selected: notifier.selected!, onSelect: notifier.select);
        }
        return _HorizontalChips(children: notifier.children, selected: notifier.selected!, onSelect: notifier.select);
      },
    );
  }
}

class _HorizontalChips extends StatelessWidget {
  final List<ParentChildModel> children;
  final ParentChildModel selected;
  final ValueChanged<ParentChildModel> onSelect;

  const _HorizontalChips({
    required this.children,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _ChildChip(child: children[i], selected: children[i].id == selected.id, onTap: () => onSelect(children[i])),
          ],
        ],
      ),
    );
  }
}

class _VerticalList extends StatelessWidget {
  final List<ParentChildModel> children;
  final ParentChildModel selected;
  final ValueChanged<ParentChildModel> onSelect;

  const _VerticalList({
    required this.children,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Text(
              'PILIH ANAK',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          for (final child in children)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _ChildTile(
                child: child,
                selected: child.id == selected.id,
                onTap: () => onSelect(child),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChildChip extends StatelessWidget {
  final ParentChildModel child;
  final bool selected;
  final VoidCallback onTap;

  const _ChildChip({required this.child, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFF9FAFB),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.primary : const Color(0xFFE5E7EB)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 12,
                backgroundImage: NetworkImage(child.avatarUrl),
              ),
              const SizedBox(width: 6),
              Text(
                child.name.split(' ').first,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildTile extends StatelessWidget {
  final ParentChildModel child;
  final bool selected;
  final VoidCallback onTap;

  const _ChildTile({required this.child, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.08) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppColors.primary : const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 14, backgroundImage: NetworkImage(child.avatarUrl)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    child.dojo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_circle, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

/// Judul halaman portal dengan nama anak terpilih.
class ParentPageHeader extends StatelessWidget {
  final String title;
  final String subtitlePrefix;

  const ParentPageHeader({
    super.key,
    required this.title,
    required this.subtitlePrefix,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = ParentChildrenScope.of(context);
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final child = notifier.selected;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              child == null ? subtitlePrefix : '$subtitlePrefix ${child.name}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        );
      },
    );
  }
}
