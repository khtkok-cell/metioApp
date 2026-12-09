# Météo Flutter

Application Android développée en Flutter et Dart dans le cadre du TP 03. Elle utilise Open-Meteo pour afficher la météo de ta position ou d’une ville recherchée.

## Fonctionnalités

- Conditions actuelles avec température ressentie, humidité, vent, pression et indice UV.
- Prévisions heure par heure sur 24 heures, graphique des températures et aperçu sur 7 jours.
- Géolocalisation, recherche de villes avec autocomplétion et favoris.
- Thème clair, sombre ou système. Température en °C ou °F et vent en km/h ou m/s.
- Consultation hors ligne des dernières données enregistrées pour les villes déjà chargées.

## Lancer le projet

Il faut un SDK Flutter avec Dart 3.14 ou une version 3.x plus récente, le SDK Android et un émulateur Android ou un téléphone avec le débogage USB activé.

Depuis le dossier qui contient `pubspec.yaml`, lance les commandes suivantes.

```sh
flutter pub get
flutter devices
flutter run -d <identifiant-android>
```

Remplace `<identifiant-android>` par l’identifiant Android affiché par `flutter devices`, par exemple `emulator-5554`.

Dans IntelliJ IDEA, ouvre la racine du projet, sélectionne ton appareil Android dans la barre du haut, puis lance `lib/main.dart` avec **Run ▶**. Au premier démarrage, tu peux autoriser la localisation ou rechercher une ville manuellement.

## Organisation du code

| Dossier | Rôle |
| --- | --- |
| `lib/screens/` | Écrans météo, recherche et paramètres |
| `lib/widgets/` | Composants d’affichage réutilisables |
| `lib/providers/` | Gestion de l’état avec Provider |
| `lib/data/` | Modèles, appels API, géolocalisation et stockage local |
| `lib/core/` | Configuration, thèmes et conversion des unités |

La configuration publique se trouve dans `.env.example`. L’application charge ce fichier au démarrage et accède aux données sans clé API. Les données météo proviennent d’[Open-Meteo](https://open-meteo.com/).
