import 'package:flutter/material.dart';

class OAuthProviderConfig {
  final String id;
  final String displayName;
  final String iconAsset;
  final Color brandColor;

  const OAuthProviderConfig({
    required this.id,
    required this.displayName,
    required this.iconAsset,
    required this.brandColor,
  });

  factory OAuthProviderConfig.fromJson(Map<String, dynamic> json) {
    return OAuthProviderConfig(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      iconAsset: json['icon_asset'] as String,
      brandColor: _parseColor(json['brand_color'] as String),
    );
  }

  static Color _parseColor(String hex) {
    String cleanHex = hex.replaceAll('#', '');
    if (cleanHex.length == 6) {
      cleanHex = 'FF$cleanHex';
    }
    return Color(int.parse(cleanHex, radix: 16));
  }
}
