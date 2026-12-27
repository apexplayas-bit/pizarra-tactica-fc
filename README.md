# Pizarra Táctica FC

Juego 3D de fútbol para Android y PC desarrollado en **Godot 4.5.2-stable**.

## Características principales
- **10 ligas reales** (Premier League, LaLiga EA Sports, Serie A, Bundesliga, Ligue 1, Brasileirão Série A, Liga Profesional Argentina, LigaPro Serie A, Liga BetPlay Dimayor y MLS) con **209 clubes reales**, plantillas reales, estadios reales y **209 escudos oficiales**.
- **Futbolistas 3D humanos con esqueleto (`footballer_rigged.glb`)** optimizados para 60 FPS en Android, uniformes dinámicos por club, escudos en el pecho, dorsales, apellidos y animaciones completas.
- **Estadio broadcast 3D** con césped con normal map, red hexagonal, vallas LED, túnel de vestuarios con escudo del club, esquinas cerradas y pantallas gigantes.
- **Controles táctiles móviles** con joystick flotante, barra de potencia de tiro/pase, tiro colocado, presión / 2ª marca, 3 cámaras en vivo, cambios manuales y tiempo añadido.
- **Actualizador integrado vía GitHub Releases** en **Configuración → Actualizaciones (GitHub)**.

## Cómo publicar una nueva actualización para la app
1. Actualiza `APP_VERSION` en `scripts/autoload/game_data.gd` y `version/name` + `version/code` en `export_presets.cfg`.
2. Compila el nuevo `PizarraTacticaFC.apk`.
3. Crea un **Release** en este repositorio con una etiqueta superior (por ejemplo `v1.0.1`) y adjunta el archivo `.apk`.
4. En el juego, al tocar **Configuración → Actualizaciones (GitHub) → Buscar**, el juego detectará la nueva versión y mostrará el botón **Descargar APK**.
