// © عبود - جميع الحقوق محفوظة
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

const int pageSize = 24;

class Wallpaper {
  final String id;
  final String author;

  const Wallpaper({required this.id, required this.author});

  factory Wallpaper.fromJson(Map<String, dynamic> json) => Wallpaper(
        id: json['id'].toString(),
        author: (json['author'] ?? 'مجهول').toString(),
      );

  String get thumbUrl => 'https://picsum.photos/id/$id/400/700';
  String get fullUrl => 'https://picsum.photos/id/$id/1080/1920';
}

class WallpaperApi {
  static Future<List<Wallpaper>> fetchPage(int page) async {
    final uri = Uri.parse(
      'https://picsum.photos/v2/list?page=$page&limit=$pageSize',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('تعذّر تحميل القائمة (رمز ${res.statusCode})');
    }
    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => Wallpaper.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<File> downloadFull(Wallpaper w) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/wallpaper_${w.id}.jpg');
    if (await file.exists() && await file.length() > 0) return file;

    final res = await http
        .get(Uri.parse(w.fullUrl))
        .timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) {
      throw Exception('تعذّر تنزيل الصورة (رمز ${res.statusCode})');
    }
    await file.writeAsBytes(res.bodyBytes, flush: true);
    return file;
  }
}

String errorMessage(Object e) {
  if (e is SocketException ||
      e is TimeoutException ||
      e is http.ClientException) {
    return 'لا يوجد اتصال بالإنترنت أو الاتصال ضعيف. حاول مرة أخرى.';
  }
  if (e is PlatformException) {
    return e.message ?? 'حدث خطأ في النظام.';
  }
  return e.toString().replaceFirst('Exception: ', '');
}
