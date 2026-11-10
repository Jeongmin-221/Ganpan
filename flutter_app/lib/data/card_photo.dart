import 'package:flutter/foundation.dart';

import 'card_photos.dart';
import 'sign_curriculum.dart';

/// A card photograph or AI learning image, with explicit provenance.
/// Photos are resized (and sometimes cropped) copies of the original file.
class CardPhoto {
  final String asset, title, author, license, licenseUrl, source;
  final bool cropped;
  final bool aiGenerated;
  const CardPhoto({
    required this.asset,
    required this.title,
    required this.author,
    required this.license,
    required this.licenseUrl,
    required this.source,
    this.cropped = false,
    this.aiGenerated = false,
  });

  /// Short credit for captions, e.g. "Photo: Jane Doe · CC BY 2.0".
  String get credit => aiGenerated ? 'AI 생성 학습 이미지' : '$author · $license';

  String get changes => cropped ? 'Cropped and resized.' : 'Resized.';
}

/// The photograph or generated image registered for a sign or card id.
CardPhoto? cardPhotoFor(Iterable<String> ids) {
  for (final id in ids) {
    final photo = cardPhotos[id];
    if (photo != null) return photo;
  }
  return null;
}

/// Lists every card photo on the system licence page (Settings → About).
void registerCardPhotoLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final photo in {
      for (final p in [
        ...cardPhotos.values,
        ...signLessonPhotoOverrides.values,
      ])
        p.asset: p,
    }.values) {
      yield LicenseEntryWithLineBreaks(
        ['Card photos'],
        '${photo.title}\n'
        '${photo.aiGenerated ? 'Generation tool' : 'Author'}: ${photo.author}\n'
        'Licence: ${photo.license} (${photo.licenseUrl})\n'
        'Source: ${photo.source}\n'
        'Changes: ${photo.changes}'
        '${photo.license.contains('SA') ? ' The changed image is shared under the same licence.' : ''}',
      );
    }
  });
}
