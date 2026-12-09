import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/services/storage_service.dart';

Future<void> main() async {
  // Obligatoire avant tout appel asynchrone natif dans main().
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(
    fileName: '.env.example',
  ); // Configuration publique Open-Meteo
  await initializeDateFormatting('fr_FR'); // 2. dates en français
  final prefs = await SharedPreferences.getInstance(); // 3. stockage local
  runApp(MeteoApp(storage: StorageService(prefs)));
}
