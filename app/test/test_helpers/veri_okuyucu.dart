import 'dart:convert';
import 'dart:io';

import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';

/// `flutter test` app/ içinden çalışır; ortak dosyalar bir üst klasördedir.
Map<String, dynamic> jsonOku(String goreliYol) =>
    jsonDecode(File(goreliYol).readAsStringSync()) as Map<String, dynamic>;

KelimeVerisi kelimeVerisiCoz(Map<String, dynamic> json) => KelimeVerisi(
  List<String>.from(json['roots'] as List),
  List<String>.from(json['cards'] as List),
  [
    for (final kayit in (json['words'] as List).cast<Map<String, dynamic>>())
      KelimeKaydi(
        kayit['word'] as String,
        kayit['root'] as String,
        List<String>.from(kayit['affixes'] as List),
      ),
  ],
);

KelimeVerisi gercekVeri() =>
    kelimeVerisiCoz(jsonOku('../shared/kelimeler.json'));

Map<String, dynamic> ortakVakalar() => jsonOku('../shared/test-vakalari.json');

List<Map<String, dynamic>> vakaListesi(String kategori) =>
    (ortakVakalar()[kategori] as List).cast<Map<String, dynamic>>();
