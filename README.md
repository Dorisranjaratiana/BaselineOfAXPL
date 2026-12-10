# Framework AXΨL — Pilotage adaptatif des interfaces

Framework Low-Code pour le pilotage natif des interfaces adaptatives, **100 % Pharo** : les formulaires sont décrits avec [SimpleRene](https://github.com/pharo-contributions/SimpleRene), dessinés par [Spec-Form](https://github.com/pharo-spec/Spec-Form) dans une fenêtre Spec2, s'adaptent au niveau de l'utilisateur (trois interfaces : **Simple**, **Base**, **Expert**), expliquent chaque champ et se modifient pendant que l'application tourne (réflexivité Ψ).

Cette version ne contient **pas de partie web**.

## Ce que S. Ducasse a demandé

| Demande | Où c'est fait | Section |
|---|---|---|
| Réutiliser **SimpleRene** au lieu d'en réécrire une version | `BaselineOfAXPL` (dépendance épinglée sur un commit), `AXPL-Descriptions` (méthodes d'extension et propriétés de `SRDescription`, jamais de copie) | [Dépendance](#dépendance) |
| Dessiner les formulaires avec **Spec-Form** | `AXPL-SpecForm` : `AXPLSpecFormPresenter` (sous-classe de `SFContainerPresenter`) dans la fenêtre `AXPLFormApp` | [Dépendance](#dépendance) |
| **Objectif 2** — « créer une petite hiérarchie de contexte ; par exemple un contexte peut enlever les descriptions qui sont optionnelles » | `AXPLContext`, `AXPLLevelContext`, `AXPLRequiredOnlyContext`, `AXPLCompositeContext` ; la fenêtre affiche le contexte du niveau choisi | [Contextes](#contextes-objectif-2) |
| **Objectif 3** — « créer des commandes avec les descriptions, et créer des menus avec les commandes (Spec fait déjà cela) » | `AXPLCommand`, `AXPLFieldCommand` (Commander2) générées depuis chaque description ; barre de menus et clic droit sur chaque champ construits par Spec avec ces commandes, les commandes Ψ cachées hors du niveau Expert ; raccourcis clavier | [Commandes et menus](#commandes-et-menus-objectif-3) |

Tout est vérifié par **192 tests** (`AXPL-Tests`, `AXPL-SpecForm-Tests`), lancés par la CI à chaque push dans un Pharo 13 neuf.

## Essayer

### Avec l'image prête à l'emploi

Chaque version publiée (onglet **Releases**) contient `AXPL-image.zip` : une image Pharo 13 où AXΨL est déjà chargé. Dézipper, ouvrir `AXPL.image` avec [Pharo Launcher](https://pharo.org/download) (*Import*) ou la VM Pharo 13, puis dans un Playground :

```st
AXPLFormApp new targetObject: ClientHopital new; open.
AXPLReflexiveScenario demo.
```

### En chargeant le code (Pharo 13)

```st
Metacello new
    baseline: 'AXPL';
    repository: 'github://Dorisranjaratiana/BaselineOfAXPL:main/src';
    onConflict: [ :ex | ex useIncoming ];
    load.
```

`onConflict: [ :ex | ex useIncoming ]` : SimpleRene et Spec-Form sont épinglés sur un commit précis. Si l'image en contient déjà une autre version, Metacello lève sinon un `MetacelloConflictingProjectError` au lieu de choisir : cette ligne lui dit de prendre la version demandée par AXΨL — la même règle que la CI (`.smalltalk.ston`).

Les tests : *Test Runner*, packages `AXPL-Tests` et `AXPL-SpecForm-Tests`.

## Utilisation

```st
"Domaine médical"
AXPLFormApp new
    targetObject: ClientHopital new;
    open.
```

```st
"Domaine académique"
AXPLFormApp new
    targetObject: Etudiant new;
    open.
```

## Façade (AXPLFramework)

Un point d'entrée unique cache l'assemblage manuel de ① et Ψ (dériver le metaContainer, construire un `AXPLFormBuilder`, créer l'engine Ψ) — utile dès qu'on n'a pas besoin d'un `AXPLFormApp` complet (export JSON, script, tests...) :

```st
| framework visible |
framework := AXPLFramework for: ClientHopital new.
visible := framework visibleFieldsAt: #simple.    "① — filtrage par niveau"
framework psiEngine createField: 'Note interne' type: SRStringDescription level: #expert.    "Ψ"
framework psiEngine
    createField: 'Groupe sanguin' type: SRStringDescription level: #base
    explanation: 'Indispensable avant une transfusion.'.    "Ψ ② — avec son aide"
framework psiEngine updateExplanation: 'Nom' forLevel: #expert with: 'Nom d''état civil.'.    "② un niveau"
framework psiEngine updateExplanation: 'Nom' with: 'Nom de famille.'.    "② tous les niveaux"
framework psiEngine lastUndoableChange.    "'Explication : Nom [tous niveaux]'"
framework psiEngine undoLast.    "↶ défait la dernière intercession (canUndo pour savoir s'il en reste)"
framework saveTo: 'patient.ston'.    "💾 valeurs + modifications Ψ + trace, en STON"
framework := AXPLFramework loadFrom: 'patient.ston'.    "💾 objet et formulaire retrouvés"
```

Dans `AXPLFormApp`, *Enregistrer* (si toutes les valeurs sont valides) et *Ouvrir…* utilisent le dossier `axpl-dossiers` à côté de l'image Pharo.

Tous les visiteurs se construisent de la même façon, avec l'objet métier et le niveau — le visiteur Spec2 demande en plus un presenter pour ses widgets :

```st
json := (AXPLJsonVisitor on: client level: #simple) visit: visible.
layout := ((AXPLSpecVisitor on: client level: #simple) presenter: unSpPresenter; yourself) visit: visible.
```

## Réflexivité Ψ — l'API

Le moteur Ψ (`framework psiEngine`, classe `AXPLReflexivityEngine`) permet au formulaire de **s'observer et de se modifier pendant que l'application tourne**, sans toucher au code de la classe métier, sans recompiler ni redémarrer. Il agit sur le méta-modèle (les descriptions SimpleRene du formulaire). Ses méthodes sont rangées en trois familles, qui sont aussi les catégories de méthodes de la classe :

**Introspection ③** — lire le méta-modèle

| Message | Réponse |
|---|---|
| `fields`, `labels` | les champs du formulaire |
| `readDescription: 'Nom'` | la description SimpleRene du champ (ou `nil`) |
| `levelOf: 'Nom'`, `typeOf: 'Nom'` | son niveau, sa classe de description |
| `explanationOf: 'Nom' forLevel: #base` | son explication ② à ce niveau |
| `psiCreatedLabels` | les champs créés à l'exécution par Ψ |

**Intercession ④⑤⑥⑨** — modifier le méta-modèle à l'exécution

| Message | Effet |
|---|---|
| `createField: 'Note' type: SRStringDescription level: #base explanation: '…'` | ⑥ nouveau champ (Texte, Nombre, Booléen, Date…) |
| `createSelectionField: 'Groupe' options: #('A' 'B') level: #base explanation: '…'` | ⑥ nouveau champ à choix |
| `removeField: 'Note'` | ⑥ retire un champ |
| `relabelDescription: 'Allergies' to: 'Risques'` | ④ renomme (les explications sont gardées) |
| `setLevel: #simple ofDescription: 'Allergies'` | ⑨ change le niveau qui voit le champ |
| `updateExplanation: 'Nom' forLevel: #expert with: '…'` / `updateExplanation: 'Nom' with: '…'` | ⑤② change l'explication (un niveau / tous) |

Garanties : niveau inconnu refusé, label en double refusé, champ inconnu sans effet. Un champ créé n'a pas de variable d'instance : sa valeur vit dans le dictionnaire `properties` de l'objet métier.

**Histoire [t] ↶ 💾** — garder la trace, annuler, rejouer

| Message | Rôle |
|---|---|
| `traceLog` | chaque intercession, horodatée |
| `canUndo`, `lastUndoableChange`, `undoLast` | annuler, de la plus récente à la plus ancienne |
| `changes`, `replayChanges:` | les intercessions actives en données (sans bloc) : sauvegarde STON et rejeu |

## Scénario réflexif : l'épidémie

`AXPLReflexiveScenario` (package `AXPL-Scenarios`) est un scénario d'action réflexive exécutable, vérifié par la CI (`AXPLReflexiveScenarioTest`). Le dossier patient `ClientHopital` est en service ; une épidémie se déclare et le médecin-chef adapte le formulaire **pendant que l'application tourne** :

1. **Introspection ③** — l'infirmière (Simple) voit 5 champs ; « Allergies » est réservé au niveau Expert.
2. **Intercession ⑥②** — création de « Statut infectieux » (Simple), avec une explication par niveau.
3. **Intercession ⑨** — « Allergies » devient visible dès le niveau Simple.
4. **Intercession ④⑤** — renommé « Risques allergiques », explication Simple adaptée.
5. **Effet ①** — sans redémarrer, l'infirmière voit 7 champs et saisit les valeurs.
6. **Trace [t]** — 5 intercessions horodatées.
7. **Sauvegarde 💾** — le dossier rechargé a le même formulaire et les mêmes valeurs.
8. **Annulation ↶** — fin de l'épidémie : le formulaire redevient celui du code.

```st
AXPLReflexiveScenario run log.    "exécute les 8 étapes et renvoie le récit"
AXPLReflexiveScenario demo.       "étapes 1 à 7, récit dans le Transcript, fenêtre ouverte au niveau Simple"
```

## Contextes (objectif 2)

Ce qu'affiche le formulaire est décidé par un **contexte** — une petite hiérarchie de classes, comme proposé par S. Ducasse (« créer une petite hiérarchie de contexte ; par exemple un contexte peut enlever les descriptions qui sont optionnelles ») :

```
AXPLContext                    abstrait : accepts:, reasonForHiding:, label
 ├─ AXPLLevelContext           le niveau de l'utilisateur (Simple / Base / Expert)
 ├─ AXPLRequiredOnlyContext    seulement les champs obligatoires
 └─ AXPLCompositeContext       plusieurs contextes à la fois (&)
```

```st
framework visibleFieldsIn: (AXPLContext level: #base).
framework visibleFieldsIn: (AXPLContext level: #simple) & AXPLContext requiredOnly.    "admission en urgence"
framework hiddenFieldsIn: AXPLContext requiredOnly.
(AXPLContext level: #simple) reasonForHiding: allergies.    "'visible à partir du niveau Expert'"
```

Chaque contexte dit **pourquoi** il masque un champ (②). Les contextes se combinent (`AXPLContext >> &`, par exemple un niveau et `AXPLRequiredOnlyContext`) ; `AXPLContextTest` le vérifie. Dans `AXPLFormApp`, le contexte est celui du niveau choisi, et le bouton des champs masqués donne la raison de chaque masquage. Un nouveau contexte est une simple sous-classe d'`AXPLContext` : le framework n'a pas à changer.

## Commandes et menus (objectif 3)

Les actions de la fenêtre sont des **commandes** [Commander2](https://github.com/pharo-spec/Spec) (`CmCommand`), et **Spec construit avec elles tout ce qui les montre** — comme proposé par S. Ducasse (« créer des commandes avec les descriptions, et créer des menus avec les commandes (Spec fait déjà cela) ») :

```
AXPLCommand                       contexte = la fenêtre AXPLFormApp
 ├─ Ouvrir… (Ctrl+Maj+O), Enregistrer (Ctrl+Maj+S), Enregistrer sous…,
 │  Réinitialiser…, Fermer                                                  menu Fichier
 ├─ Nouveau champ… (Ctrl+Maj+N), Annuler Ψ (Ctrl+Maj+U), Trace Ψ… (Ctrl+Maj+T)  menu Ψ
 ├─ Guide d'utilisation (F1), À propos d'AXΨL                               menu Aide
 └─ AXPLFieldCommand              générées depuis chaque description
     ├─ Pourquoi ce champ ? (Ctrl+Maj+P)   ② type, obligatoire, niveau requis, origine, explication
     ├─ Renommer… (Ψ)   Changer le niveau… (Ψ)   Modifier l'explication… (Ψ)   Supprimer (Ψ)
     ├─ Rendre obligatoire / Rendre facultatif (Ψ)   selon l'état du champ ; pas pour une case à cocher
     └─ Modifier les options… (Ψ)                    seulement pour un champ à choix
```

**1. Des commandes créées depuis les descriptions, et qui en dépendent.** `AXPLFieldCommand commandsFor: uneDescription` crée une commande de chaque sorte qui s'applique à cette description (`appliesTo:`) : un champ à choix a *Modifier les options…*, un champ obligatoire a *Rendre facultatif*, un champ facultatif *Rendre obligatoire*, une case à cocher n'a ni l'un ni l'autre.

```st
AXPLFieldCommand commandsFor: (framework psiEngine readDescription: 'Sexe').
```

**2. Les menus construits par Spec avec ces commandes.** Une seule source pour chaque action, jamais de chemin codé à la main :

| Où | Construit par Spec avec |
|---|---|
| Barre de menus *Fichier / Champs / Aide*, plus *Ψ* en Expert, et la liste **Niveau** à droite sur la même ligne. *Fichier* est en sections séparées (Ouvrir, Enregistrer, Enregistrer sous / Réinitialiser, avec confirmation / Fermer) ; *Champs* a un sous-menu par champ affiché ; sans niveau choisi, il n'a qu'une entrée grisée (« Aucun champ — choisissez d'abord un niveau »). *Enregistrer* garde le nom du dossier ouvert, *Enregistrer sous…* en demande un. Le titre de la fenêtre indique le niveau (« ClientHopital — AXΨL · Expert ») | `asMenuBarPresenter` |
| **Clic droit** sur le nom d'un champ ou dans sa zone de saisie : les commandes de ce champ | `actions:` |

**3. Des raccourcis clavier.** Chaque commande principale a un raccourci (`defaultShortcutKey`) ; Spec l'affiche dans les menus et l'installe dans la fenêtre (`actions:`). *Pourquoi ce champ ?* (Ctrl+Maj+P) agit sur le champ qui a le focus. Les raccourcis évitent ceux de Pharo (Ctrl+O ouvre des outils, Ctrl+S et Ctrl+Z servent dans les champs de texte) ; sur Mac, Cmd remplace Ctrl.

**4. De nouvelles modifications Ψ pour ces commandes** : `setRequired:ofDescription:` et `setOptions:ofDescription:` sur le moteur Ψ — tracées, annulables et rejouées depuis une sauvegarde, comme les autres.

Les commandes Ψ (`isPsi`) ne sont **montrées** qu'au niveau le plus privilégié : en Simple et en Base, elles sont cachées — pas seulement grisées — dans les menus et le clic droit, comme les champs que le niveau masque. Une entrée n'est grisée que si sa commande est momentanément impossible (rien à annuler, aucun niveau choisi). Menus et clics droits suivent le niveau et les modifications Ψ. Ajouter une commande à tous les champs = ajouter une sous-classe d'`AXPLFieldCommand`.

**Tailles.** La fenêtre est juste assez large pour la ligne du haut en Expert (environ 495 pixels) : les menus *Fichier Champs Ψ Aide*, 1,5 cm, la liste **Niveau**, avec la même marge à droite qu'à gauche ; cette largeur ne change pas d'un niveau à l'autre (sans le menu Ψ, la liste reste à droite, un peu plus loin d'*Aide*) ; marges de 16 pixels, colonne des noms de 150 pixels, 10 pixels entre les lignes. Sa hauteur n'est pas calculée d'avance : la taille des lignes dépend de l'ordinateur (police, thème), alors AXΨL construit le formulaire, **mesure** où finit son dernier élément et ajuste la fenêtre pour laisser environ 16 pixels dessous (`fitWindowToForm:`). Elle ne dépasse jamais l'écran : au-delà, le formulaire défile.

**Les fenêtres de saisie restent dans la fenêtre AXΨL.** Nouveau champ, Renommer, Changer le niveau, Modifier l'explication ou les options, les confirmations (Réinitialiser, Supprimer, Annuler Ψ), Ouvrir, Enregistrer sous, le guide, À propos et les messages s'ouvrent dans une fenêtre `AXPLDialog`, centrée sous les menus et jamais plus grande que la fenêtre AXΨL. Depuis l'écran de départ, trop bas, celle-ci s'agrandit le temps de la saisie puis reprend sa taille. *Nouveau champ* demande tout en une fois (nom, type, niveau, options pour un champ Choix, explication facultative). Les boutons sont en français et nomment l'action (*Créer*, *Renommer*, *Supprimer*…). Les modifications Ψ réussies n'affichent pas de message : le formulaire change, cela suffit. Les tests pilotent ces fenêtres avec `SpWindowSimulateOpenModal` et vérifient qu'elles ne débordent pas.

Dans le formulaire, chaque nom de champ est centré verticalement sur sa zone de saisie, et une case à cocher (*Urgent*) est alignée sur son nom. La ligne d'état n'apparaît que lorsqu'elle a un message.

## Niveaux configurables

Les niveaux ne sont pas figés à `#simple #base #expert` : ils se configurent sans toucher au framework, du moins au plus privilégié. Chaque niveau voit ses champs et ceux des niveaux inférieurs ; le dernier voit tout et a accès à Ψ dans `AXPLFormApp`.

```st
AXPLFormBuilder levels: #(#visiteur #simple #base #expert).
AXPLFormBuilder resetLevels.    "retour à #(#simple #base #expert)"
```

Le filtrage ①, la validation Ψ et les listes de l'interface lisent tous `AXPLFormBuilder levels`. Un champ dont le niveau n'est pas dans la liste n'est visible que par le niveau le plus privilégié.

## Étendre AXPL — le protocole `descriptionForAXPL`

C'est l'unique point de branchement entre une classe métier et le framework. `ClientHopital` et `Etudiant` (dans `AXPL-Examples`) ne sont que deux exemples parmi une infinité possible — n'importe quelle classe peut devenir utilisable par AXPL en implémentant une seule méthode **de classe** :

```st
MaClasse class >> descriptionForAXPL [
    ^ SRPriorityContainer new
]
```

### Contrat

| | Obligatoire | Détail |
|---|---|---|
| Retour | **Oui** | Une instance de `SRPriorityContainer` (réel, de SimpleRene) |
| `label:` sur chaque description | **Oui** | Une String, **unique** dans le container — Ψ (`readDescription:`/`relabelDescription:`/`removeField:`) identifie un champ par son label ; un doublon rend le second champ inaccessible à Ψ |
| `accessor:` sur chaque description | **Oui** | Un Symbol correspondant à un getter/setter d'instance sur `MaClasse` (ex: `#nom` requiert `nom`/`nom:`) |
| `priority:` sur chaque description | Recommandé | Un Integer — `SRPriorityContainer` trie ses enfants par priorité ; sans cette valeur, l'ordre d'affichage n'est pas garanti |
| `level:` sur chaque description | Recommandé | Un des niveaux de `AXPLFormBuilder levels` (par défaut `#simple`, `#base`, `#expert`) — sans cette valeur, `#simple` s'applique (valeur de repli dans `SRDescription >> level`, extension AXPL) |
| `explanation:` sur chaque description | Optionnel | ② explicabilité graduée : une String (même explication à tous les niveaux) ou un `Dictionary` clé = niveau (ex: `Dictionary new at: #simple put: '...'; at: #expert put: '...'; yourself`). Rangée dans les **propriétés** de la description (`propertyAt: #axplExplanation`, décorateur `AXPLExplanation`) ; le `comment:` de SimpleRene reste une simple aide (String) et sert de repli. Un ancien `comment:` Dictionary (AXPL v1) reste lu |
| `properties` sur `MaClasse` | Nécessaire **seulement** pour Ψ | `^ properties ifNil: [ properties := Dictionary new ]` — requis uniquement si vous voulez que `AXPLReflexivityEngine>>createField:type:level:` puisse ajouter un champ à l'exécution sans variable d'instance dédiée (voir `SRPluggableAccessor`) |

### Classes de description disponibles

Toutes réelles, de SimpleRene, étendues par `AXPL-Descriptions` (jamais réimplémentées) :

- `SRStringDescription` — texte
- `SRNumberDescription` — nombre (`bePositive` pour valider > 0)
- `SRBooleanDescription` — case à cocher
- `SRDateDescription` — date
- `SRSingleOptionDescription` — liste déroulante (requiert aussi `options: #('A' 'B' ...)`)
- `SRPasswordDescription` — mot de passe : masqué dans la fenêtre, **jamais écrit** dans la sauvegarde ni dans l'export JSON

`SRMemoDescription` est affiché comme un texte d'une ligne. Tout autre type SimpleRene (`SRTimeDescription`, `SRDateAndTimeDescription`, `SRMultipleOptionDescription`, `SRSymbolDescription`, relations, fichiers…) **lève une erreur explicite** au rendu (« Type de description non supporté par AXPL : … ») plutôt que de devenir un champ texte qui n'enregistrerait jamais rien. Pour en ajouter un : une méthode d'extension `acceptAXPLVisitor:` sur la classe SimpleRene, et la méthode `visitXxxDescription:` correspondante dans chaque visiteur.

Validation native de SimpleRene, transparente avec AXPL : `beRequired`, `bePositive`, `addCondition: [ :v | ... ] labelled: 'message'`.

### Exemple minimal

```st
Object subclass: #Produit
    instanceVariableNames: 'nom prix'
    classVariableNames: ''
    package: 'MonAppli'.

Produit class >> descriptionForAXPL [
    | container |
    container := SRPriorityContainer new.
    container add: (SRStringDescription new
        label: 'Nom'; accessor: #nom; priority: 10; level: #simple; beRequired).
    container add: (SRNumberDescription new
        label: 'Prix'; accessor: #prix; priority: 20; level: #simple; bePositive).
    ^ container
]

"accessor: #nom exige un getter/setter d'instance — ici générés par
l'outil 'Create accessors' du navigateur, ou écrits à la main :"
Produit >> nom [ ^ nom ]
Produit >> nom: anObject [ nom := anObject ]
Produit >> prix [ ^ prix ]
Produit >> prix: anObject [ prix := anObject ]
```

Puis, exactement comme avec `ClientHopital` ou `Etudiant` : `AXPLFramework for: Produit new`, ou `AXPLFormApp new targetObject: Produit new; open`. **Aucune ligne du framework à modifier.**

Votre classe métier n'a pas à vivre dans un package AXPL — `AXPL-Examples` n'est qu'une démonstration ; la vôtre vit dans votre propre package, qui ne requiert qu'`AXPL-Descriptions` dans sa baseline.

## Architecture

Le framework intègre nativement quatre dimensions autour d'une méta-description unique :

- **A** — Adaptation contextuelle (AXPLFormBuilder, exposé via AXPLFramework)
- **X** — Explicabilité native (AXPLSpecVisitor)
- **Ψ** — Réflexivité actionnable (AXPLReflexivityEngine, exposé via AXPLFramework)
- **L** — Accessibilité Low-Code (AXPLFormApp)

## Packages

- `AXPL-Descriptions` — Extension du vrai [SimpleRene](https://github.com/pharo-contributions/SimpleRene) (niveau #simple/#base/#expert, explicabilité graduée)
- `AXPL-Core` — Moteurs A et Ψ, et la façade `AXPLFramework`
- `AXPL-Examples` — objets métier de démonstration (`ClientHopital`, `Etudiant`) — **ne fait pas partie du framework** : il ne requiert qu'`AXPL-Descriptions`, jamais l'inverse
- `AXPL-UI` — Interface L (desktop, Spec2) : la fenêtre `AXPLFormApp`, dont le formulaire est dessiné par Spec-Form
- `AXPL-Scenarios` — scénario réflexif exécutable (`AXPLReflexiveScenario`), au-dessus du framework et des exemples
- `AXPL-Json` — Export JSON pur (aucune dépendance Spec2), pour d'autres outils
- `AXPL-Tests` — suite de tests unitaires (①, Ψ, ⑦, généricité, extensions SimpleRene, façade) — groupe `core`
- `AXPL-SpecForm`, `AXPL-SpecForm-Tests` — adaptateur [Spec-Form](https://github.com/pharo-spec/Spec-Form) : formulaires AXΨL dessinés par Spec-Form (utilisé par `AXPL-UI`)

Un chargement par défaut (`load.`) charge tout le projet (groupe `default` = `core`). Il n'y a **aucune partie web** : AXΨL est 100 % Pharo.

## Dépendance

AXPL **dépend réellement** de [SimpleRene](https://github.com/pharo-contributions/SimpleRene) (Ducasse et al., MIT License), déclaré comme projet externe dans `BaselineOfAXPL`. Le package `AXPL-Descriptions` n'y ajoute que ce que SimpleRene n'a pas nativement — le niveau `level`/`level:` et l'explicabilité graduée `explanation:`/`commentFor:` — via des méthodes d'extension sur `SRDescription`, rangés dans son dictionnaire de **propriétés** (`propertyAt:`, le mécanisme d'extension de SimpleRene) plutôt qu'en dupliquant sa hiérarchie de classes ou en détournant un de ses champs. L'explication est un décorateur, `AXPLExplanation` (texte par niveau, texte commun, origine : champ déclaré ou créé par Ψ).

**Spec2** est livré avec toute image Pharo : on ne le déclare pas en dépendance de baseline, comme tout projet qui utilise l'interface native de Pharo.

**Spec-Form** : AXΨL **dépend de** [Spec-Form](https://github.com/pharo-spec/Spec-Form) (Esteban Lorenzano, organisation pharo-spec), le générateur de formulaires Spec2 construit sur SimpleRene, et **s'en sert pour dessiner ses formulaires** : la fenêtre `AXPLFormApp` affiche un `AXPLSpecFormPresenter` (sous-classe du `SFContainerPresenter` de Spec-Form). Spec-Form dessine la grille label / champ ; AXΨL lui donne les champs visibles au niveau ① (champs Ψ compris), l'aide de chaque champ ② et valide chaque saisie avec les règles de SimpleRene avant de l'écrire (memento direct `SRStraightMemento` ; une saisie refusée n'est pas écrite et son champ l'indique). Le formulaire Spec-Form s'utilise aussi seul :

```st
((AXPLFramework for: ClientHopital new) specFormPresenterAt: #expert) open.
```

Spec-Form est chargé comme **package** épinglé sur un commit, sans sa baseline : celle-ci demande SimpleRene sans version, ce qui remplacerait la version épinglée par AXΨL. `AXPLSpecVisitor` reste disponible comme générateur Spec2 sans Spec-Form.

Avec Pharo 13, Spec-Form (dernier commit : novembre 2023) a quatre manques, que `AXPLSpecFormBuilder` comble — tous constatés en CI ou dans une vraie image :
- pas de champ **Date** (pas de `visitDateDescription:`) : le champ disparaissait du formulaire ;
- les **mots de passe** s'affichent en clair (traités comme un texte ordinaire) ;
- `SpDatePresenter` ne prend pas d'**infobulle** (`help:` inconnu) ;
- le champ **à choix** (`newDropDown`, `SpDropDownPresenter`) n'a pas d'adaptateur Morphic : « No binding for DropDownAdapter found » à l'ouverture de la fenêtre. AXΨL utilise `newDropList`.

## Portage vers d'autres cibles

`AXPLVisitor` (dans `AXPL-Core`) est le contrat abstrait de génération, indépendant de tout toolkit UI. `AXPL-UI` (Spec2, la fenêtre) et `AXPL-Json` (export JSON) en sont deux implémentations concrètes, chacune ne dépendant que d'`AXPL-Core` — jamais l'une de l'autre.

## Licence

MIT License — voir le fichier LICENSE.

## Auteur

RANJARATIANA Doris Michel — ENI Fianarantsoa — 2026
