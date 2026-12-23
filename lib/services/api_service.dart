import 'package:club_play/models/canal.dart';
import 'package:club_play/models/conteudo.dart';
import 'package:club_play/models/epg_programa.dart';
import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  /// URL base da API que agrega listas M3U/EPG públicas.
  /// Substitua pela sua própria API quando tiver um backend.
  static const String baseUrl = 'https://api.clubplay.example.com';

  /// Busca a lista de canais ao vivo.
  Future<List<Canal>> buscarCanais() async {
    try {
      final response = await _dio.get('$baseUrl/canais');
      final List data = response.data;
      return data.map((json) => Canal.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Busca conteúdos on-demand (filmes e séries).
  Future<List<Conteudo>> buscarConteudos({TipoConteudo? tipo}) async {
    try {
      final query = tipo != null ? '?tipo=${tipo.index}' : '';
      final response = await _dio.get('$baseUrl/conteudos$query');
      final List data = response.data;
      return data.map((json) => Conteudo.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Busca dados do EPG (guia de programação).
  Future<List<EpgPrograma>> buscarEPG() async {
    try {
      final response = await _dio.get('$baseUrl/epg');
      final List data = response.data;
      return data.map((json) => EpgPrograma.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Testa se um stream está online (faz um HEAD request leve).
  Future<bool> testarStream(String url) async {
    try {
      await _dio.head(url, options: Options(
        sendTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ));
      return true;
    } catch (_) {
      return false;
    }
  }
}

// Extensão para serialização (simplificada — em produção use json_annotation)
extension CanalJson on Canal {
  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'categoria': categoria,
        'logoUrl': logoUrl,
        'fontes': fontes,
        'epgId': epgId,
        'programaAtual': programaAtual,
        'aoVivo': aoVivo,
        'funcionando': funcionando,
      };
}

extension ConteudoJson on Conteudo {
  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'tipo': tipo.index,
        'genero': genero.index,
        'ano': ano,
        'sinopse': sinopse,
        'posterUrl': posterUrl,
      };
}
