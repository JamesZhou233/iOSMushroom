# MushroomMetal

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [廣東話](README.yue.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="MushroomMetal" width="112">

Test de charge GPU natif pour iPhone et iPad. MushroomMetal dessine avec Metal un Mandelbulb animé de puissance huit pour mesurer les performances soutenues à mesure que l’appareil chauffe.

## Charge de rendu

Le nombre d’itérations borne la récurrence pour chaque évaluation du champ. Le nombre de groupes de différences règle le calcul des normales aux points d’intersection. Les deux réglages sont indépendants et s’appliquent aux images suivantes.

```mermaid
flowchart TB
    F["Champ fractal"] --> N["Normales"]
    N --> R["Metal"]
    R --> M["FPS / GPU"]
    R --> C["CSV"]
```

Le tableau de bord affiche les FPS des images terminées, le temps d’exécution des tampons de commandes GPU, l’état thermique, les informations matérielles et la batterie. Trois préréglages adaptés à l’appareil et un éditeur compilant les shaders Metal sur l’appareil sont intégrés.

## Protection thermique

**Le rendu s’arrête automatiquement quand iOS ou iPadOS signale un état thermique grave ou critique.** Pour désactiver l’arrêt automatique pendant la session, activez et confirmez « Continuer le rendu en état thermique critique » dans Réglages → Protection thermique. La fermeture de l’app rétablit le réglage par défaut. La protection thermique du système, dont la limitation de fréquence, reste active.

## Essai et export

1. Choisissez un préréglage ou réglez manuellement les deux paramètres de charge.
2. Lancez le rendu et surveillez les FPS, le temps GPU et l’état thermique.
3. Arrêtez le rendu et exportez le CSV depuis le tableau de bord. Conservez la même orientation, la même taille d’aperçu et le même shader lors des comparaisons.

Le CSV consigne l’heure UTC, le temps écoulé, les FPS des images terminées, l’intervalle entre images, le temps GPU, l’état thermique, la batterie en pourcentage, les réglages et les événements. Les mesures sont ajoutées à un fichier temporaire toutes les 0,5, 1 ou 1,8 secondes selon la charge et l’état thermique.

## Disponibilité

- iOS et iPadOS 17 ou ultérieur. Le tableau de bord iPad prend en charge les orientations portrait et paysage.
- Ouvrez le projet dans Xcode et choisissez le schéma partagé MushroomMetal. Configurez la signature pour l’exécution sur un appareil physique. [Xcode](MushroomMetal.xcodeproj)
- Téléchargez l’IPA ARM64 non signé depuis GitHub Releases, puis signez-le avant l’installation. [GitHub Releases](https://github.com/JamesZhou233/MushroomMetal/releases)
- Langues : anglais, chinois simplifié, chinois traditionnel, cantonais, japonais, espagnol, français et allemand.

## Contributeurs

- **Cznull** ([@cznull](https://github.com/cznull)) — Auteur du test WebGL original qui a inspiré le test fractal. [vsbm.html](https://github.com/cznull/cznull.github.io/blob/master/vsbm.html)

## Licence

Le code Swift original, la configuration de compilation, les ressources de localisation et la documentation sont sous MPL 2.0. Les fichiers couverts et modifiés doivent rester disponibles sous MPL 2.0 lors de leur distribution. Le shader Metal inspiré de l’original et les illustrations sont exclus. [MPL 2.0](LICENSE) · [LICENSE-SCOPE.md](LICENSE-SCOPE.md)

## Plan du dépôt

- [`App/MushroomMetal.swift`](App/MushroomMetal.swift) — Point d’entrée, tableau de bord, rendu, mesures et CSV
- [`App/Settings.swift`](App/Settings.swift) — Langues, appareil, préréglages, protection thermique et éditeur de shaders
- [`App/Fractal.metal`](App/Fractal.metal) — Champ fractal, rayons, normales et ombrage
- [`App/Assets.xcassets`](App/Assets.xcassets) · [`App/en.lproj/InfoPlist.strings`](App/en.lproj/InfoPlist.strings) — Icône et noms localisés de l’écran d’accueil
- [`MushroomMetal.xcodeproj`](MushroomMetal.xcodeproj) — Projet Xcode et schéma partagé
- [`.github/workflows/build.yml`](.github/workflows/build.yml) — Compilation et publication ARM64
- [`.gitignore`](.gitignore) — Règles d’exclusion des fichiers de compilation et d’édition
