import 'package:freezed_annotation/freezed_annotation.dart';

part 'localized_text.freezed.dart';

/// A piece of content that the school publishes in both English and Bangla.
///
/// Value object: two texts with the same copy are the same text.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  /// Picks the copy for [languageCode]. Falls back to English when the Bangla
  /// copy is missing, so the user never sees an empty card.
  String resolve(String languageCode) =>
      languageCode == 'bn' && bn.trim().isNotEmpty ? bn : en;
}
