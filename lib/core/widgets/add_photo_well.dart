import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'accessible_tap_target.dart';

/// Empty photo area used when a form asks for pictures.
class AddPhotoWell extends StatelessWidget {
  const AddPhotoWell({
    super.key,
    required this.label,
    this.onTap,
    this.background = AppColors.greenBackground,
    this.image,
    this.onClear,
    this.clearLabel,
  });

  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Uint8List? image;
  final VoidCallback? onClear;
  final String? clearLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 120,
            child: image == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.photo_camera_outlined,
                        color: AppColors.body,
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(label, style: AppText.listSubtitle),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                        child: Image.memory(image!, fit: BoxFit.cover),
                      ),
                      if (onClear != null && clearLabel != null)
                        Align(
                          alignment: Alignment.topRight,
                          child: AccessibleTapTarget(
                            onTap: onClear,
                            semanticLabel: clearLabel!,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
