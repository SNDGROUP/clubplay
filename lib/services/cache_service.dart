import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

class CacheService {
  static Box<String>? _canaisBox;
  static Box<String>? _favoritosBox;
  static Box<String>? _historicoBox;

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);
    await Hive.openBox('canais');
    await Hive.openBox('favoritos');
    await Hive.openBox('historico');
  }

  static Box<String> get canais => _canaisBox!;
  static Box<String> get favoritos => _favoritosBox!;
  static Box<String> get historico => _historicoBox!;

  static Future<void> salvarCanal(String id, String json) async {
    await _canaisBox!.put(id, json);
  }

  static String? lerCanal(String id) => _canaisBox!.get(id);

  static Future<void> toggleFavorito(String id, bool favorito) async {
    if (favorito) {
      await _favoritosBox!.put(id, DateTime.now().toIso8601String());
    } else {
      await _favoritosBox!.delete(id);
    }
  }

  static bool isFavorito(String id) => _favoritosBox!.containsKey(id);

  static Future<void> adicionarHistorico(String id) async {
    await _historicoBox!.put(id, DateTime.now().toIso8601String());
    // Mantém apenas os últimos 100 itens
    if (_historicoBox!.length > 100) {
      final chaves = _historicoBox!.keys.toList()..sort();
      await _historicoBox!.delete(chaves.first);
    }
  }

  static List<String> get historicoIds => _historicoBox!.keys.toList().reversed.toList();
}
