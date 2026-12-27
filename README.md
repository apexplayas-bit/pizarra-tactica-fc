# Pizarra Táctica FC

Juego 3D de fútbol para Android y PC desarrollado en **Godot 4.5.2-stable**.

## Características principales
- **10 ligas reales** (Premier League, LaLiga EA Sports, Serie A, Bundesliga, Ligue 1, Brasileirão Série A, Liga Profesional Argentina, LigaPro Serie A, Liga BetPlay Dimayor y MLS) con **209 clubes reales**, plantillas reales, estadios reales y **209 escudos oficiales**.
- **Futbolistas 3D humanos con esqueleto (`footballer_rigged.glb`)** optimizados para 60 FPS en Android, uniformes dinámicos por club, escudos en el pecho, dorsales, apellidos y animaciones completas.
- **Estadio broadcast 3D** con césped con normal map, red hexagonal, vallas LED, túnel de vestuarios con escudo del club, esquinas cerradas y pantallas gigantes.
- **Controles táctiles móviles** con joystick flotante, barra de potencia de tiro/pase, tiro colocado, presión / 2ª marca, 3 cámaras en vivo, cambios manuales y tiempo añadido.
- **Actualizador integrado vía GitHub Releases** en **Configuración → Actualizaciones (GitHub)**.

## Cómo publicar una actualización OTA (sin reinstalar el APK)
1. Haz tus cambios en scripts, escenas, plantillas, escudos, texturas o modelos 3D.
2. Exporta el paquete de recursos `patch.pck` desde Godot:
   ```bash
   godot --headless --export-pack "Android" build/patch.pck
   ```
3. Crea un **Release** en `apexplayas-bit/pizarra-tactica-fc` con una etiqueta superior (ej. `v1.0.1`) y adjunta `patch.pck`.
4. En el juego, entra en **Configuración → 🔄 Actualizaciones OTA (GitHub) → Buscar → ⚡ Instalar Parche OTA**. El juego descarga el `.pck`, lo aplica al instante y se recarga sin reinstalar el APK.

*(Si algún cambio toca el motor Godot, permisos Android o ícono de launcher, adjunta también el nuevo `.apk` al Release).*
