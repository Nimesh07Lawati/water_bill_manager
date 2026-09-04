// lib/app/app_core/features/profile_photo/profile_avatar.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_photo_provider.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_photo_sheet.dart';

/// The signed-in user's photo in a circle, with a person glyph while there
/// isn't one.
///
/// Lives here rather than inside the dashboard so every screen showing "the
/// user" shows the same face from the same provider — the home card and the
/// profile page previously drew their own avatars, and the profile page's
/// was a static role icon that never picked up the photo at all.
///
/// The colours are parameters because the two hosts sit on opposite
/// backgrounds: the dashboard card is a dark gradient wanting a white ring,
/// the profile page is a light surface wanting the primary tint. Defaults
/// are the light-surface version.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({
    super.key,
    this.size = 64,
    this.ringColor,
    this.ringWidth = 2.5,
    this.backgroundColor,
    this.placeholderColor,
    this.editable = true,
  });

  /// Diameter of the circle, ring included.
  final double size;

  final Color? ringColor;
  final double ringWidth;

  /// Fill behind the photo — also what shows through a transparent PNG.
  final Color? backgroundColor;

  /// Tint of the person glyph used when no photo is set.
  final Color? placeholderColor;

  /// When true, tapping opens the add/change/remove photo sheet.
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final photo = ref.watch(profilePhotoProvider).value;

    final placeholder = Center(
      child: Icon(
        Icons.person_rounded,
        size: size * 0.56,
        color: placeholderColor ?? scheme.primary,
      ),
    );

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: ringColor ?? scheme.primary.withValues(alpha: 0.35),
          width: ringWidth,
        ),
      ),
      child: ClipOval(
        child: ColoredBox(
          color: backgroundColor ?? scheme.primary.withValues(alpha: 0.1),
          child: photo == null
              ? placeholder
              : Image.file(
                  photo,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  // The stored file can go missing (app data cleared, backup
                  // restored); fall back to the placeholder rather than a
                  // broken-image box.
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );

    if (!editable) return avatar;

    return Tooltip(
      message: photo == null ? 'Add photo' : 'Change photo',
      child: GestureDetector(
        onTap: () => showProfilePhotoSheet(context, ref),
        child: avatar,
      ),
    );
  }
}
