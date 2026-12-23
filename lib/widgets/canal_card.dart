import 'package:flutter/material.dart';

class Canal {
  final String nome;
  final String grupo;
  final String url;
  final bool ativo;

  const Canal({
    required this.nome,
    required this.grupo,
    required this.url,
    this.ativo = true,
  });
}

class CanalCard extends StatelessWidget {
  final Canal canal;
  final VoidCallback? onTap;

  const CanalCard({super.key, required this.canal, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: const Icon(Icons.tv, color: Color(0xFF0EA5E9)),
      title: Text(canal.nome, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      subtitle: Text(canal.grupo, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: canal.ativo
          ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
          : const Icon(Icons.cancel, color: Colors.red, size: 20),
    );
  }
}
