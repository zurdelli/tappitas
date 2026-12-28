import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tappitas/main.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/provider/settings_provider.dart';

/// Collection in memory, without a database.
class FakeCollection extends CollectionProvider {
  FakeCollection(super.settings, this._list);

  List<Tapa> _list;

  @override
  List<Tapa> get caps => _list;
  @override
  bool get loading => false;
  @override
  Tapa? byId(int id) => _list.where((c) => c.id == id).firstOrNull;
  @override
  Future<void> save(Tapa cap) async {
    _list = [..._list.where((c) => c.id != cap.id), cap];
    notifyListeners();
  }
}

Future<FakeCollection> pumpApp(WidgetTester tester, List<Tapa> caps,
    {String language = 'en'}) async {
  SharedPreferences.setMockInitialValues({});
  tester.platformDispatcher.localesTestValue = [Locale(language)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final settings = SettingsProvider(await SharedPreferences.getInstance());
  final collection = FakeCollection(settings, caps);
  await tester
      .pumpWidget(TappitasApp(settings: settings, collection: collection));
  await tester.pumpAndSettle();
  return collection;
}

List<Tapa> sampleCaps() => [
      Tapa(
        imagen: 'x',
        brewery: 'Ambar',
        model: 'Export',
        brewCountry: 'Spain',
        brewCountryCode: 'ES',
        type: 'Lager',
        date: '24-10-2023',
        place: 'Madrid, Spain',
        primColor: 'Red',
        secoColor: 'White',
      )..id = 1,
      Tapa(
        imagen: 'x',
        brewery: 'BRLO',
        brewCountry: 'Germany',
        brewCountryCode: 'DE',
        type: 'Ale',
        date: '2018-07-12',
        primColor: 'Black',
      )..id = 2,
    ];

void main() {
  testWidgets('an empty collection invites to start', (tester) async {
    await pumpApp(tester, []);
    expect(find.text('Your collection starts here'), findsOneWidget);
  });

  testWidgets('search filters while typing, also by translated country',
      (tester) async {
    await pumpApp(tester, sampleCaps(), language: 'es');
    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();
    expect(find.text('2 chapas'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'alemania');
    await tester.pumpAndSettle();
    expect(find.text('1 chapa'), findsOneWidget);
    expect(find.text('BRLO'), findsOneWidget);
    expect(find.text('Ambar'), findsNothing);
  });

  testWidgets('a filter can be chosen and removed', (tester) async {
    await pumpApp(tester, sampleCaps());
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2018'));
    await tester.pumpAndSettle();
    expect(find.text('1 cap'), findsOneWidget);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('2 caps'), findsOneWidget);
  });

  testWidgets('a bar of the statistics shows its caps', (tester) async {
    await pumpApp(tester, sampleCaps());
    await tester.tap(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Germany').first);
    await tester.pumpAndSettle();
    expect(find.text('1 cap'), findsOneWidget);
    expect(find.text('BRLO'), findsOneWidget);
  });

  testWidgets('editing keeps the values that are not shown', (tester) async {
    final collection = await pumpApp(tester, sampleCaps());
    await tester.tap(find.text('Ambar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Export'), 'Radler');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final cap = collection.byId(1)!;
    expect(cap.model, 'Radler');
    expect(cap.secoColor, 'White');
    expect(cap.brewCountryCode, 'ES');
    expect(cap.date, '2023-10-24');
    expect(collection.caps.length, 2);
  });

  testWidgets('the form warns about similar caps and unsaved changes',
      (tester) async {
    await pumpApp(tester, sampleCaps());
    await tester.tap(find.byTooltip('Add cap'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'ambar');
    await tester.pumpAndSettle();
    expect(find.text('You already have 1 like this'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('2 caps'), findsOneWidget);
  });

  testWidgets('a cap opens in a window that closes by tapping outside',
      (tester) async {
    await pumpApp(tester, sampleCaps());
    await tester.tap(find.text('Ambar'));
    await tester.pumpAndSettle();
    final window = tester.getSize(find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first);
    expect(window.height, lessThan(780 * .85));
    expect(find.text('2 caps'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('the bar with the number of caps stays while scrolling',
      (tester) async {
    await pumpApp(tester,
        [for (var i = 1; i <= 60; i++) Tapa(imagen: 'x', brewery: 'B$i')..id = i]);
    final before = tester.getTopLeft(find.text('60 caps'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('60 caps')), before);
  });
}
