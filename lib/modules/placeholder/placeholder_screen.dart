import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Stand-in for a screen that is not built yet. Removed per screen as the
/// Stitch designs are implemented.
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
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
