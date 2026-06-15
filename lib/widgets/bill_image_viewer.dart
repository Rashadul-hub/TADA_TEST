import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tada_tracking_system/config/theme.dart';

/// Full-screen image viewer with pinch zoom.
void showBillImageViewer(
  BuildContext context, {
  required String title,
  required String imagePath,
}) {
  final isNetwork = imagePath.startsWith('http://') || imagePath.startsWith('https://');

  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          centerTitle: true,
          title: Text(title,style: TextStyle(color: AppTheme.blueBg),),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4,
            child: isNetwork
                ? Image.network(imagePath, fit: BoxFit.contain)
                : Image.file(File(imagePath), fit: BoxFit.contain),
          ),
        ),
      ),
    ),
  );
}

/// Button that opens [showBillImageViewer] when a path is available.
class BillDocumentButton extends StatelessWidget {
  final String label;
  final String? imagePath;
  final IconData icon;

  const BillDocumentButton({
    super.key,
    required this.label,
    required this.imagePath,
    this.icon = Icons.photo_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = imagePath != null && imagePath!.isNotEmpty;

    return OutlinedButton.icon(
      onPressed: enabled
          ? () => showBillImageViewer(
                context,
                title: label,
                imagePath: imagePath!,
              )
          : null,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        backgroundColor: AppTheme.success,
        foregroundColor: AppTheme.cardBg,
        side: const BorderSide(color: AppTheme.border),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
