# Club Play Music

Aplicativo multiplataforma de IPTV: TV ao vivo, filmes e séries.
Ultra leve, otimizado para Android, iOS, Android TV e Smart TVs.

## Stack

- **Flutter** (Dart) — app nativo para Android, iOS, Android TV e Web (PWA)
- **video_player / chewie** — reprodução HLS/DASH com player nativo
- **Riverpod** — gerenciamento de estado
- **Hive / SQLite** — cache local de EPG, favoritos e histórico
- **dio** — requisições HTTP com cache
- **cached_network_image** — thumbnails e capinhas

## Telas

1. Início (Home)
2. TV ao Vivo (Linear)
3. Catálogo (Filmes e Séries)
4. Detalhe do conteúdo
5. Player de vídeo
6. Ajustes

## Como rodar

```bash
flutter pub get
flutter run
```

## Licença

Use apenas conteúdos dos quais você possui direitos de exibição. O Club Play não hospeda nem fornece conteúdo próprio.
