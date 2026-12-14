## 1. Modélisation de la Figure 2

La Figure 2 illustre un problème de concurrence entre deux processus :

- **T1** : le processus principal qui crée un nouveau thread et initialise la variable partagée `mThread`.
- **T2** : le thread nouvellement créé, qui peut commencer son exécution avant que `mThread` ait été initialisée.

Le problème vient du fait que la création du thread et l'affectation de `mThread` ne sont pas nécessairement atomiques. Le thread enfant peut commencer son exécution avant que la variable partagée mThread soit initialisée.

Pour représenter ce comportement, le modèle utilise trois variables :

- `mThread` : représente l'état d'initialisation de la variable partagée. La valeur `0` signifie qu'elle n'est pas encore initialisée, tandis que `1` signifie qu'elle l'est.
- `childStarted` : indique si le thread enfant a été créé et peut commencer son exécution.
- `badRead` : variable de surveillance qui passe à `TRUE` si le thread enfant lit `mThread` avant son initialisation.

Le modèle comporte deux processus :

- **T1** exécute d'abord l'étape `create`, qui rend le thread enfant exécutable, puis l'étape `initialize`, qui initialise `mThread` à `1`.
- **T2** attend que `childStarted` soit vrai, puis exécute l'étape `read`. Cette étape vérifie si `mThread` vaut encore `0`. Si c'est le cas, `badRead` passe à `TRUE`.

Cette modélisation est une abstraction du comportement du programme original : les valeurs `0` et `1` représentent l'état d'initialisation de la variable, et `badRead` permet de détecter une lecture prématurée.

## 2. Vérification du bug

Pour vérifier l'absence du bug, on définit l'invariant de sûreté suivant :

`NoBadRead == (badRead = FALSE)`

Cet invariant impose que le thread enfant ne lise jamais `mThread` avant son initialisation.

La configuration TLC utilise la spécification `Spec` et vérifie l'invariant `NoBadRead` :

```tla
SPECIFICATION Spec

INVARIANT NoBadRead
```

Si TLC détecte un état dans lequel `badRead` vaut `TRUE`, cela signifie que l'invariant est violé et que le bug est présent dans le modèle.

## 3. Reproduction du bug avec TLC

TLC détecte effectivement une violation de l'invariant `NoBadRead`.

La trace d'exécution obtenue est la suivante :

| Étape | Action | `childStarted` | `mThread` | `badRead` |
|---|---|---:|---:|---:|
| 1 | État initial | FALSE | 0 | FALSE |
| 2 | `T1` exécute `create` | TRUE | 0 | FALSE |
| 3 | `T2` exécute `wait` | TRUE | 0 | FALSE |
| 4 | `T2` exécute `read` | TRUE | 0 | TRUE |

Cette trace montre que le processus `T1` a rendu le thread enfant exécutable, mais n'a pas encore effectué l'initialisation de `mThread`.

Le processus `T2` peut alors poursuivre son exécution et lire `mThread` alors que sa valeur est toujours `0`.

À la quatrième étape, `badRead` devient `TRUE`. L'invariant `NoBadRead` est donc violé.

Le contre-exemple produit par TLC confirme ainsi le problème de concurrence illustré dans la Figure 2 : le thread enfant peut commencer à utiliser la variable partagée avant que celle-ci soit initialisée par le thread parent.

## 4. Correction du bug

Pour corriger le problème de concurrence, une variable de synchronisation appelée `ready` est ajoutée au modèle. Elle est initialisée à `FALSE`.

Le processus parent `T1` suit désormais cet ordre d'exécution :

1. Création du thread enfant.
2. Initialisation de la variable partagée `mThread`.
3. Passage de `ready` à `TRUE`.

De son côté, le processus enfant `T2` doit attendre que `ready` soit égal à `TRUE` avant de pouvoir lire ou utiliser `mThread`.

Cette correction repose sur un mécanisme de synchronisation qui garantit que l'initialisation de la variable partagée est terminée avant son utilisation par le thread enfant.

Dans une implémentation réelle, ce mécanisme peut être réalisé à l'aide d'un mutex et d'une variable de condition en C avec `pthreads`, ou d'un mécanisme équivalent dans un autre langage.

## 5. Vérification de la correction avec TLC

Le modèle corrigé `figure2_fixed.tla` a été vérifié avec TLC en utilisant l'invariant suivant :

```tla
NoBadRead == (badRead = FALSE)
```

Le résultat de TLC est positif : aucune violation de l'invariant n'a été détectée.

Les résultats de l'exécution sont les suivants :

- **Found :** 22 états explorés.
- **Distinct :** 15 états distincts.
- **Résultat :** Success.

Ces résultats montrent que, dans le modèle corrigé, aucun état ne permet au thread enfant de lire `mThread` avant son initialisation.

La comparaison des deux modèles confirme donc l'efficacité de la correction :

- Dans le modèle initial, TLC trouve un contre-exemple qui démontre le problème de concurrence.
- Dans le modèle corrigé, TLC ne trouve aucune violation de l'invariant `NoBadRead`.

La synchronisation ajoutée empêche ainsi le scénario problématique de la Figure 2 et garantit la propriété de sûreté vérifiée par TLC.
