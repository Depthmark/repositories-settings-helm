---
title: Versions
description: Comment fixer la version du chart, ce que signifient sa version et son appVersion, comment une version est produite, et comment ces pages arrivent sur le site.
weight: 9
translationKey: helm-chart-versioning
---

## Choisir une référence {#choose-a-reference}

| Référence | Exemple | À utiliser quand |
| --- | --- | --- |
| Version du chart | `--version 0.1.1` | Par défaut. Vous revoyez chaque mise à niveau. |
| Empreinte du chart | `oci://ghcr.io/depthmark/charts/repo-settings@sha256:...` | Un moteur de politiques vérifie l'artefact du chart, ou il vous faut une référence que personne ne peut déplacer. |
| Aucune version | aucune | Jamais. Helm installe le chart le plus récent : ce qui tourne dépend du jour où vous avez lancé la commande. |

Le chart déploie une GitHub App qui change les paramètres des dépôts de toute une organisation. Fixez sa version comme celle de toute dépendance privilégiée, dans vos valeurs et dans l'outil de CD qui les applique.

Tant que la version majeure vaut `0`, un changement incompatible augmente la version mineure. Lisez le [journal des modifications du chart](https://github.com/Depthmark/repositories-settings-helm/blob/main/charts/repo-settings/CHANGELOG.md) pour chaque version que vous franchissez, pas seulement celle où vous arrivez.

## Version du chart et version de l'application {#chart-version-and-app-version}

| Champ de `Chart.yaml` | Sens |
| --- | --- |
| `version` | La version du chart lui-même. Elle change quand un gabarit ou une valeur change, même si le service n'a pas changé. |
| `appVersion` | La version de repositories-settings avec laquelle le chart a été testé, et la valeur par défaut de `image.tag`. |

Fixez le chart avec `--version`. Fixez le service à part avec `image.digest` quand les deux doivent évoluer séparément, et lisez le [journal des modifications](https://github.com/Depthmark/repositories-settings/blob/main/CHANGELOG.md) du service avant de faire tourner une autre image que le `appVersion` du chart.

## Comment une version est produite {#how-a-release-is-produced}

1. Les demandes de tirage sont fusionnées dans `main` par écrasement, avec un titre de commit conventionnel comme `feat:` ou `fix:`.
2. Release Please garde ouverte une demande de tirage de version avec la prochaine version de `Chart.yaml` et son journal des modifications.
3. La fusionner crée la version GitHub et son étiquette, `repo-settings-vX.Y.Z`.
4. Le workflow de publication empaquette le chart, le pousse vers `ghcr.io/depthmark/charts/repo-settings` et le signe avec cosign, sans clé, au moyen de l'identité GitHub Actions de la publication.

## Comment ces pages arrivent sur le site {#how-these-pages-reach-the-site}

Ces pages vivent dans le dépôt du chart, sous `docs/content/`, à côté du chart qu'elles décrivent. La racine du dépôt est un [module Hugo](https://gohugo.io/hugo-modules/) que le site de repositories-settings importe et monte à `/integrations/helm-chart/`.

Les étiquettes du chart, comme `repo-settings-v0.1.1`, portent le nom du composant : Go ne les lit donc pas comme des versions de module. Le site fixe par conséquent un commit de la branche `main` du chart, que Go enregistre comme une pseudo-version et qu'aucun push ultérieur ne peut changer. Un changement de page ici arrive sur le site en deux fusions : une ici, puis une dans le dépôt du site qui déplace la référence. Cette seconde fusion construit les pages et vérifie leurs liens.
