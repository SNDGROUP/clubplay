import 'package:flutter/material.dart';

class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
        backgroundColor: const Color(0xFF020617),
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Playlist',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
          ),
          _tile(
            context,
            icon: Icons.add,
            title: 'Adicionar lista M3U',
            subtitle: 'Insira a URL de sua lista de canais',
          ),
          _tile(
            context,
            icon: Icons.sync,
            title: 'Atualizar listas',
            subtitle: 'Baixar a versão mais recente dos canais',
          ),
          const Divider(color: Color(0xFF1E293B)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Vídeo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
          ),
          _tile(
            context,
            icon: Icons.hd,
            title: 'Qualidade de vídeo',
            subtitle: 'Auto · 480p · 720p · 1080p',
          ),
          _tile(
            context,
            icon: Icons.closed_caption,
            title: 'Legendas',
            subtitle: 'Habilitar ou desabilitar legendas',
          ),
          _tile(
            context,
            icon: Icons.volume_up,
            title: 'Áudio',
            subtitle: 'Selecionar faixa de áudio',
          ),
          const Divider(color: Color(0xFF1E293B)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Gerais',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
          ),
          SwitchListTile(
            title: const Text('Filtro de conteúdo adulto', style: TextStyle(color: Colors.white)),
            subtitle: const Text('Bloquear canais e conteúdos adultos', style: TextStyle(color: Colors.white70)),
            value: false,
            onChanged: (_) {},
            activeColor: const Color(0xFF0EA5E9),
            secondary: const Icon(Icons.security, color: Color(0xFF0EA5E9)),
          ),
          SwitchListTile(
            title: const Text('Modo escuro', style: TextStyle(color: Colors.white)),
            subtitle: const Text('Usar tema escuro do aplicativo', style: TextStyle(color: Colors.white70)),
            value: true,
            onChanged: (_) {},
            activeColor: const Color(0xFF0EA5E9),
            secondary: const Icon(Icons.dark_mode, color: Color(0xFF0EA5E9)),
          ),
          const Divider(color: Color(0xFF1E293B)),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.white),
            title: const Text('Sobre', style: TextStyle(color: Colors.white)),
            subtitle: const Text('Club Play v1.0.0', style: TextStyle(color: Colors.white70)),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.update, color: Colors.white),
            title: const Text('Verificar atualizações', style: TextStyle(color: Colors.white)),
            subtitle: const Text('Baixar a versão mais recente', style: TextStyle(color: Colors.white70)),
            onTap: () {},
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF0EA5E9)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () {},
    );
  }
}
