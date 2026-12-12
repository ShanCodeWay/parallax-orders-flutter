import 'package:flutter/material.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_asset_icon.dart';

/// Avatar with the user's name and role stacked beside it.
/// [ringed] draws the blue circle border used for photo avatars.
class UserAvatarRow extends StatelessWidget {
  const UserAvatarRow({
    super.key,
    required this.name,
    required this.role,
    this.avatarPath = AssetPaths.adminAvatar,
    this.ringed = false,
  });

  final String name;
  final String role;
  final String avatarPath;
  final bool ringed;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          if (ringed)
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: ClipOval(child: AppAssetIcon(path: avatarPath, size: 30)),
            )
          else
            AppAssetIcon(path: avatarPath, size: 36),
          AppSpacing.gapMd,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.detail),
              AppSpacing.gapXs,
              Text(role, style: AppTextStyles.detail),
            ],
          ),
        ],
      );
}