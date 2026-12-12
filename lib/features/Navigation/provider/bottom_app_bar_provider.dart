import 'package:flutter/material.dart';

class BottomAppBarProvider with ChangeNotifier {
  bool _showFab = true;
  bool _showNotch = true;
  FloatingActionButtonLocation _fabLocation = FloatingActionButtonLocation.endDocked;
  int _currentIndex = 0; // Added for screen navigation
  bool _isGridView = false; // Layout view toggle (single list vs grid)
  bool _isDisposed = false;

  bool get showFab => _showFab;
  bool get showNotch => _showNotch;
  FloatingActionButtonLocation get fabLocation => _fabLocation;
  int get currentIndex => _currentIndex;
  bool get isGridView => _isGridView;

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void setShowFab(bool value) {
    _showFab = value;
    _notify();
  }

  void setShowNotch(bool value) {
    _showNotch = value;
    _notify();
  }

  void setFabLocation(FloatingActionButtonLocation value) {
    _fabLocation = value;
    _notify();
  }

  void setIndex(int index) {
    _currentIndex = index;
    _notify();
  }

  void toggleGridView() {
    _isGridView = !_isGridView;
    _notify();
  }
}