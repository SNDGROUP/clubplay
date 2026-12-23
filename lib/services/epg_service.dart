import 'package:club_play/models/epg_programa.dart';

class EpgService {
  final List<EpgPrograma> _programas = [];

  List<EpgPrograma> get programas => List.unmodifiable(_programas);

  /// Busca os próximos programas de um canal em um intervalo.
  List<EpgPrograma> proximosProgramas(String epgId, {DateTime? aPartirDe}) {
    final inicio = aPartirDe ?? DateTime.now();
    return _programas
        .where((p) => p.epgId == epgId && p.inicio.isAfter(inicio))
        .toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
  }

  /// Retorna o programa em exibição em um canal no momento atual.
  EpgPrograma? programaAtual(String epgId, {DateTime? agora}) {
    final momento = agora ?? DateTime.now();
    final encontrados = _programas.where((p) =>
        p.epgId == epgId && p.inicio.isBefore(momento) && p.fim.isAfter(momento));
    return encontrados.isEmpty ? null : encontrados.first;
  }

  /// Proxima programação para lista de canais (para a página EPG).
  Map<String, EpgPrograma?> proximos(String epgId, {DateTime? agora}) {
    return {epgId: programaAtual(epgId, agora: agora)};
  }
}
