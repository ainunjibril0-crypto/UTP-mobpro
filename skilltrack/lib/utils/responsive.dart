import 'package:flutter/material.dart';

/// Utilitas agar konten tetap rapi di layar sempit (HP) maupun lebar (tablet).
class Responsive {
  Responsive._();

  static const double maxContentWidth = 720;

  /// Padding horizontal: minimal 20, dan melebar otomatis di layar besar
  /// sehingga isi konten tetap berada di tengah dengan lebar maksimum 720.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width > maxContentWidth + 40) {
      return (width - maxContentWidth) / 2;
    }
    return 20;
  }
}
