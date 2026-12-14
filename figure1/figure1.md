# Violation d'atomicité dans MySQL – Figure 1

## 1. Description du bug

La Figure 1 illustre un bug de concurrence impliquant deux threads accédant à la variable partagée `thd->proc_info`.

```c
// Thread 1
S1: if (thd->proc_info) {
S2:     fputs(thd->proc_info, ...);
}

// Thread 2
S3: thd->proc_info = NULL;
```

Le problème survient parce que le Thread 1 vérifie que le pointeur n'est pas NULL (S1), puis l'utilise (S2). Cependant, le Thread 2 peut modifier le pointeur entre ces deux opérations en le définissant à NULL.

Il s'agit d'une **violation d'atomicité**.

## 2. Modèle PlusCal

La variable partagée (thread_info) est représentée par un booléen :

- `TRUE` : le pointeur est valide (non NULL).
- `FALSE` : le pointeur est NULL.

Les deux threads sont modélisés comme des processus distincts. S1 et S2 sont délibérément séparés en différentes actions atomiques, permettant au Thread 2 d'exécuter S3 entre les deux. 
S2 représente une abstraction de l'opération `fputs()`. Elle détecte si le pointeur est devenu NULL après la vérification initiale, en utilisant une assertion sur la variable partagée.

## 3. Détection du bug avec TLC


Le fichier de configuration `figure1.cfg` est le suivant :

```text
SPECIFICATION Spec
```

TLC devrait découvrir le contre-exemple suivant :

| Étape | Thread 1 | Thread 2 |
|---|---|---|
| 1 | S1 : vérifie que le pointeur n'est pas NULL | |
| 2 | | S3 : définit le pointeur à NULL |
| 3 | S2 : tente d'utiliser le pointeur NULL | |

À la dernière étape, `error` devient TRUE, violant l'invariant `NoNullUse`.

Cette exécution reproduit le même entrelacement que le bug illustré dans la Figure 1 : S1 → S3 → S2.

## 4. Correction du bug avec un mutex

Pour corriger le problème, les deux threads doivent utiliser le même mutex.

Le Thread 1 acquiert le mutex avant de vérifier le pointeur et le libère après l'avoir utilisé. Le Thread 2 doit acquérir le même mutex avant de modifier le pointeur.

Le modèle corrigé, `figure1_fixed.tla`, introduit une variable partagée :

```tla
mutex = FALSE;
```

Le mutex empêche le Thread 2 de modifier le pointeur pendant que le Thread 1 le vérifie et l'utilise.

TLC devrait donc vérifier le modèle corrigé sans trouver de violation de l'assertion.

## 5. Implémentation en C

La même solution peut être implémentée à l'aide de mutex POSIX :

```c
#include <stdio.h>
#include <pthread.h>

typedef struct {
    char *proc_info;
    pthread_mutex_t mutex;
} THD;

// Thread 1
void *thread1(void *arg)
{
    THD *thd = arg;

    pthread_mutex_lock(&thd->mutex);

    if (thd->proc_info != NULL) {
        fputs(thd->proc_info, stdout);
    }

    pthread_mutex_unlock(&thd->mutex);

    return NULL;
}

// Thread 2
void *thread2(void *arg)
{
    THD *thd = arg;

    pthread_mutex_lock(&thd->mutex);

    thd->proc_info = NULL;

    pthread_mutex_unlock(&thd->mutex);

    return NULL;
}
```

Le mutex doit être initialisé avant le démarrage des threads. Chaque accès concurrent susceptible de modifier ou d'utiliser `proc_info` doit suivre le même protocole de verrouillage.

Si le Thread 2 libère également la mémoire référencée par le pointeur, la désallocation de la mémoire doit être protégée par le même mécanisme de synchronisation.

## 6. Conclusion

Le modèle PlusCal initial reproduit la violation d'atomicité illustrée dans la Figure 1. TLC découvre une exécution où le Thread 1 vérifie le pointeur, le Thread 2 le définit à NULL, et le Thread 1 tente ensuite de l'utiliser.

Le modèle corrigé introduit un mutex pour protéger l'opération de vérification et d'utilisation. Cela empêche le Thread 2 de modifier le pointeur partagé pendant cette opération.

L'implémentation en C utilise des mutex POSIX pour fournir le même mécanisme de synchronisation dans un programme concurrent réel.
