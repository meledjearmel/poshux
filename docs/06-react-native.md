# React Native / Expo - Guide utilisateur

- **Source**: `scripts/06-react-native.ps1`
- **Objectif**: piloter facilement les commandes React Native et Expo.

## Fonctionnalites creees et utilite

- lancement des apps mobile: `rn-start`, `rn-android`, `rn-ios`.
- tooling Expo complet: `expo-start`, `expo-web`, `expo-android`, `expo-ios`, `expo-build`.
- diagnostic/debug: `rn-doctor`, `rn-status`, `rn-logs-*`, `expo-doctor`.
- maintenance projet: `rn-reset`, `rn-clean-build`, `rn-clean-all`.
- gestion ecosysteme mobile: `rn-add-package`, `rn-link`, `emu-*`, `ios-sim-list`.

## React Native

- `rn-start` : demarre Metro.
- `rn-android` : build + run Android.
- `rn-ios` : build + run iOS.
- `rn-reset` : reset cache Metro.
- `rn-clean-all` : nettoyage complet projet RN.
- `rn-clean-build` : nettoyage artefacts de build.

## Expo

- `expo-start`, `expo-web`, `expo-ios`, `expo-android`
- `expo-build`, `expo-submit`, `expo-publish`
- `expo-check-updates`, `expo-doc`, `expo-doctor`

## Debug / logs

- `rn-logs-android` : logs Android.
- `rn-logs-ios` : logs iOS.
- `rn-doctor` : diagnostic React Native.
- `rn-status` : etat environnement mobile.
- `rn-doc` : aide/doc rapide.

## Packages / emulateurs

- `rn-add-package <pkg>` : installer package RN.
- `rn-link <pkg>` : lier package natif.
- `emu-list`, `emu-start <name>` : emulateurs Android.
- `ios-sim-list` : simulateurs iOS dispo.

## Exemple rapide

- Démarrer Metro: `rn-start`
- Lancer Android: `rn-android`
- Vérifier l'env: `rn-doctor`
- Expo web: `expo-web`
