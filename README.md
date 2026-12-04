<p align="center">
  <img src="assets/icon/icon.png" width="120" alt="ReçuFacile CI" style="border-radius:28px">
</p>

<h1 align="center">ReçuFacile CI</h1>
<p align="center"><b>Votre commerce, simplement.</b><br>
Reçus numériques gratuits pour commerçants — <b>0 FCFA / mois, aucun abonnement</b>, fonctionne hors ligne.</p>

<p align="center">
  <a href="https://github.com/ck526438-lgtm/recufacile-ci/releases/latest/download/RecuFacile-CI.apk"><b>📲 Télécharger l'APK</b></a> ·
  <a href="https://ck526438-lgtm.github.io/recufacile-ci/">🌐 Site</a> ·
  <a href="https://github.com/ck526438-lgtm/recufacile-ci/issues/new/choose">💬 Donner son avis</a> ·
  <a href="https://ck526438-lgtm.github.io/recufacile-ci/confidentialite.html">🔒 Confidentialité</a>
</p>

---

## ✨ Fonctionnalités

| | |
|---|---|
| 🧾 **Création de reçu** | Client, produits/services, quantité, prix unitaire, remise, total automatique |
| 🔢 **Numérotation** | Numéro unique séquentiel `RC-000001`, date et heure |
| 📄 **PDF** | Reçu au format ticket 80 mm avec logo, code-barres et message de remerciement |
| 📤 **Partage** | WhatsApp, Bluetooth, e-mail (feuille de partage Android), impression / enregistrement |
| 📚 **Catalogue** | Produits habituels réutilisables ; prix modifiable à la vente sans toucher au catalogue |
| 💳 **Modes de paiement** | Espèces, Orange Money, MTN MoMo, Wave, Moov Money, Virement, Autre |
| 🔎 **Historique** | Recherche par n° ou client, filtres date / paiement / statut, re-partage |
| ✏️ **Correction & annulation** | Reçu de correction lié à l'original ; reçus annulés/corrigés conservés et identifiables |
| 📊 **Statistiques** | Ventes du jour, de la semaine, du mois, 7 derniers jours, répartition par paiement |
| 🔒 **Sécurité** | Code PIN (haché), empreinte / visage, sauvegarde & restauration, suppression des données |
| 📴 **Hors ligne** | Base SQLite locale — création, calculs, historique et PDF sans Internet |

## 🎨 Design

Dégradé bleu → turquoise de l'icône, reçus en **ticket blanc à encoches** avec pointillés et **code-barres**,
bouton rond noir et **pilule de partage à pastille citron vert**, carte « Aujourd'hui » en **billet festonné à dégradé**
et typographie très grasse.

## 🚀 Installer l'APK

Lien direct, toujours vers la dernière version :
**https://github.com/ck526438-lgtm/recufacile-ci/releases/latest/download/RecuFacile-CI.apk**

## 📦 Publier une nouvelle version

1. Augmenter `version:` dans `pubspec.yaml` **et** `AppConfig.version` dans `lib/config.dart`.
2. Ajouter une entrée dans `CHANGELOG.md`, pousser sur `main`.
3. Créer une release avec le tag `vX.Y.Z` : l'APK et l'AAB y sont ajoutés automatiquement.
   Les utilisateurs voient un bandeau « Nouvelle version disponible » dans l'app.

### Signature (nécessaire pour les mises à jour)
Secrets du dépôt (*Settings → Secrets and variables → Actions*) :
`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`.

- `KEYSTORE_BASE64` : contenu du fichier `.jks` encodé en base64
  (`base64 -w0 mon-keystore.jks > keystore.b64`).
- La CI vérifie le keystore et l'alias ; si les valeurs sont incohérentes, elle signe en
  debug et l'indique clairement dans les logs.
- Un tag `v*` n'est publié **que** si la signature release est valide : cela évite de
  diffuser un APK qui ne pourrait pas remplacer l'application installée.
- **Gardez une copie du fichier .jks** : sans lui, impossible de publier une mise à jour
  (y compris sur le Play Store).

## 🛠️ Développement

Prérequis : Flutter 3.29+ et Android SDK. Les dossiers natifs `android/` et `ios/`
sont versionnés : aucune génération ni script de patch n'est nécessaire.

```bash
git clone https://github.com/ck526438-lgtm/recufacile-ci.git
cd recufacile-ci
flutter pub get
flutter run
flutter test
```

La CI exécute `flutter analyze`, `flutter test`, puis construit l'APK et l'AAB à chaque
push. Aucun secret n'est requis pour les builds de PR ; la signature ne concerne que les
releases.

## 🧱 Architecture

```
lib/
├── main.dart                 # verrou PIN → configuration → accueil
├── theme/app_theme.dart      # couleurs & dégradés des maquettes
├── models/models.dart        # Commerçant, Produit, Reçu, Paiement, Statut
├── data/app_database.dart    # SQLite : reçus, lignes, catalogue, compteur, stats
├── state/app_state.dart      # état global (Provider)
├── services/                 # PDF, partage/sauvegarde, sécurité
├── widgets/                  # ticket à encoches, code-barres, pilule, tuiles
└── screens/                  # accueil, création, reçu, historique, ventes, boutique, catalogue, PIN
```

| Élément | Technologie |
|---|---|
| Application | Flutter / Dart |
| Base locale | SQLite (`sqflite`) |
| PDF | `pdf` + `printing` (ticket 80 mm, pagination automatique) |
| Partage | `share_plus` (Android Share) |
| Serveur | **Aucun** |

## 💚 Engagements

Aucun abonnement mensuel ou annuel · pas de paiement pour générer, exporter ou partager un reçu ·
pas de limite de reçus · aucune donnée envoyée à des tiers.
L'application **n'effectue aucun transfert d'argent** : elle enregistre le mode et le montant déclarés.

## 🗺️ Évolutions prévues

Gestion des stocks · clients · carnet de dettes · factures et devis · export Excel ·
sauvegarde Google Drive · plusieurs boutiques/utilisateurs · imprimante thermique Bluetooth.
