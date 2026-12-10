import 'package:atidi_patient/models/userData_model/userData_reponse.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:path_provider/path_provider.dart';

class HiveService {
  static bool hiveInitialized = false;

  static Future<void> initHive() async {
    try {
      if (!hiveInitialized) {
        await Hive.initFlutter();
        final appDocumentDir = await getApplicationDocumentsDirectory();
        Hive.init(appDocumentDir.path);

        Hive.registerAdapter(UserDataAdapter());
        hiveInitialized = true;
        await Hive.openBox('apicacheBox');
      }
    } catch (e) {
      print(e);
    }
  }

  static Future<void> initializeHive() async {
    await initHive();
  }

  static Future<void> closeAllBoxes() async {
    await Hive.close();
  }
}
