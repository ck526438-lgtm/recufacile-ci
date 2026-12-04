# Journal des versions

## 2.0.0 — Reconstruction propre

> Si la clé de signature change (nouveau keystore), désinstallez une fois l'ancienne
> version après avoir exporté une sauvegarde (Ma boutique → Exporter une sauvegarde).

- Projet natif Android/iOS désormais versionné : plus de génération par `flutter create`
  ni de patchs `sed`/Python à chaque build.
- CI simplifiée et fiable : analyse, tests, APK et AAB ; signature de release optionnelle
  et vérifiée, avec message d'erreur clair si les secrets sont incohérents.
- PDF : pagination ticket 80 mm valide (l'ancienne hauteur infinie pouvait produire
  un fichier illisible) et export via la feuille de partage.
- Sauvegarde/restauration : restauration atomique avec remise en place de l'ancienne
  base en cas d'échec.
- Code PIN : dérivation itérée (20 000 tours) avec migration transparente des anciens codes.
- Correction : annuler un reçu de correction rétablit l'original comme valide.
- Divers : reçu introuvable affiché proprement, suppression complète des fichiers
  (logo, PDF) avec les données, tests étendus.

## 1.1.1
- APK signé avec la clé définitive : les futures mises à jour s'installent par-dessus.
- Support WhatsApp (07 87 25 60 74) dans « Aide & avis ».

> Désinstallez une dernière fois l'ancienne version avant d'installer la 1.1.1.

## 1.1.0 — Prêt pour les premiers utilisateurs
- Page de téléchargement et politique de confidentialité (GitHub Pages).
- Nouvel écran **Aide & avis** : guide rapide, avis envoyés directement sur WhatsApp, recommander l'app.
- Bandeau automatique quand une nouvelle version est disponible.
- Signature stable de l'APK : les prochaines mises à jour s'installent par-dessus.
- Fichier AAB généré pour la publication sur le Play Store.
- Modèles « Signaler un problème » et « Proposer une idée ».

> ⚠️ Si vous avez installé la 1.0.0, désinstallez-la une fois avant d'installer la 1.1.0
> (changement de signature). Exportez d'abord une sauvegarde depuis **Ma boutique**.

## 1.0.0 — Première version
- Création, numérotation, PDF et partage des reçus.
- Catalogue, modes de paiement, historique, correction et annulation.
- Statistiques, code PIN / biométrie, sauvegarde, fonctionnement hors ligne.
