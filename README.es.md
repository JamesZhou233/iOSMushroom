# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

Prueba nativa de estrés de GPU para iPhone y iPad. MushroomMetal renderiza con Metal un Mandelbulb animado de potencia ocho para medir el rendimiento sostenido a medida que se calienta el dispositivo.

## Carga de renderizado

Las iteraciones limitan los pasos de recurrencia por evaluación del campo. Los grupos de diferencias regulan el trabajo de estimación de normales en las intersecciones de los rayos. Ambos controles son independientes y se aplican a los fotogramas siguientes.

```mermaid
flowchart TB
    F["Campo fractal"] --> N["Normales"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

El panel muestra FPS de fotogramas completados, tiempo de ejecución de los búferes de comandos de GPU, estado térmico, datos del dispositivo y batería. Incluye perfiles bajo, medio y alto específicos del dispositivo y un editor que compila shaders de Metal en el dispositivo.

## Protección térmica

**El renderizado se detiene automáticamente cuando iOS o iPadOS informa de un estado térmico grave o crítico.** Para desactivar la parada automática durante la sesión, abre Ajustes → Protección térmica, activa «Seguir renderizando con temperatura crítica» y confirma la excepción. Se restablece al cerrar la app. La protección del sistema, incluida la limitación de frecuencia, sigue activa.

## Prueba y exportación

1. Selecciona un perfil o ajusta manualmente los dos controles de carga.
2. Inicia el renderizado y observa los FPS, el tiempo de GPU y el estado térmico.
3. Detén el renderizado y exporta el CSV desde el panel. Mantén la misma orientación, tamaño de vista previa y shader al comparar pruebas.

El CSV registra hora UTC, tiempo transcurrido, FPS de fotogramas completados, intervalo entre fotogramas, tiempo de GPU, estado térmico, porcentaje de batería, carga y eventos. Añade muestras a un archivo temporal cada 0,5, 1 o 1,8 segundos según la carga y el estado térmico.

## Disponibilidad

- iOS y iPadOS 17 o posteriores. El panel del iPad admite orientación vertical y horizontal.
- Abre el proyecto en Xcode y selecciona el esquema compartido MushroomMetal. Configura la firma para ejecutarlo en un dispositivo físico. [Xcode](MushroomMetal.xcodeproj)
- Descarga el IPA ARM64 sin firmar de GitHub Releases y fírmalo antes de instalarlo. [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- Idiomas: inglés, chino simplificado, chino tradicional, cantonés, japonés, español, francés y alemán.

## Colaboradores

- **Cznull** ([@cznull](https://github.com/cznull)) — Autor de la prueba WebGL original que sirvió de referencia para la prueba fractal. [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## Licencia

El código Swift original, la configuración de compilación, los recursos de localización y la documentación se ofrecen bajo MPL 2.0. Los archivos cubiertos que se modifiquen deben seguir disponibles bajo MPL 2.0 al distribuirlos. El shader Metal inspirado en el original y el material gráfico quedan excluidos. [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## Mapa del repositorio

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — Entrada de la app, panel, renderizado, métricas y CSV
- [`App/Settings.swift`](App/Settings.swift) — Idiomas, dispositivo, perfiles, protección térmica y editor de shaders
- [`App/Fractal.metal`](App/Fractal.metal) — Campo fractal, rayos, normales y sombreado
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — Icono y nombres localizados de inicio
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Proyecto Xcode y esquema compartido
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — Compilación y publicación ARM64
- [`.gitignore`](.gitignore) — Reglas de exclusión de archivos de compilación y edición
