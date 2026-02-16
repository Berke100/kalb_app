import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class AppBarPrimary extends StatelessWidget
    implements PreferredSizeWidget {
  final String titleText;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom; // 🔥 EKLENDİ

  const AppBarPrimary({
    super.key,
    required this.titleText,
    this.actions,
    this.bottom, // 🔥 EKLENDİ
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Text(
        titleText,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      actions: actions,
      bottom: bottom, // 🔥 BURASI
    );
  }

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }
}
