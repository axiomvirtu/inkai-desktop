import 'package:flutter/foundation.dart';

class SidebarState extends ChangeNotifier {
  static final SidebarState instance = SidebarState._();
  SidebarState._();

  bool _isCollapsed = false;
  bool get isCollapsed => _isCollapsed;

  void toggle() {
    _isCollapsed = !_isCollapsed;
    notifyListeners();
  }
}
