import 'package:club_play/providers/app_providers.dart';
import 'package:club_play/widgets/poster_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CatalogoScreen extends ConsumerWidget {
  const CatalogoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catálogo'),
          backgroundColor: const Color(0xFF020617),
          elevation: 0,
          bottom: const TabBar(
            labelColor: Color(0xFF0EA5E9),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF0EA5E9),
            tabs: [
              Tab(text: 'Filmes', icon: Icon(Icons.movie)),
              Tab(text: 'Séries', icon: Icon(Icons.tv)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _listaConteudo(ref, TipoConteudo.filme),
            _listaConteudo(ref, TipoConteudo.serie),
          ],
        ),
        bottomNavigationBar: _navBar(ref, 2),
      ),
    );
  }

  Widget _listaConteudo(WidgetRef ref, TipoConteudo tipo) {
    final asyncConteudos = tipo == TipoConteudo.filme
        ? ref.watch(filmesProvider)
        : ref.watch(seriesProvider);

    return asyncConteudos.when(
      data: (conteudos) {
        if (conteudos.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.movie_creation, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Nenhum conteúdo disponível', style: TextStyle(color: Colors.white70)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.refresh(tipo == TipoConteudo.filme ? filmesProvider : seriesProvider);
          },
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.66,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
            ),
            itemCount: conteudos.length,
            itemBuilder: (context, index) {
              final c = conteudos[index];
              return PosterCard(
                imagem: c.posterUrl,
                titulo: c.titulo,
                subtitle: '${c.ano}',
                onTap: () {},
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(
        child: Text('Erro ao carregar catálogo', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _navBar(WidgetRef ref, int index) {
    return BottomNavigationBar(
      currentIndex: index,
      onTap: (i) => ref.read(navIndexProvider.notifier).state = i,
      backgroundColor: const Color(0xFF0F172A),
      selectedItemColor: const Color(0xFF0EA5E9),
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
        BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'TV ao vivo'),
        BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Catálogo'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favoritos'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Ajustes'),
      ],
    );
  }
}
