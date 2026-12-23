import 'package:club_play/providers/app_providers.dart';
import 'package:club_play/widgets/canal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TvAoVivoScreen extends ConsumerWidget {
  const TvAoVivoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCanais = ref.watch(canaisProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TV ao vivo'),
        backgroundColor: const Color(0xFF020617),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: asyncCanais.when(
        data: (canais) {
          if (canais.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.tv_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Nenhum canal encontrado', style: TextStyle(color: Colors.white70)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.refresh(canaisProvider);
            },
            child: ListView.builder(
              itemCount: canais.length,
              itemBuilder: (context, index) {
                final canal = canais[index];
                return CanalCard(
                  nome: canal.nome,
                  logo: canal.logoUrl,
                  aoVivo: canal.aoVivo,
                  programa: canal.programaAtual ?? '',
                  funcionando: canal.funcionando,
                  onTap: () {},
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(
          child: Text('Erro ao carregar canais', style: TextStyle(color: Colors.white)),
        ),
      ),
      bottomNavigationBar: _navBar(ref, 1),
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
