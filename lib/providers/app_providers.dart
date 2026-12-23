import 'package:club_play/models/canal.dart';
import 'package:club_play/models/conteudo.dart';
import 'package:club_play/models/epg_programa.dart';
import 'package:club_play/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provedor da API
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// Lista de canais ao vivo
final canaisProvider = FutureProvider<List<Canal>>((ref) async {
  return await ref.watch(apiServiceProvider).buscarCanais();
});

/// Conteúdos on-demand
final conteudosProvider = FutureProvider<List<Conteudo>>((ref) async {
  return await ref.watch(apiServiceProvider).buscarConteudos();
});

/// Filmes apenas
final filmesProvider = FutureProvider<List<Conteudo>>((ref) async {
  return await ref.watch(apiServiceProvider).buscarConteudos(tipo: TipoConteudo.filme);
});

/// Séries apenas
final seriesProvider = FutureProvider<List<Conteudo>>((ref) async {
  return await ref.watch(apiServiceProvider).buscarConteudos(tipo: TipoConteudo.serie);
});

/// EPG (guia de programação)
final epgProvider = FutureProvider<List<EpgPrograma>>((ref) async {
  return await ref.watch(apiServiceProvider).buscarEPG();
});

/// Tema do app
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

/// Índice da aba selecionada na navegação inferior
final navIndexProvider = StateProvider<int>((ref) => 0);

/// Canal selecionado para o player
final canalSelecionadoProvider = StateProvider<Canal?>((ref) => null);
