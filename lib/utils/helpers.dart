import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';

/// Shows a floating snackbar with the given message and color.
void showSnack(BuildContext ctx, String msg, Color color) {
  if (!ctx.mounted) return;
  ScaffoldMessenger.of(ctx).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

/// Picks an image from camera or gallery.
Future<File?> pickImage(ImageSource source) async {
  try {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 600,
    );
    return picked != null ? File(picked.path) : null;
  } catch (e) {
    debugPrint('pickImage: $e');
    return null;
  }
}

/// Shows a bottom sheet with camera/gallery options.
void showImagePicker(BuildContext ctx, Future<void> Function(File) onPicked) {
  showModalBottomSheet(
    context: ctx,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading:
                const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
            title: const Text('Take a Photo',
                style: TextStyle(fontWeight: FontWeight.w600)),
            onTap: () async {
              Navigator.pop(ctx);
              final f = await pickImage(ImageSource.camera);
              if (f != null) await onPicked(f);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded,
                color: AppColors.secondary),
            title: const Text('Choose from Gallery',
                style: TextStyle(fontWeight: FontWeight.w600)),
            onTap: () async {
              Navigator.pop(ctx);
              final f = await pickImage(ImageSource.gallery);
              if (f != null) await onPicked(f);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
