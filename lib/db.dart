import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tappitas/models/tapa.dart';

/// Opens the collection, or returns it if it is already open.
Future<Isar> openDatabase() async {
  final open = Isar.getInstance();
  if (open != null) return open;

  final dir = await getApplicationDocumentsDirectory();
  return Isar.open(
    [TapaSchema],
    directory: dir.path,
    // Gives the space back to the phone after the photos are reduced.
    compactOnLaunch: const CompactCondition(
      minFileSize: 20 * 1024 * 1024,
      minBytes: 10 * 1024 * 1024,
      minRatio: 1.2,
    ),
  );
}
