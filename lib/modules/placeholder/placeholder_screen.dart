import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/widgets/app_bottom_nav.dart';
import 'package:flutter/material.dart';

/// Stand-in for a screen that is not built yet. Removed per screen as the
/// Stitch designs are implemented.
class PlaceholderScreen extends StatelessWidget {
  final String title;

  /// When set, the screen shows the bottom navigation with this tab selected.
  final AppTab? tab;
  const PlaceholderScreen({super.key, required this.title, this.tab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: Text(title)),
      bottomNavigationBar: tab == null ? null : AppBottomNav(current: tab!),
      body: Center(
        child: Text(
          '$title\n(design pending)',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd,
        ),
      ),
    );
  }
}
