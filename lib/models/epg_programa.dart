class EpgPrograma {
  final String canalId;
  final String titulo;
  final String? descricao;
  final DateTime inicio;
  final DateTime fim;
  final String? genero;
  final String? classificacaoIndicativa;

  EpgPrograma({
    required this.canalId,
    required this.titulo,
    this.descricao,
    required this.inicio,
    required this.fim,
    this.genero,
    this.classificacaoIndicativa,
  });

  bool get estaNoAr {
    final agora = DateTime.now();
    return agora.isAfter(inicio) && agora.isBefore(fim);
  }

  bool get proximo {
    return inicio.isAfter(DateTime.now());
  }
}
