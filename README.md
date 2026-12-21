# Archi-Prompt IA by P.-Müller

Application Android Flutter de génération de prompts IA et de fiches clients pour :
- Architectes
- Architectes d'intérieur / Designers
- Ingénieurs BTP
- Architectes paysagistes

## Identité visuelle
- Fond anthracite : `#121212`
- Cartes : `#1E1E1E`
- Accentuation or brossé : `#B58938`
- Icône Android : `assets/icon/app-icon.jpg` (générée via `flutter_launcher_icons`)

## Fichiers clés du dépôt
- `lib/main.dart` : interface 4 onglets (Accueil, Prompts, Favoris, Profil), ADN projet, contexte parcelle (Clôturée, Angle R+2/R+3, En pente), plan de série (Façade jour, Jardin, Salon, Nuit, Coupe BTP), climat tropical, prompt négatif, fiche WhatsApp et moteurs cibles (Midjourney, Flux, ControlNet).
- `pubspec.yaml` : dépendances Flutter et configuration `flutter_launcher_icons`.
- `.github/workflows/build2.yml` : compilation automatique de l'APK Android (`Artifacts > archi-prompt-ia-apk`) et nom Android `android:label`.

## Procédure de mise à jour de l'APK
1. Modifier le fichier voulu sur GitHub (`Valider les modifications`).
2. Ouvrir l'onglet `Actions` et attendre la coche verte de `Build2 APK`.
3. Télécharger `archi-prompt-ia-apk` dans `Artifacts`, extraire `app-release.apk` et installer sur Android.
