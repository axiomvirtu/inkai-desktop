import 'package:flutter/material.dart';
import '../data/parent_children_mock.dart';
import '../models/parent_child_model.dart';

class ParentChildrenNotifier extends ChangeNotifier {
  ParentChildrenNotifier(List<ParentChildModel> children)
      : _children = List.unmodifiable(children),
        _selected = children.isEmpty ? null : children.first;

  final List<ParentChildModel> _children;
  ParentChildModel? _selected;

  List<ParentChildModel> get children => _children;
  bool get hasChildren => _children.isNotEmpty;
  ParentChildModel? get selected => _selected;
  bool get hasMultiple => _children.length > 1;

  void select(ParentChildModel child) {
    if (_selected?.id == child.id) return;
    _selected = child;
    notifyListeners();
  }

  void selectById(String id) {
    final match = _children.where((c) => c.id == id);
    if (match.isEmpty) return;
    select(match.first);
  }
}

/// Menyediakan daftar anak & anak yang sedang dipilih ke seluruh portal orang tua.
class ParentChildrenScope extends StatefulWidget {
  final Widget child;

  const ParentChildrenScope({super.key, required this.child});

  static ParentChildrenNotifier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_InheritedParentChildren>();
    assert(scope != null, 'ParentChildrenScope tidak ditemukan di widget tree');
    return scope!.notifier;
  }

  static ParentChildrenNotifier? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_InheritedParentChildren>()?.notifier;
  }

  @override
  State<ParentChildrenScope> createState() => _ParentChildrenScopeState();
}

class _ParentChildrenScopeState extends State<ParentChildrenScope> {
  late final ParentChildrenNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ParentChildrenNotifier(ParentChildrenMock.children);
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedParentChildren(
      notifier: _notifier,
      child: widget.child,
    );
  }
}

class _InheritedParentChildren extends InheritedWidget {
  final ParentChildrenNotifier notifier;

  const _InheritedParentChildren({
    required this.notifier,
    required super.child,
  });

  @override
  bool updateShouldNotify(_InheritedParentChildren oldWidget) =>
      oldWidget.notifier.selected?.id != notifier.selected?.id;
}

/// Tampilan kosong saat belum ada anak terdaftar di portal orang tua.
class ParentNoChildrenPlaceholder extends StatelessWidget {
  final String title;
  final String? subtitle;

  const ParentNoChildrenPlaceholder({
    super.key,
    this.title = 'Belum ada anak terdaftar',
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.family_restroom_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
