import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/profile_photo.dart';
import '../../da/data/da_services.dart';
import '../../da/data/farmer_photo_cache.dart';

/// Round farmer avatar: the photo when there is one, otherwise white
/// initials on green.
///
/// Without a [photoUrl], the photo is looked up by [farmerIds] among the
/// farmer lists loaded in this session.
class FarmerProfileAvatar extends StatelessWidget {
  const FarmerProfileAvatar({
    super.key,
    required this.initials,
    this.photoUrl = '',
    this.farmerIds = const <String>[],
    this.size = 40,
    this.imageKey,
  });

  FarmerProfileAvatar.of(
    RegistryFarmer farmer, {
    Key? key,
    double size = 40,
    Key? imageKey,
  }) : this(
         key: key,
         initials: farmer.initials,
         photoUrl: farmer.photoUrl,
         farmerIds: <String>[farmer.regId, farmer.farmerId],
         size: size,
         imageKey: imageKey,
       );

  final String initials;
  final String photoUrl;
  final List<String> farmerIds;
  final double size;
  final Key? imageKey;

  /// First letters of the first two words, as in [RegistryFarmer.initials].
  static String initialsOf(String name) {
    return name
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .map((String part) => part[0].toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    if (photoUrl.trim().isNotEmpty || farmerIds.isEmpty) {
      return _avatar(photoUrl);
    }
    final FarmerPhotoCache cache = FarmerPhotoCache.instance;
    return ListenableBuilder(
      listenable: cache,
      builder: (BuildContext context, Widget? _) =>
          _avatar(cache.of(farmerIds)),
    );
  }

  Widget _avatar(String url) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: ProfilePhoto(
        url: url,
        size: size,
        imageKey: imageKey,
        fallback: Text(
          initials,
          maxLines: 1,
          style: AppText.listTitle.copyWith(
            color: AppColors.onFilled,
            fontSize: size == 40
                ? 13
                : size < 36
                ? 11
                : 16,
          ),
        ),
      ),
    );
  }
}
