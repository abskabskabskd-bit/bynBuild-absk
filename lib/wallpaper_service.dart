// © عبود - جميع الحقوق محفوظة
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

class WallpaperService {
  static const _channel = MethodChannel('realme_themes/wallpaper');

  /// target: 1 = الشاشة الرئيسية، 2 = شاشة القفل، 3 = الشاشتان معًا
  static Future<void> setWallpaper(String path, int target) async {
    await _channel.invokeMethod<bool>(
      'setWallpaper',
      {'path': path, 'target': target},
    );
  }

  static Future<void> saveToGallery(String path) async {
    if (!await Gal.hasAccess()) {
      final granted = await Gal.requestAccess();
      if (!granted) {
        throw Exception('لم يتم منح إذن الوصول إلى معرض الصور.');
      }
    }
    await Gal.putImage(path, album: 'Realme Themes');
  }
}
