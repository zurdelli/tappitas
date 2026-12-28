import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tappitas/screens/DBExporterImporter/backup.dart';

/// Class to export or import the Isar database
class DBImporterExporter extends StatefulWidget {
  const DBImporterExporter({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<DBImporterExporter> createState() => _DBImporterExporterState();
}

class _DBImporterExporterState extends State<DBImporterExporter> {
  String message = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title,
            style: TextStyle(fontFamily: 'Aladin'), textScaleFactor: 1.1),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              height: 50,
            ),
            CustomButton(
              color: Color.fromARGB(135, 103, 120, 128),
              title: 'Export database',
              onPressed: () async {
                backupIsarDB();
              },
            ),
            CustomButton(
                color: Color.fromARGB(255, 101, 70, 68),
                title: 'Delete database',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context2) {
                      return AlertDialog(
                        title: Text("Delete"),
                        content: Text("Delete current database?"),
                        actions: [
                          TextButton(
                              onPressed: () {
                                Navigator.pop(context2);
                              },
                              child: Text("Cancel")),
                          TextButton(
                              onPressed: () async {
                                Navigator.pop(context2);
                                await clearTapas();
                                _showMessage('Successfully deleted DB');
                              },
                              child: Text("Delete"))
                        ],
                      );
                    },
                  );
                }),
            CustomButton(
              color: const Color.fromARGB(255, 36, 82, 38),
              title: 'Import database',
              onPressed: () async {
                restoreIsarDB();
              },
            ),
            SizedBox(
              height: 100,
            ),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    setState(() {
      message = text;
    });
  }

  Future<void> restoreIsarDB() async {
    try {
      final PlatformFile? picked = await FilePicker.pickFile();
      if (picked == null) return;

      final dir = await getApplicationDocumentsDirectory();
      final tempDir = await getTemporaryDirectory();
      final candidate = File('${tempDir.path}/import_candidate.isar');
      final sink = candidate.openWrite();
      await sink.addStream(picked.readAsByteStream());
      await sink.close();

      try {
        await importDatabase(candidate, dir.path);
      } finally {
        if (await candidate.exists()) await candidate.delete();
      }
      _showMessage('Successfully imported DB');
    } catch (e) {
      debugPrint('Import failed: $e');
      _showMessage('Could not import: the file is not a valid backup');
    }
  }

  Future<void> backupIsarDB() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final backup = await exportDatabase(tempDir.path);
      final Uri? saved;
      try {
        final date = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
        saved = await FilePicker.saveFileFromStream(
          fileName: 'tappitas_$date.isar',
          data: backup.openRead().map(Uint8List.fromList),
        );
      } finally {
        await backup.delete();
      }
      if (saved != null) _showMessage('Successfully exported DB');
    } catch (e) {
      debugPrint('Export failed: $e');
      _showMessage('Could not export the database');
    }
  }
}

class CustomButton extends StatelessWidget {
  const CustomButton(
      {Key? key,
      required this.color,
      required this.title,
      required this.onPressed})
      : super(key: key);
  final Color color;
  final String title;
  final Function onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(5))),
                    //backgroundColor: color,
                    //foregroundColor: Colors.white,
                    padding: EdgeInsets.all(20),
                    textStyle: TextStyle(fontSize: 18)),
                //side: BorderSide(width: 2, color: Colors.white)),
                onPressed: () => onPressed(),
                child: Text(title)),
          )
        ],
      ),
    );
  }
}
