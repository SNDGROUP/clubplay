enum TipoConteudo { filme, serie }

enum Genero { acao, comedia, drama, terror, romance, documentario, infantil, esporte, noticias }

class Conteudo {
  final String id;
  final String titulo;
  final TipoConteudo tipo;
  final Genero genero;
  final int ano;
  final String sinopse;
  final String posterUrl;
  final String? backdropUrl;
  final String? diretor;
  final List<String> elenco;
  final int duracaoMinutos; // para filmes
  final List<ConteudoTemporada> temporadas; // para séries
  final bool emDestaque;

  Conteudo({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.genero,
    required this.ano,
    required this.sinopse,
    required this.posterUrl,
    this.backdropUrl,
    this.diretor,
    this.elenco = const [],
    this.duracaoMinutos = 0,
    this.temporadas = const [],
    this.emDestaque = false,
  });

  Conteudo copyWith({
    String? id,
    String? titulo,
    TipoConteudo? tipo,
    Genero? genero,
    int? ano,
    String? sinopse,
    String? posterUrl,
    String? backdropUrl,
    String? diretor,
    List<String>? elenco,
    int? duracaoMinutos,
    List<ConteudoTemporada>? temporadas,
    bool? emDestaque,
  }) {
    return Conteudo(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      tipo: tipo ?? this.tipo,
      genero: genero ?? this.genero,
      ano: ano ?? this.ano,
      sinopse: sinopse ?? this.sinopse,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      diretor: diretor ?? this.diretor,
      elenco: elenco ?? this.elenco,
      duracaoMinutos: duracaoMinutos ?? this.duracaoMinutos,
      temporadas: temporadas ?? this.temporadas,
      emDestaque: emDestaque ?? this.emDestaque,
    );
  }
}

class ConteudoTemporada {
  final int numero;
  final String titulo;
  final List<ConteudoEpisodio> episodios;

  ConteudoTemporada({
    required this.numero,
    required this.titulo,
    required this.episodios,
  });
}

class ConteudoEpisodio {
  final int numero;
  final String titulo;
  final String? sinopse;
  final String urlStream;
  final int duracaoMinutos;

  ConteudoEpisodio({
    required this.numero,
    required this.titulo,
    this.sinopse,
    required this.urlStream,
    this.duracaoMinutos = 0,
  });
}
