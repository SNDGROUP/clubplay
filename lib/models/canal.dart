class Canal {
  final String id;
  final String nome;
  final String categoria;
  final String logoUrl;
  final List<String> fontes; // URLs do stream (M3U)
  final String? epgId;
  final String? programaAtual;
  final bool aoVivo;
  final bool funcionando;
  final int qualidadePreferida; // 0=auto, 1=480p, 2=720p, 3=1080p

  Canal({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.logoUrl,
    required this.fontes,
    this.epgId,
    this.programaAtual,
    this.aoVivo = false,
    this.funcionando = false,
    this.qualidadePreferida = 0,
  });

  Canal copyWith({
    String? id,
    String? nome,
    String? categoria,
    String? logoUrl,
    List<String>? fontes,
    String? epgId,
    String? programaAtual,
    bool? aoVivo,
    bool? funcionando,
    int? qualidadePreferida,
  }) {
    return Canal(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      categoria: categoria ?? this.categoria,
      logoUrl: logoUrl ?? this.logoUrl,
      fontes: fontes ?? this.fontes,
      epgId: epgId ?? this.epgId,
      programaAtual: programaAtual ?? this.programaAtual,
      aoVivo: aoVivo ?? this.aoVivo,
      funcionando: funcionando ?? this.funcionando,
      qualidadePreferida: qualidadePreferida ?? this.qualidadePreferida,
    );
  }

  String get fonteAtiva => fontes.isNotEmpty ? fontes.first : '';
}
