// .NET davranışıyla eşitlik: beklenen değerler C# TurkceMetin.Normalize çıktısıdır.
import 'package:ek_avi/domain/services/turkce_metin.dart';
import 'package:flutter_test/flutter_test.dart';

String _n(String metin) => TurkceMetin.normalize(metin);

void main() {
  test('.NET boşluk karakterlerinin tümü baştan ve sondan kırpılır', () {
    const bosluklar = [
      0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x20, 0x85, 0xA0, 0x1680, //
      0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007,
      0x2008, 0x2009, 0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000,
    ];
    for (final kod in bosluklar) {
      final bosluk = String.fromCharCode(kod);
      final ad = 'U+${kod.toRadixString(16)}';
      expect(_n('${bosluk}göz$bosluk'), 'göz', reason: ad);
      expect(_n(bosluk), '', reason: ad);
      expect(TurkceMetin.bosMu(bosluk), isTrue, reason: ad);
    }
  });

  test('U+FEFF, U+200B, U+180E .NET için boşluk değildir', () {
    for (final kod in [0xFEFF, 0x200B, 0x180E]) {
      final karakter = String.fromCharCode(kod);
      expect(_n('${karakter}a'), '${karakter}a');
      expect(TurkceMetin.bosMu(karakter), isFalse);
    }
  });

  test('aradaki boşluk korunur', () {
    expect(_n(' a b '), 'a b');
  });

  test('bosMu null ve boş dize için true', () {
    expect(TurkceMetin.bosMu(null), isTrue);
    expect(TurkceMetin.bosMu(''), isTrue);
    expect(TurkceMetin.bosMu(' a '), isFalse);
  });

  test('birleştirici nokta birleştirilmez; kod noktaları ayrı çevrilir', () {
    expect(_n('İ'), 'ı̇');
    expect(_n('i̇'), 'i̇');
    expect(_n('İ̇'), 'i̇');
  });

  test('tam Türkçe alfabe', () {
    expect(
      _n('ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ'),
      'abcçdefgğhıijklmnoöprsştuüvyz',
    );
  });

  test('önce büyük sonra küçük harf: ς, ſ ve µ birleşir', () {
    expect(_n('ς'), 'σ');
    expect(_n('ſ'), 's');
    expect(_n('µ'), 'μ');
  });

  test('tek karakter eşlemesi: ß genişlemez', () {
    expect(_n('ß'), 'ß');
  });
}
