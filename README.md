# Framework AXΨL

AXΨL crée des formulaires à partir des descriptions [SimpleRene](https://github.com/pharo-contributions/SimpleRene) et les affiche avec [Spec-Form](https://github.com/pharo-spec/Spec-Form). Chaque formulaire :

- s'adapte au niveau de l'utilisateur (**Simple**, **Base**, **Expert**) ;
- explique chacun de ses champs ;
- peut être modifié pendant que l'application tourne (menu **Ψ**).

Le projet est entièrement en Pharo.

## Chargement (Pharo 13)

```st
Metacello new
    baseline: 'AXPL';
    repository: 'github://Dorisranjaratiana/BaselineOfAXPL:main/src';
    onConflict: [ :ex | ex useIncoming ];
    load.
```

`onConflict:` garde les versions de SimpleRene et de Spec-Form demandées par AXΨL si l'image en contient déjà d'autres.

## Lancer

```st
"Dossier patient"
AXPLFormApp new targetObject: ClientHopital new; open.

"Dossier étudiant"
AXPLFormApp new targetObject: Etudiant new; open.

"Scénario de modification en cours d'utilisation"
AXPLReflexiveScenario demo.
```

## Tests

Dans le *Test Runner*, lancer les packages `AXPL-Tests` et `AXPL-SpecForm-Tests`. La CI les exécute à chaque push dans un Pharo 13 neuf.

## Remerciements

Merci à Stéphane Ducasse et à la communauté Pharo.

<img src="images/pharo-logo.png" alt="Pharo" height="60">

## Licence

MIT - voir le fichier [LICENSE](LICENSE).

## Auteur

RANJARATIANA Doris Michel - ENI Fianarantsoa - 2026
