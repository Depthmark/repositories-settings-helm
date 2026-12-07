---
title: Mise à niveau
description: Déployez une nouvelle version du chart ou de l'image, sachez ce qui redémarre les pods, changez le secret du webhook sans refuser une livraison, et revenez en arrière.
weight: 8
translationKey: helm-chart-upgrade
---

## Mettre à niveau le chart {#upgrade-the-chart}

Lisez le [journal des modifications du chart](https://github.com/Depthmark/repositories-settings-helm/blob/main/charts/repo-settings/CHANGELOG.md) pour chaque version entre la vôtre et la cible, puis :

```bash
helm upgrade repo-settings oci://ghcr.io/depthmark/charts/repo-settings \
  --namespace repo-settings \
  --version "$CHART_VERSION" \
  --values values.yaml
```

Passez le même fichier de valeurs qu'à l'installation. `--reuse-values` reprend les valeurs de la version précédente, mais il garde aussi les valeurs par défaut de l'ancienne version du chart : une nouvelle valeur par défaut ne vous atteint alors jamais.

## Ce qui redémarre les pods {#what-restarts-the-pods}

| Changement | Les pods sont redéployés |
| --- | --- |
| Une nouvelle image, par `image.tag`, `image.digest` ou le `appVersion` du chart | Oui |
| Toute valeur écrite dans le ConfigMap : `config`, `oidc`, `app.slug`, `app.disabledResources` | Oui, par l'empreinte du ConfigMap apposée sur le modèle de pod |
| Une valeur écrite dans le Secret : `app.appId`, `app.webhookSecret`, `app.privateKey`, `app.apiToken`, `app.metricsToken` | Non |
| Une clé modifiée dans `app.existingSecret` | Non |

Après un changement du Secret, redémarrez les pods vous-même :

```bash
kubectl rollout restart deployment/repo-settings --namespace repo-settings
```

## Vérifications de dérive pendant un déploiement {#drift-checks-during-a-rollout}

Chaque pod attend 30 secondes après le premier événement d'une rafale avant de vérifier la dérive, et garde cette attente en mémoire. Un pod qui s'arrête pendant qu'une vérification attend l'abandonne et journalise `drift check dropped at shutdown` : un déploiement ou un drainage de nœud peut donc perdre un rapport. Le prochain événement sur cette ressource la vérifie de nouveau. Avec 2 réplicas, une rafale répartie entre les deux pods est vérifiée une fois par chacun. Voir [Dérive des paramètres]({{< relref "/concepts/drift" >}}).

## Changer le secret du webhook {#rotate-the-webhook-secret}

`/webhook` refuse toute livraison dont la signature ne correspond pas. Changer d'abord le secret sur GitHub ferait refuser chaque livraison jusqu'à ce que les pods suivent : acceptez donc les deux secrets pendant le changement.

1. Définissez `app.webhookSecretNext` au nouveau secret et mettez la version à niveau. Les pods acceptent les livraisons signées avec l'un ou l'autre secret.
2. Remplacez le secret du webhook de l'App sur GitHub par le nouveau.
3. Déplacez le nouveau secret dans `app.webhookSecret`, videz `app.webhookSecretNext`, et mettez de nouveau à niveau.

Avec `app.existingSecret`, ajoutez le nouveau secret à ce Secret et nommez sa clé dans `app.existingSecretKeys.webhookSecretNext` à l'étape 1. À l'étape 3, écrivez-le sous la clé `WEBHOOK_SECRET` et videz `existingSecretKeys.webhookSecretNext`. Redémarrez les pods après chaque modification du Secret, comme ci-dessus.

## Revenir en arrière {#roll-back}

```bash
helm history repo-settings --namespace repo-settings
helm rollback repo-settings <revision> --namespace repo-settings
```

Un retour en arrière restaure les valeurs et le chart de cette révision. Il ne restaure pas un Secret que vous avez modifié vous-même.

## Désinstaller {#uninstall}

```bash
helm uninstall repo-settings --namespace repo-settings
```

Helm supprime le Secret qu'il a produit, et garde un Secret nommé dans `app.existingSecret`. L'App continue d'envoyer des webhooks, qui échouent désormais : désactivez le webhook de l'App, ou désinstallez l'App, sur GitHub.
