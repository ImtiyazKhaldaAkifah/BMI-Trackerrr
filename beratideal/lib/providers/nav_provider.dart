import 'package:flutter/foundation.dart';

/// Menyimpan tab aktif di bottom navigation (0 Beranda, 1 Tren, 2 Saran, 3 Pengaturan).
class NavProvider extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void setIndex(int i) {
    if (i == _index) return;
    _index = i;
    notifyListeners();
  }
}
