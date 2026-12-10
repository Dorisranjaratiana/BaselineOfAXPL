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

## Architecture

Le framework intègre quatre dimensions autour d'une description unique de chaque champ (SimpleRene) :

- **A** — Adaptation contextuelle : `AXPLFormBuilder` et les contextes (`AXPLContext`, `AXPLLevelContext`, `AXPLRequiredOnlyContext`, `AXPLCompositeContext`)
- **X** — Explicabilité : `AXPLExplanation`, une explication par niveau pour chaque champ
- **Ψ** — Réflexivité : `AXPLReflexivityEngine`, qui modifie le formulaire pendant que l'application tourne
- **L** — Low-Code : `AXPLFormApp`, la fenêtre Spec2 dont le formulaire est dessiné par Spec-Form

`AXPLFramework` est le point d'entrée unique qui assemble A et Ψ.

## Packages

- `AXPL-Descriptions` — extension de [SimpleRene](https://github.com/pharo-contributions/SimpleRene) : niveau `#simple` / `#base` / `#expert` et explications par niveau
- `AXPL-Core` — moteurs A et Ψ, contextes, façade `AXPLFramework`
- `AXPL-SpecForm` — adaptateur [Spec-Form](https://github.com/pharo-spec/Spec-Form) qui dessine les formulaires
- `AXPL-UI` — la fenêtre `AXPLFormApp`, ses menus et ses commandes (Commander2)
- `AXPL-Json` — export JSON des formulaires
- `AXPL-Examples` — exemples métier (`ClientHopital`, `Etudiant`), en dehors du framework
- `AXPL-Scenarios` — scénario réflexif exécutable (`AXPLReflexiveScenario`)
- `AXPL-Tests`, `AXPL-SpecForm-Tests` — 192 tests

## Tests

Dans le *Test Runner*, lancer les packages `AXPL-Tests` et `AXPL-SpecForm-Tests`. La CI les exécute à chaque push dans un Pharo 13 neuf.

## Remerciements

Merci à Stéphane Ducasse et à la communauté Pharo.

<img src="images/pharo-logo.png" alt="Pharo" height="60">

## Licence

MIT - voir le fichier [LICENSE](LICENSE).

## Auteur

RANJARATIANA Doris Michel - ENI Fianarantsoa - 2026
