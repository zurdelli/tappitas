import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:isar_community/isar.dart';
import 'package:tappitas/data/cap_query.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/data/photos.dart';
import 'package:tappitas/models/tapa.dart';

import 'isar_setup.dart';

String photo(int width, int height) {
  final image = img.Image(width: width, height: height);
  for (final p in image) {
    p.setRgb(p.x % 256, p.y % 256, (p.x * p.y) % 256);
  }
  return base64Encode(img.encodeJpg(image));
}

Tapa cap(int id, {String? brewery, String? date, String? country}) =>
    Tapa(brewery: brewery, date: date, brewCountry: country)..id = id;

void main() {
  test('reads both date formats', () {
    expect(parseCapDate('2026-12-28'), DateTime(2026, 12, 28));
    expect(parseCapDate('24-10-2023'), DateTime(2023, 10, 24));
    expect(parseCapDate(''), isNull);
    expect(parseCapDate('nonsense'), isNull);
  });

  test('filters combine, and ignore case and accents', () {
    final caps = [
      cap(1, brewery: 'Ámbar', date: '2023-10-24', country: 'Spain'),
      cap(2, brewery: 'BRLO', date: '12-07-2018', country: 'Germany'),
      cap(3),
    ];
    List<int> find(CapFilter f) =>
        caps.where((c) => f.matches(c)).map((c) => c.id).toList();

    expect(find(const CapFilter()), [1, 2, 3]);
    expect(find(const CapFilter(text: 'ambar spa')), [1]);
    expect(find(const CapFilter(year: 2018)), [2]);
    expect(find(const CapFilter(country: 'Spain', year: 2018)), isEmpty);
    expect(find(const CapFilter(brewery: 'ambar')), [1]);
  });

  test('sorting leaves the caps without a value last', () {
    final caps = [
      cap(1),
      cap(2, brewery: 'b', date: '01-01-2020'),
      cap(3, brewery: 'A', date: '2024-01-01'),
    ];
    List<int> ids(SortOrder o) => sortCaps(caps, o).map((c) => c.id).toList();
    expect(ids(SortOrder.brewery), [3, 2, 1]);
    expect(ids(SortOrder.date), [3, 2, 1]);
    expect(ids(SortOrder.added), [3, 2, 1]);
  });

  test('finds similar caps, but not the one being edited', () {
    final caps = [cap(1, brewery: 'Ambar'), cap(2, brewery: 'ámbar 1900')];
    expect(capsOfBrewery(caps, 'Amb').length, 2);
    expect(capsOfBrewery(caps, 'Am'), isEmpty);
    expect(capsOfBrewery(caps, 'ambar', exceptId: 1).single.id, 2);
  });

  test('reduces only the photos that are too big', () {
    final small = reducePhoto(photo(1600, 1200))!;
    final result = img.decodeImage(base64Decode(small))!;
    expect((result.width, result.height), (800, 600));
    expect(reducePhoto(small), isNull);
    expect(reducePhoto(photo(300, 300)), isNull);
    expect(reducePhoto('not a photo'), isNull);
    expect(reducePhoto(''), isNull);
  });

  test('reducing the stored photos keeps everything else', () async {
    await initIsarForTests();
    final dir = await Directory.systemTemp.createTemp('tappitas_photos');
    final isar = await Isar.open([TapaSchema], directory: dir.path);
    addTearDown(() async {
      await isar.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    });
    await isar.writeTxn(() => isar.tapas.putAll([
          Tapa(imagen: photo(1000, 1000), brewery: 'Big', secoColor: 'Red'),
          Tapa(imagen: photo(200, 200), brewery: 'Small'),
          Tapa(brewery: 'Empty'),
        ]));

    expect(await reduceStoredPhotos(isar), 1);
    final caps = await isar.tapas.where().findAll();
    expect(caps.map((c) => c.brewery), ['Big', 'Small', 'Empty']);
    expect(caps.first.secoColor, 'Red');
    expect(img.decodeImage(base64Decode(caps.first.imagen!))!.width, 800);
    expect(await reduceStoredPhotos(isar), 0);
  });
}
