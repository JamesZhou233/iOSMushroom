# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

Nativer GPU-Stresstest für iPhone und iPad. MushroomMetal rendert mit Metal einen animierten Mandelbulb achter Potenz und misst die Dauerleistung, während sich das Gerät erwärmt.

## Renderlast

Die Fraktaliterationen begrenzen die Rekurrenzschritte pro Feldauswertung. Die Differenzgruppen bestimmen den Aufwand für die Normalenschätzung an Strahlentreffern. Beide Werte sind unabhängig einstellbar und gelten für nachfolgende Frames.

```mermaid
flowchart TB
    F["Fraktalfeld"] --> N["Normalen"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

Das Dashboard zeigt FPS fertiggestellter Frames, GPU-Ausführungszeit pro Befehlspuffer, Wärmezustand, Gerätedaten und Akkustand. Drei gerätespezifische Profile und ein Editor zur Metal-Shader-Kompilierung auf dem Gerät sind integriert.

## Wärmeschutz

**Das Rendering stoppt automatisch, wenn iOS oder iPadOS einen ernsten oder kritischen Wärmezustand meldet.** Um den automatischen Stopp für diese Sitzung zu deaktivieren, unter Einstellungen → Wärmeschutz „Bei kritischem Wärmezustand weiter rendern“ aktivieren und die einmalige Ausnahme bestätigen. Beim Beenden der App wird sie zurückgesetzt. Der Wärmeschutz des Systems einschließlich Drosselung bleibt aktiv.

## Test und Export

1. Ein Profil wählen oder beide Lastparameter manuell setzen.
2. Das Rendering starten und FPS, GPU-Zeit und Wärmezustand beobachten.
3. Das Rendering stoppen und die CSV im Dashboard exportieren. Für Vergleiche Ausrichtung, Vorschaugröße und Shader konstant halten.

Die CSV enthält UTC-Zeit, Laufzeit, FPS fertiggestellter Frames, Frame-Intervall, GPU-Zeit, Wärmezustand, Akkuprozent, Lastparameter und Ereignisse. Abhängig von Last und Wärmezustand werden Messwerte alle 0,5, 1 oder 1,8 Sekunden an eine temporäre Datei angehängt.

## Verfügbarkeit

- iOS und iPadOS ab Version 17. Das iPad-Dashboard unterstützt Hoch- und Querformat.
- Das Projekt in Xcode öffnen und das geteilte Schema MushroomMetal wählen. Für ein physisches Gerät die Signierung konfigurieren. [Xcode](MushroomMetal.xcodeproj)
- Die unsignierte ARM64-IPA aus GitHub Releases herunterladen und vor der Installation signieren. [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- Sprachen: Englisch, vereinfachtes und traditionelles Chinesisch, Kantonesisch, Japanisch, Spanisch, Französisch und Deutsch.

## Mitwirkende

- **Cznull** ([@cznull](https://github.com/cznull)) — Autor des ursprünglichen WebGL-Benchmarks, der als Vorlage für den Fraktaltest diente. [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## Lizenz

Der eigene Swift-Code, die Build-Konfiguration, die Lokalisierungsressourcen und die Dokumentation stehen unter MPL 2.0. Geänderte erfasste Dateien müssen bei der Verbreitung weiterhin unter MPL 2.0 bereitgestellt werden. Der vom Original inspirierte Metal-Shader und die App-Grafik sind ausgenommen. [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## Repository-Übersicht

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — App-Einstieg, Dashboard, Rendering, Messwerte und CSV
- [`App/Settings.swift`](App/Settings.swift) — Sprachen, Gerätedaten, Profile, Wärmeschutz und Shader-Editor
- [`App/Fractal.metal`](App/Fractal.metal) — Fraktalfeld, Strahlen, Normalen und Schattierung
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — App-Symbol und lokalisierte Home-Bildschirmnamen
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Xcode-Projekt und geteiltes Schema
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — ARM64-Build und Veröffentlichung
- [`.gitignore`](.gitignore) — Ausschlussregeln für Build- und Editordateien
