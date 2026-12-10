"
""Presenter principal du framework AXPL. Orchestre toutes les relations architecturales.
Slots principaux :
  - framework : la façade AXPLFramework — porte le metaContainer (source
    unique de vérité) et l'unique moteur Ψ, créés une seule fois dans targetObject:
  - levelDropList : sélection du niveau utilisateur (⑨), à droite des
    menus ; le titre de la fenêtre indique le niveau choisi
  - les actions passent toutes par des commandes Commander2 (AXPLCommand,
    objectif 3) : la barre de menus, la barre d'icônes à côté d'elle et le
    menu du clic droit sur chaque champ sont construits par Spec avec ces
    commandes, et leurs raccourcis clavier installés par Spec (actions:)
  - une seule ligne en haut : les menus Fichier, Champs, Ψ (niveau le
    plus privilégié seulement) et Aide, construits par Spec depuis les
    commandes, et la liste des niveaux à droite. Pas de barre d'outils :
    aucune action n'est à deux endroits. Les commandes Ψ (isPsi) sont
    cachées — pas seulement grisées — aux autres niveaux, dans les menus
    et le clic droit ;
    💾 dossiers STON rangés dans dossiersDirectory (par défaut
    <image>/axpl-dossiers)
updateInterface : méthode centrale qui orchestre ①②⑦⑧⑨⑩. Le formulaire
lui-même est dessiné par Spec-Form (AXPLSpecFormPresenter, package
AXPL-SpecForm), sous la liste des niveaux ; AXΨL lui donne les champs
visibles ①, l'explication de chaque champ ② et la validation des saisies.
targetObject: : point d'entrée — crée la façade puis déclenche le rendu.""
"
Class {
	#name : 'AXPLFormApp',
	#superclass : 'SpPresenter',
	#instVars : [
		'levelDropList',
		'formContainer',
		'bodyContainer',
		'statusLabel',
		'targetObject',
		'framework',
		'pendingErrors',
		'dossiersDirectory',
		'currentDossierName',
		'formPresenter',
		'menuContainer',
		'menuBar'
	],
	#category : 'AXPL-UI',
	#package : 'AXPL-UI'
}

{ #category : 'accessing' }
AXPLFormApp class >> neutralHeight [
    "Écran neutre : barre de titre, ligne des menus et du niveau, et le
    message, sans formulaire — mesuré sur une vraie fenêtre."
    ^ 60 + self menuBarHeight
]

{ #category : 'accessing' }
AXPLFormApp class >> windowWidth [
    "Les menus et la liste des niveaux à droite tiennent sur cette
    largeur ; la même à tous les niveaux."
    ^ 780
]

{ #category : 'accessing' }
AXPLFormApp class >> menuBarHeight [
    "La ligne des menus et de la liste des niveaux (28) et l'espacement
    qui la suit — mesurés sur une vraie fenêtre."
    ^ 36
]

{ #category : 'instance creation' }
AXPLFormApp class >> openOn: anAXPLFramework level: aLevel [
	"Ouvre la fenêtre sur ce formulaire, au niveau donné."
	| app |
	app := self new.
	app framework: anAXPLFramework.
	app open.
	app levelDropList selectItem: aLevel.
	^ app
]

{ #category : 'accessing' }
AXPLFormApp class >> neutralMessage [
    ^ 'Choisissez un niveau dans la liste en haut à droite pour afficher le formulaire.'
]

{ #category : 'layout' }
AXPLFormApp >> defaultLayout [
    "Une seule ligne en haut : les menus, et la liste des niveaux à droite.
    Hauteur fixe posée sur des boîtes jamais reconstruites : menuContainer
    est reconstruit à chaque changement de menus (refreshMenuBar) et Spec
    oubliait alors sa hauteur — la place en trop d'une grande fenêtre
    allait autour des menus. La liste des niveaux est hors de la partie
    reconstruite : reconstruite, une liste démarrant sans sélection
    efface son choix (verifyInitialStatus)."
    ^ SpBoxLayout newTopToBottom
        spacing: 8;
        borderWidth: 12;
        add: (SpBoxLayout newLeftToRight
                spacing: 8;
                add: (SpBoxLayout newTopToBottom add: menuContainer; yourself);
                add: levelDropList width: 170;
                yourself)
            withConstraints: [ :c | c height: 28; expand: false ];
        add: statusLabel expand: false;
        add: bodyContainer expand: true;
        yourself
]

{ #category : 'layout' }
AXPLFormApp >> formBodyLayoutScrollable: needsScroll [
    "Zone sous la liste des niveaux quand un niveau est choisi : le
    formulaire seul (les boutons sont en haut, dans la barre d'icônes).
    Le formulaire n'est défilant que s'il ne tient pas à l'écran : la
    zone défilante de Morphic affichait sinon une barre verticale dès que
    son contenu dépassait de quelques pixels, même quand tout tenait."
    ^ SpBoxLayout newTopToBottom
        spacing: 10;
        add: (needsScroll
            ifTrue: [ SpScrollableLayout with: formContainer ]
            ifFalse: [ formContainer ])
            expand: true;
        yourself
]

{ #category : 'accessing' }
AXPLFormApp >> bodyContainer [
    ^ bodyContainer
]

{ #category : 'accessing' }
AXPLFormApp >> formContainer [

	^ formContainer
]

{ #category : 'accessing' }
AXPLFormApp >> formContainer: anObject [

	formContainer := anObject
]

{ #category : 'initialization' }
AXPLFormApp >> initialize [
    super initialize.
    targetObject := nil.
]

{ #category : 'initialization' }
AXPLFormApp >> initializePresenters [
    statusLabel := self newLabel label: self class neutralMessage.
    "Aucun niveau sélectionné au départ (startWithoutSelection doit précéder
    items:, sinon Spec2 sélectionne d'office le premier) : choisir un
    niveau affiche directement son formulaire — d'où l'absence de bouton
    Rafraîchir, devenu redondant."
    levelDropList := self newDropList
        startWithoutSelection;
        items: AXPLFormBuilder levels;
        display: [ :item | 'Niveau : ' , item asString capitalized ];
        help: 'Niveau de l''utilisateur : le formulaire et les commandes s''y adaptent';
        whenSelectedItemChangedDo: [ :item | self updateInterface ].
    formContainer := self newPresenter.
    formContainer layout: SpBoxLayout newVertical.
    bodyContainer := self newPresenter.
    bodyContainer layout: SpBoxLayout newVertical.
    menuContainer := self newPresenter.
    menuContainer layout: SpBoxLayout newVertical.
    self refreshMenuBar.
]

{ #category : 'initialization' }
AXPLFormApp >> initializeWindow: aWindowPresenter [
    super initializeWindow: aWindowPresenter.
    aWindowPresenter
        title: self windowTitle;
        initialExtent: self class windowWidth @ self class neutralHeight.
    "Raccourcis clavier des commandes Fichier, Ψ et Aide : Spec les installe
    dans la fenêtre depuis le groupe de commandes donné à actions:, et ils
    marchent quel que soit le champ qui a le focus. Posés sur le
    presenter lui-même, ils n'étaient pas installés (constaté sur une
    vraie fenêtre)."
    aWindowPresenter actions: self windowActionsGroup.
]

{ #category : 'accessing' }
AXPLFormApp >> levelDropList [

	^ levelDropList
]

{ #category : 'accessing' }
AXPLFormApp >> levelDropList: anObject [

	levelDropList := anObject
]

{ #category : 'layout' }
AXPLFormApp >> formHeightFor: aFieldCount [
	"Hauteur du formulaire Spec-Form : 33 pixels par ligne (champ + espace
	entre les lignes de la grille, cf. AXPLSpecFormBuilder >> visitContainer:),
	la même règle que desiredHeightFor:hiddenButtonShown:, plus 10 : la
	ligne de la date (champ et bouton calendrier) est un peu plus haute —
	sans cette marge, le dernier champ était coupé au-dessus du bouton des
	champs masqués (constaté en Base sur une vraie fenêtre)."
	^ aFieldCount * 33 + 10
]

{ #category : 'accessing' }
AXPLFormApp >> displayedRowCount [
	"Lignes du formulaire affiché : une par champ (la grille Spec-Form
	alterne label et widget), plus le bouton des champs masqués s'il y en a."
	formPresenter ifNil: [ ^ 0 ].
	^ (formPresenter layout presenters size // 2)
		+ (formContainer layout presenters size - 1)
]

{ #category : 'updating' }
AXPLFormApp >> currentContext [
	"Objectif 2 : le contexte affiché — celui du niveau choisi (nil sur
	l'écran neutre). Les contextes se combinent (AXPLContext >> &, ex.
	« obligatoires seulement ») : voir AXPLContextTest."
	levelDropList selectedItem ifNil: [ ^ nil ].
	^ AXPLContext level: levelDropList selectedItem
]

{ #category : 'accessing' }
AXPLFormApp >> formPresenter [
	"Le formulaire Spec-Form du niveau affiché (nil sur l'écran neutre)."
	^ formPresenter
]

{ #category : 'accessing' }
AXPLFormApp >> framework [
	^ framework
]

{ #category : 'accessing' }
AXPLFormApp >> framework: anAXPLFramework [
	"Affiche un formulaire déjà préparé (par exemple modifié par Ψ dans
	un script ou un scénario) au lieu d'en créer un neuf."
	framework := anAXPLFramework.
	targetObject := anAXPLFramework targetObject
]

{ #category : 'accessing' }
AXPLFormApp >> metaContainer [
	^ framework metaContainer
]

{ #category : 'accessing' }
AXPLFormApp >> psiEngine [
	^ framework psiEngine
]

{ #category : 'initialization' }
AXPLFormApp >> resetInterface [
    "Annule aussi les saisies : targetObject est remplacé par une instance
    fraîche, pas seulement le metaContainer (sinon les valeurs déjà tapées
    restaient malgré le clic sur Annuler)."
    "Revient à l'écran neutre de départ : aucun niveau sélectionné, aucun
    formulaire. Avant, Annuler remettait la liste sur Simple : depuis Base
    ou Expert, ce changement de sélection relançait le rendu de Simple dans
    une fenêtre déjà réduite (champs écrasés, barres de défilement)."
    self targetObject: targetObject class new.
    currentDossierName := nil.
    levelDropList resetSelection.
    self showNeutralState.
]

{ #category : 'aide' }
AXPLFormApp >> guideText [
	^ 'AXΨL — Guide d''utilisation

1. Choisir un niveau
   La liste en haut à droite : Simple, Base ou Expert. Le formulaire ne
   montre que les champs utiles à ce niveau ; le bouton « champs
   masqués » dit pourquoi les autres sont cachés. Le titre de la fenêtre
   rappelle le niveau.

2. Remplir le formulaire
   Chaque saisie est vérifiée tout de suite. Survolez le nom d''un champ
   pour son explication ; clic droit : « Pourquoi ce champ ? »
   (Shift+Ctrl+P).

3. Fichier
   Ouvrir… (Shift+Ctrl+O). Enregistrer (Shift+Ctrl+S) : dans le dossier
   ouvert, le nom n''est demandé que la première fois. Enregistrer
   sous… : sous un nouveau nom. Réinitialiser… : efface les saisies,
   après confirmation. Fermer.

4. Champs
   Un sous-menu par champ affiché, avec ses commandes — les mêmes qu''au
   clic droit sur le champ. Elles sont générées depuis la description
   du champ.

5. Ψ — réflexivité (niveau Expert seulement)
   Nouveau champ… (Shift+Ctrl+N), Annuler Ψ (Shift+Ctrl+U), Trace Ψ…
   (Shift+Ctrl+T). Au clic droit sur un champ : le renommer, changer son
   niveau, le rendre obligatoire ou facultatif, modifier ses options ou
   son explication, le supprimer. Chaque modification est tracée,
   annulable et enregistrée avec le dossier.

Aide : ce guide (F1) et « À propos d''AXΨL ».'
]

{ #category : 'aide' }
AXPLFormApp >> aboutText [
	^ 'AXΨL — Framework {A, X, Ψ, L}

A  adaptatif : le formulaire suit le niveau de l''utilisateur
X  explicable : chaque champ dit pourquoi il est là, ou caché
Ψ  réflexif : les descriptions se modifient pendant l''exécution
L  généré : l''interface est produite depuis les descriptions

Pharo 13 · SimpleRene · Spec · Spec-Form · Commander'
]

{ #category : 'aide' }
AXPLFormApp >> openGuide [
	^ self openReadOnlyText: self guideText titled: 'AXΨL — Guide d''utilisation' extent: 560 @ 560
]

{ #category : 'aide' }
AXPLFormApp >> openAbout [
	^ self openReadOnlyText: self aboutText titled: 'À propos d''AXΨL' extent: 460 @ 240
]

{ #category : 'aide' }
AXPLFormApp >> openReadOnlyText: aString titled: aTitle extent: aPoint [
	"Une petite fenêtre de texte en lecture seule (guide, à propos)."
	| text |
	text := SpTextPresenter new
		text: aString;
		beNotEditable;
		yourself.
	^ text open
		title: aTitle;
		resize: aPoint;
		yourself
]

{ #category : 'actions' }
AXPLFormApp >> runReset [
    "Réinitialiser (menu Dossier) efface les saisies : on demande d'abord."
    (UIManager default confirm:
        'Réinitialiser : effacer les saisies et revenir à l''écran de départ ?')
        ifTrue: [ self resetInterface ]
]

{ #category : 'updating' }
AXPLFormApp >> showNeutralState [
    self window ifNotNil: [ :w | w resize: self class windowWidth @ self class neutralHeight ].
    formPresenter := nil.
    formContainer layout: SpBoxLayout newVertical.
    bodyContainer layout: SpBoxLayout newVertical.
    self showStatus: self class neutralMessage.
    self refreshWindowTitle.
    self refreshMenuBar.
]

{ #category : 'psi' }
AXPLFormApp >> runPsiCreateField [
    "⑥② Ψ crée un champ entièrement nouveau dans le metaContainer, adossé
    au dictionnaire #properties de targetObject plutôt qu'à une variable
    d'instance — avec son explication, facultative, dès la création."
    | types typeChoix label niveaux niveauChoix niveau typeClasses options explication |
    types := #( 'Texte' 'Nombre' 'Booléen' 'Date' 'Choix' ).
    typeChoix := UIManager default
        chooseFrom: types
        title: 'Ψ — Type du nouveau champ'.
    (typeChoix isNil or: [ typeChoix = 0 ]) ifTrue: [ ^ self ].

    label := UIManager default
        request: 'Ψ — Label du nouveau champ :'
        initialAnswer: ''.
    (label isNil or: [ label isEmpty ]) ifTrue: [ ^ self ].

    niveaux := AXPLFormBuilder levels collect: [ :each | each asString ].
    niveauChoix := UIManager default
        chooseFrom: niveaux
        title: 'Ψ — Niveau du nouveau champ "' , label , '"'.
    (niveauChoix isNil or: [ niveauChoix = 0 ]) ifTrue: [ ^ self ].
    niveau := (niveaux at: niveauChoix) asSymbol.

    typeChoix = 5 ifTrue: [
        | optionsText |
        optionsText := UIManager default
            request: 'Ψ — Options séparées par des virgules :'
            initialAnswer: ''.
        (optionsText isNil or: [ optionsText isEmpty ]) ifTrue: [ ^ self ].
        options := self parseOptions: optionsText ].

    "Facultative : laisser vide (ou fermer) crée le champ sans aide ;
    elle reste modifiable ensuite par Ψ → Modifier → l'explication."
    explication := UIManager default
        request: 'Ψ — Explication ② de "' , label , '" (aide affichée au survol, facultative) :'
        initialAnswer: ''.

    [ typeChoix = 5
        ifTrue: [
            self psiEngine
                createSelectionField: label
                options: options
                level: niveau
                explanation: explication ]
        ifFalse: [
            typeClasses := { SRStringDescription. SRNumberDescription. SRBooleanDescription. SRDateDescription }.
            self psiEngine
                createField: label
                type: (typeClasses at: typeChoix)
                level: niveau
                explanation: explication ] ]
        on: Error
        do: [ :err | ^ self inform: 'Ψ refusé : ' , err messageText ].

    self inform:
        'Ψ : champ "' , label , '" créé.'
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface.
]

{ #category : 'psi' }
AXPLFormApp >> explanationTargets [
    "Choix proposés pour modifier une explication : un niveau précis, ou
    tous les niveaux à la fois."
    ^ (AXPLFormBuilder levels collect: [ :each | each asString ]) asArray
        , #( 'Tous les niveaux' )
]

{ #category : 'psi' }
AXPLFormApp >> currentExplanationOf: aLabel forTarget: anIndex [
    "Texte proposé dans le dialogue : l'explication actuelle du niveau
    choisi, ou celle du niveau du champ pour 'Tous les niveaux'."
    | desc levels |
    desc := self psiEngine readDescription: aLabel.
    desc ifNil: [ ^ '' ].
    levels := AXPLFormBuilder levels.
    ^ desc commentFor: (anIndex <= levels size
        ifTrue: [ levels at: anIndex ]
        ifFalse: [ desc level ])
]

{ #category : 'psi' }
AXPLFormApp >> applyExplanation: aText to: aLabel forTarget: anIndex [
    "Applique l'explication via le moteur Ψ (donc tracée) au niveau
    choisi dans explanationTargets."
    | levels |
    levels := AXPLFormBuilder levels.
    anIndex <= levels size
        ifTrue: [ self psiEngine updateExplanation: aLabel forLevel: (levels at: anIndex) with: aText ]
        ifFalse: [ self psiEngine updateExplanation: aLabel with: aText ]
]

{ #category : 'psi' }
AXPLFormApp >> runPsiEditExplanation: aLabel [
    "⑤② Ψ modifie l'explication d'un champ, pour un niveau ou pour tous."
    | cibles cible texte |
    cibles := self explanationTargets.
    cible := UIManager default
        chooseFrom: cibles
        title: 'Ψ — Explication de "' , aLabel , '" pour quel niveau ?'.
    (cible isNil or: [ cible = 0 ]) ifTrue: [ ^ self ].
    texte := UIManager default
        request: 'Ψ — Explication ② de "' , aLabel , '" (' , (cibles at: cible) , ') :'
        initialAnswer: (self currentExplanationOf: aLabel forTarget: cible).
    texte ifNil: [ ^ self ].
    [ self applyExplanation: texte to: aLabel forTarget: cible ]
        on: Error
        do: [ :err | ^ self inform: 'Ψ refusé : ' , err messageText ].
    self inform:
        'Ψ : explication de "' , aLabel , '" mise à jour (' , (cibles at: cible) , ').'
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface.
]

{ #category : 'psi' }
AXPLFormApp >> runPsiChangeLevel: aLabel [
    "⑨ Ψ change le niveau qui voit ce champ (avec confirmation)."
    | niveauChoix niveaux nouveauNiveau |
    niveaux := AXPLFormBuilder levels collect: [ :each | each asString ].
    niveauChoix := UIManager default
        chooseFrom: niveaux
        title: 'Ψ — Nouveau niveau pour "' , aLabel , '"'.
    (niveauChoix isNil or: [ niveauChoix = 0 ]) ifTrue: [ ^ self ].
    nouveauNiveau := (niveaux at: niveauChoix) asSymbol.
    (UIManager default confirm:
        'Changer le niveau de "' , aLabel , '" en #' , nouveauNiveau , ' ?')
        ifFalse: [ ^ self ].
    self psiEngine setLevel: nouveauNiveau ofDescription: aLabel.
    self inform:
        'Ψ appliqué : "' , aLabel
        , '" → niveau #' , nouveauNiveau
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface
]

{ #category : 'psi' }
AXPLFormApp >> runPsiRelabel: aLabel [
    "④ Ψ renomme un champ (avec confirmation)."
    | nouveauLabel |
    nouveauLabel := UIManager default
        request: 'Nouveau label pour "' , aLabel , '" :'
        initialAnswer: aLabel.
    (nouveauLabel isNil or: [ nouveauLabel isEmpty ]) ifTrue: [ ^ self ].
    (UIManager default confirm:
        'Renommer "' , aLabel , '" en "' , nouveauLabel , '" ?')
        ifFalse: [ ^ self ].
    [ self psiEngine relabelDescription: aLabel to: nouveauLabel ]
        on: Error
        do: [ :err | ^ self inform: 'Ψ refusé : ' , err messageText ].
    self inform:
        'Ψ : "' , aLabel , '" → "' , nouveauLabel , '".'
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface
]

{ #category : 'psi' }
AXPLFormApp >> runPsiToggleRequired: aLabel [
    "Ψ rend le champ obligatoire, ou facultatif s'il l'est (avec confirmation)."
    | desc nouvelEtat |
    desc := self psiEngine readDescription: aLabel.
    desc ifNil: [ ^ self ].
    nouvelEtat := desc isRequired not.
    (UIManager default confirm:
        'Rendre "' , aLabel , '" ' , (nouvelEtat ifTrue: [ 'obligatoire' ] ifFalse: [ 'facultatif' ]) , ' ?')
        ifFalse: [ ^ self ].
    self psiEngine setRequired: nouvelEtat ofDescription: aLabel.
    self inform:
        'Ψ : "' , aLabel , '" est maintenant ' , (nouvelEtat ifTrue: [ 'obligatoire' ] ifFalse: [ 'facultatif' ]) , '.'
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface
]

{ #category : 'psi' }
AXPLFormApp >> runPsiEditOptions: aLabel [
    "Ψ change les options d'un champ à choix."
    | desc texte options |
    desc := self psiEngine readDescription: aLabel.
    desc ifNil: [ ^ self ].
    texte := UIManager default
        request: 'Ψ — Options de "' , aLabel , '", séparées par des virgules :'
        initialAnswer: (', ' join: (desc options collect: [ :each | each asString ])).
    texte ifNil: [ ^ self ].
    options := self parseOptions: texte.
    [ self psiEngine setOptions: options ofDescription: aLabel ]
        on: Error
        do: [ :err | ^ self inform: 'Ψ refusé : ' , err messageText ].
    self inform:
        'Ψ : options de "' , aLabel , '" : ' , (', ' join: options) , '.'
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface
]

{ #category : 'psi' }
AXPLFormApp >> runPsiUndo [
    "↶ Montre la modification Ψ qui va être défaite, puis l'annule."
    | change |
    self psiEngine canUndo ifFalse: [
        ^ self inform: 'Aucune modification Ψ à annuler.' ].
    (UIManager default confirm:
        'Annuler la dernière modification Ψ ?' , String cr
        , '« ' , self psiEngine lastUndoableChange , ' »')
        ifFalse: [ ^ self ].
    change := self undoLastPsiChange.
    self inform:
        'Ψ annulé : ' , change
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
]

{ #category : 'psi' }
AXPLFormApp >> undoLastPsiChange [
    "Annule la dernière intercession Ψ et redessine le formulaire au
    niveau courant. Renvoie le texte de la modification annulée."
    | change |
    change := self psiEngine undoLast.
    self updateInterface.
    ^ change
]

{ #category : 'psi' }
AXPLFormApp >> runPsiRemoveField: aLabel [
    "⑥ Ψ retire un champ entier du metaContainer."
    (UIManager default confirm: 'Supprimer le champ "' , aLabel , '" ?')
        ifFalse: [ ^ self ].
    self psiEngine removeField: aLabel.
    self inform:
        'Ψ : champ "' , aLabel , '" supprimé.'
        , String cr
        , 'Horodatage : ' , DateAndTime now printString.
    self updateInterface.
]

{ #category : 'updating' }
AXPLFormApp >> canSave [
    "Valide chaque champ du metaContainer (règles réelles de SimpleRene :
    beRequired, bePositive, conditions personnalisées...) avant de confirmer
    l'enregistrement. Les valeurs sont déjà sur targetObject au fil de la
    saisie (cf. AXPLSpecVisitor) ; si toutes sont valides, le dossier
    (valeurs + modifications Ψ) peut être écrit dans un fichier STON.
    Sinon, l'utilisateur est prévenu et la réponse est false."
    | invalides |
    self pendingErrors ifNotEmpty: [ :errors |
        self inform:
            'Impossible d''enregistrer : ces champs affichent une saisie refusée'
            , ' (l''objet garde l''ancienne valeur) :'
            , String cr
            , (errors associations
                inject: ''
                into: [ :acc :each | acc , '- ' , each key , ' : ' , each value asString , String cr ]).
        ^ false ].
    invalides := self invalidFields.
    invalides isEmpty ifTrue: [ ^ true ].
    self inform:
                'Impossible d''enregistrer, champs invalides :'
                , String cr
                , ((invalides collect: [ :d | '- ' , d label ]) inject: '' into: [ :acc :line | acc , line , String cr ]).
    ^ false
]

{ #category : 'actions' }
AXPLFormApp >> save [
    "Fichier ▸ Enregistrer : écrit dans le dossier ouvert sans rien
    demander ; le nom n'est demandé que la première fois."
    self canSave ifFalse: [ ^ self ].
    currentDossierName ifNil: [ ^ self runSaveDossierAs ].
    self writeDossierNamed: currentDossierName
]

{ #category : 'actions' }
AXPLFormApp >> saveAs [
    "Fichier ▸ Enregistrer sous… : demande toujours un nom."
    self canSave ifTrue: [ self runSaveDossierAs ]
]

{ #category : 'updating' }
AXPLFormApp >> showHiddenFieldsExplanation: aCollectionOfDescriptions [
    "② Explique en un seul écran pourquoi chaque champ masqué ne s'affiche
    pas au niveau courant, au lieu d'un bouton par champ."
    self inform: (self hiddenFieldsExplanationText: aCollectionOfDescriptions)
]

{ #category : 'updating' }
AXPLFormApp >> hiddenFieldsExplanationText: aCollectionOfDescriptions [
    "Pour chaque champ masqué : le niveau qui le débloque (la vraie raison
    du masquage), puis ce qu'il signifie à ce niveau-là. Avant, seule la
    signification au niveau courant était donnée — elle ne disait pas
    pourquoi le champ était caché ni comment le voir."
    "Objectif 2 : la raison vient du contexte qui masque le champ (niveau
    insuffisant, ou champ facultatif en « obligatoires seulement »)."
    | context |
    context := self currentContext.
    ^ aCollectionOfDescriptions
        inject: 'Champs masqués — ' , context label , ' :' , String cr
        into: [ :acc :d |
            | required expl |
            required := AXPLFormBuilder requiredLevelFor: d.
            expl := d commentFor: required.
            acc , '- ' , d label , ' — ' , (context reasonForHiding: d)
                , (expl isEmpty ifTrue: [ '' ] ifFalse: [ ' : ' , expl ])
                , String cr ]
]

{ #category : 'updating' }
AXPLFormApp >> invalidFields [
    "Les champs dont la valeur actuelle ne respecte pas les règles de
    SimpleRene (beRequired, bePositive, conditions personnalisées)."
    ^ self metaContainer children
        reject: [ :d | d isSatisfiedBy: (d read: targetObject) ]
]

{ #category : 'psi' }
AXPLFormApp >> parseOptions: aString [
    "'A, B ,AB' → #('A' 'B' 'AB') : options d'un champ Choix créé par Ψ."
    ^ (((aString substrings: ',') collect: [ :each | each trimBoth ])
        reject: [ :each | each isEmpty ]) asArray
]

{ #category : 'accessing' }
AXPLFormApp >> showTrace [
    "Affiche le log Ψ horodaté et l'exporte aussi vers un fichier texte,
    pour garder une trace consultable en dehors de l'image Pharo."
    | log text path |
    log := self psiEngine traceLog.
    log isEmpty
        ifTrue: [ ^ self inform: 'Aucune intercession enregistrée.' ].
    text := log inject: '' into: [ :acc :each |
        acc , each key printString , ' — ' , each value , String cr ].
    path := FileLocator workingDirectory / ('axpl-trace-' , (DateAndTime now printString copyReplaceAll: ':' with: '-') , '.txt').
    path writeStreamDo: [ :stream | stream nextPutAll: text ].
    self inform: text , String cr , 'Exportée vers : ' , path fullName.
]

{ #category : 'accessing' }
AXPLFormApp >> statusLabel [

	^ statusLabel
]

{ #category : 'accessing' }
AXPLFormApp >> statusLabel: anObject [

	statusLabel := anObject
]

{ #category : 'accessing' }
AXPLFormApp >> targetObject [
	^ targetObject
]

{ #category : 'accessing' }
AXPLFormApp >> targetObject: anObject [
    targetObject := anObject.
    framework := AXPLFramework for: anObject.
]

{ #category : 'layout' }
AXPLFormApp >> resizeWindowFor: visibleFieldCount hiddenButtonShown: hasHiddenButton [
    "Adapte la hauteur de la fenêtre au nombre de champs réellement
    affichés à ce niveau, au lieu d'une hauteur fixe qui laisse un grand
    vide en Simple/Base et déborde à peine en Expert."
    "Corrigé : on appelait `self window extent:`, qui n'est que
    SpPresenter >> extent: (^ extent := aPoint) — la valeur était
    mémorisée mais la fenêtre déjà ouverte ne bougeait jamais.
    SpWindowPresenter >> resize: passe par l'adaptateur Morphic et
    redimensionne réellement la fenêtre (ou attend qu'elle s'ouvre)."
    self window ifNotNil: [ :w |
        w resize: self class windowWidth @ ((self desiredHeightFor: visibleFieldCount hiddenButtonShown: hasHiddenButton)
            min: self maxWindowHeight) ].
]

{ #category : 'layout' }
AXPLFormApp >> desiredHeightFor: visibleFieldCount hiddenButtonShown: hasHiddenButton [
    "33 = hauteur d'une ligne de champ (≈25) + espacement du visiteur (8) ;
    85 = barre de titre, ligne du message, marge du formulaire (10),
    espacements et bordures (les
    boutons et le niveau sont dans la barre d'outils, comptée dans
    menuBarHeight) — mesurés sur une vraie fenêtre. L'ancienne
    estimation (41 et 270) laissait un grand vide sous les champs."
    | rowCount |
    rowCount := visibleFieldCount + (hasHiddenButton ifTrue: [ 1 ] ifFalse: [ 0 ]).
    ^ (rowCount * 33) + 85 + self class menuBarHeight max: 300
]

{ #category : 'layout' }
AXPLFormApp >> maxWindowHeight [
    "Jamais plus haut que l'écran Pharo : sinon le bas du formulaire
    passe sous le bord de l'écran. Au-delà, la zone
    du formulaire défile (cf. defaultLayout)."
    ^ self currentWorld
        ifNil: [ 950 ]
        ifNotNil: [ :world | world height - 40 ]
]

{ #category : 'updating' }
AXPLFormApp >> updateInterface [
    | level context visibleDescs hidden newLayout |
    targetObject ifNil: [ ^ self ].
    level := levelDropList selectedItem.
    level ifNil: [ ^ self showNeutralState ].

    "① Filtrage adaptatif (A), par le contexte courant (objectif 2) :
    le niveau, éventuellement combiné à « obligatoires seulement »."
    context := self currentContext.
    visibleDescs := framework visibleFieldsIn: context.

    "Titre contextuel ; les nouveaux widgets affichent les valeurs de
    l'objet, donc aucune saisie refusée en attente."
    pendingErrors := Dictionary new.
    self showStatus: ''.
    self refreshWindowTitle.


    "⑦ Génération des widgets (L) par Spec-Form : la grille label / champ
    est dessinée par Spec-Form (pharo-spec/Spec-Form), alimentée par AXΨL."
    formPresenter := AXPLSpecFormPresenter
        on: framework
        level: level
        fields: visibleDescs
        owner: self
        validationHandler: [ :desc :message | self validationOf: desc changedTo: message ].
    "Objectif 3 : clic droit et raccourcis sur chaque champ, avec les
    commandes générées depuis sa description."
    self installFieldActions: visibleDescs.
    "Hauteur explicite : ajouté avec expand: false, le formulaire Spec-Form
    ne recevait que sa hauteur « naturelle », celle d'UNE ligne de la
    grille — seul le premier champ (Nom) était visible. Constaté dans une
    vraie image."
    newLayout := SpBoxLayout newVertical
        spacing: 8;
        add: formPresenter height: (self formHeightFor: visibleDescs size);
        yourself.

    "② Champs masqués avec explication (X) — un seul bouton groupé plutôt
    qu'un par champ, pour ne pas noyer les champs visibles."
    hidden := framework hiddenFieldsIn: context.
    hidden notEmpty ifTrue: [
        newLayout add: (self newButton
            icon: (self iconNamed: #help);
            label: hidden size printString , ' champ(s) masqué(s) dans ce contexte — pourquoi ?';
            action: [ self showHiddenFieldsExplanation: hidden ])
            expand: false ].

    "On remplace la zone sous la liste des niveaux (bodyContainer layout:,
    un ObservableSlot que Spec2 reconstruit seul) au lieu d'appeler
    self update : cette reconstruction de toute la fenêtre, marquée
    obsolète par Spec2, recréait aussi la liste des niveaux — qui,
    démarrant sans sélection, effaçait alors le niveau qu'on venait de
    choisir (SpMorphicDropListAdapter>>verifyInitialStatus).
    La fenêtre prend sa taille finale AVANT la construction du nouveau
    formulaire : la zone défilante (GeneralScrollPaneMorph) étire son
    contenu (spaceFill) à la taille qu'elle a au moment de la
    construction. Construit dans la fenêtre encore haute d'Expert, le
    formulaire Simple gardait cette hauteur une fois la fenêtre réduite
    — d'où des barres de défilement en revenant à Simple, jamais en
    partant de l'écran neutre (la fenêtre y grandit au lieu de rétrécir)."
    self resizeWindowFor: visibleDescs size hiddenButtonShown: hidden notEmpty.
    formContainer := self newPresenter.
    formContainer layout: newLayout.
    bodyContainer layout: (self formBodyLayoutScrollable:
        (self desiredHeightFor: visibleDescs size hiddenButtonShown: hidden notEmpty)
            > self maxWindowHeight).
    self refreshMenuBar.
]

{ #category : 'updating' }
AXPLFormApp >> showStatus: aString [
    "La ligne de message, sous les menus : cachée quand il n'y a rien à
    dire, pour ne pas laisser une bande vide au-dessus du formulaire."
    statusLabel label: aString.
    statusLabel visible: aString notEmpty
]

{ #category : 'updating' }
AXPLFormApp >> windowTitle [
    "« ClientHopital — AXΨL · Expert — patient1 » : le titre dit toujours
    le niveau et le dossier ouvert."
    | title |
    targetObject ifNil: [ ^ 'Framework {A,X,Ψ,L}' ].
    title := targetObject class name , ' — AXΨL'.
    levelDropList selectedItem ifNotNil: [ :level |
        title := title , ' · ' , level asString capitalized ].
    currentDossierName ifNotNil: [ :name | title := title , ' — ' , name ].
    ^ title
]

{ #category : 'updating' }
AXPLFormApp >> refreshWindowTitle [
    self window ifNotNil: [ :w | w title: self windowTitle ]
]

{ #category : 'accessing' }
AXPLFormApp >> pendingErrors [
    "Champs dont l'écran montre une saisie refusée : label -> message de
    SimpleRene. L'objet garde alors son ancienne valeur ; tant que ce
    dictionnaire n'est pas vide, Enregistrer refuse."
    ^ pendingErrors ifNil: [ pendingErrors := Dictionary new ]
]

{ #category : 'updating' }
AXPLFormApp >> validationOf: aDescription changedTo: messageOrNil [
    "Appelé par le visiteur à chaque saisie. En haut de la fenêtre, un
    message COURT : le message complet de SimpleRene, parfois long,
    élargissait tout le formulaire au-delà de la fenêtre. Il reste dans
    l'infobulle du champ et dans le refus d'Enregistrer. Une saisie
    corrigée retire l'erreur."
    messageOrNil
        ifNil: [ self pendingErrors removeKey: aDescription label ifAbsent: [ ] ]
        ifNotNil: [ self pendingErrors at: aDescription label put: messageOrNil ].
    self showStatus: (messageOrNil
        ifNil: [
            self pendingErrors
                ifEmpty: [ '' ]
                ifNotEmpty: [ :errors | '⚠ ' , errors size printString , ' saisie(s) refusée(s)' ] ]
        ifNotNil: [ '⚠ ' , aDescription label , ' : saisie refusée — survolez le champ' ])
]

{ #category : 'dossiers' }
AXPLFormApp >> dossiersDirectory [
    "💾 Où sont rangés les dossiers ; modifiable (tests : système de
    fichiers en mémoire)."
    ^ dossiersDirectory ifNil: [ FileLocator imageDirectory asFileReference / 'axpl-dossiers' ]
]

{ #category : 'dossiers' }
AXPLFormApp >> dossiersDirectory: aFileReference [
    dossiersDirectory := aFileReference asFileReference
]

{ #category : 'dossiers' }
AXPLFormApp >> currentDossierName [
    ^ currentDossierName
]

{ #category : 'dossiers' }
AXPLFormApp >> dossierNames [
    "Noms des dossiers enregistrés, triés."
    self dossiersDirectory exists ifFalse: [ ^ #() ].
    ^ ((self dossiersDirectory files select: [ :f | f extension = 'ston' ])
        collect: [ :f | f basenameWithoutExtension ]) asSortedCollection asArray
]

{ #category : 'dossiers' }
AXPLFormApp >> dossierFileNamed: aName [
    "Un nom simple, jamais un chemin : le dossier reste dans dossiersDirectory."
    | name |
    name := aName trimBoth.
    (name isEmpty or: [ name includesAny: '/\:' ]) ifTrue: [
        Error signal: 'Nom de dossier invalide : « ' , aName , ' » (pas de / \ : ni nom vide).' ].
    ^ self dossiersDirectory / (name , '.ston')
]

{ #category : 'dossiers' }
AXPLFormApp >> saveDossierAs: aName [
    "💾 Écrit le dossier courant et s'en souvient comme dossier ouvert."
    | file |
    file := framework saveTo: (self dossierFileNamed: aName).
    currentDossierName := file basenameWithoutExtension.
    ^ file
]

{ #category : 'dossiers' }
AXPLFormApp >> openDossier: aName [
    "💾 Remplace l'objet et le formulaire par ceux du dossier ; le niveau
    choisi est conservé et le formulaire redessiné."
    | loaded |
    loaded := AXPLFramework loadFrom: (self dossierFileNamed: aName).
    framework := loaded.
    targetObject := loaded targetObject.
    currentDossierName := aName trimBoth.
    levelDropList selectedItem
        ifNil: [ self showStatus: 'Dossier « ' , currentDossierName , ' » ouvert — choisissez un niveau.' ]
        ifNotNil: [ self updateInterface ]
]

{ #category : 'dossiers' }
AXPLFormApp >> runSaveDossierAs [
    | name |
    name := UIManager default
        request: 'Enregistrer le dossier sous le nom :'
        initialAnswer: (currentDossierName ifNil: [ targetObject class name asString ]).
    (name isNil or: [ name trimBoth isEmpty ]) ifTrue: [ ^ self ].
    ((self dossierNames includes: name trimBoth) and: [ name trimBoth ~= currentDossierName ])
        ifTrue: [
            (UIManager default confirm: 'Le dossier « ' , name trimBoth , ' » existe déjà. Le remplacer ?')
                ifFalse: [ ^ self ] ].
    self writeDossierNamed: name trimBoth
]

{ #category : 'dossiers' }
AXPLFormApp >> writeDossierNamed: aName [
    | file |
    file := [ self saveDossierAs: aName ]
        on: Error
        do: [ :err | ^ self inform: 'Enregistrement impossible : ' , err messageText ].
    self refreshWindowTitle.
    self inform: 'Enregistré : toutes les valeurs sont valides.' , String cr , file fullName
]

{ #category : 'dossiers' }
AXPLFormApp >> runOpenDossier [
    | names index |
    names := self dossierNames.
    names ifEmpty: [
        ^ self inform: 'Aucun dossier enregistré dans :' , String cr , self dossiersDirectory fullName ].
    index := UIManager default chooseFrom: names title: 'Ouvrir un dossier'.
    (index isNil or: [ index = 0 ]) ifTrue: [ ^ self ].
    [ self openDossier: (names at: index) ]
        on: Error
        do: [ :err | ^ self inform: 'Ouverture impossible : ' , err messageText ].
    self inform: 'Dossier « ' , (names at: index) , ' » ouvert.'
]

{ #category : 'commands' }
AXPLFormApp class >> buildCommandsGroupWith: anAXPLFormApp forRoot: rootCommandGroup [
	"Objectif 3 (S. Ducasse) : « créer des commandes avec les descriptions
	et créer des menus avec les commandes (Spec fait déjà cela) ». Les
	commandes sont des CmCommand (Commander2) ; Spec en fait la barre de
	menus. Le groupe Champs est généré depuis les descriptions affichées."
	rootCommandGroup register: (self buildMenuBarGroupWith: anAXPLFormApp)
]

{ #category : 'commands' }
AXPLFormApp class >> buildFieldsGroupWith: anAXPLFormApp [
	"Un sous-menu par champ affiché, rempli par les commandes que
	AXPLFieldCommand génère pour sa description."
	| group |
	group := (CmCommandGroup named: 'Champs') asSpecGroup.
	group description: 'Commandes générées depuis les descriptions des champs affichés.'.
	anAXPLFormApp displayedFields do: [ :description |
		group register: (self buildFieldGroupFor: description with: anAXPLFormApp) ].
	"Sans niveau, aucun champ : une entrée grisée l'explique. Un menu
	vide ferait planter Pharo à l'ouverture (SubscriptOutOfBounds)."
	group entries ifEmpty: [ group register: AXPLNoFieldCommand forSpec ].
	^ group
]

{ #category : 'commands' }
AXPLFormApp class >> buildFieldGroupFor: aDescription with: anAXPLFormApp [
	"Les commandes d'UN champ, générées depuis sa description : le même
	groupe sert au menu Champs et au clic droit sur le champ. Les
	commandes Ψ n'y sont qu'au niveau le plus privilégié."
	| group |
	group := (CmCommandGroup named: aDescription label) asSpecGroup.
	((AXPLFieldCommand commandsFor: aDescription)
		select: [ :command | anAXPLFormApp shows: command class ])
		do: [ :command | group register: command asSpecCommand ].
	^ group
]

{ #category : 'commands' }
AXPLFormApp class >> section: aName with: aCollectionOfCommandClasses [
	"Une partie d'un menu : Spec la sépare des autres par un trait."
	| group |
	group := (CmCommandGroup named: aName) asSpecGroup.
	group beDisplayedAsGroup.
	aCollectionOfCommandClasses do: [ :each | group register: each forSpec ].
	^ group
]

{ #category : 'commands' }
AXPLFormApp class >> buildFileGroupWith: anAXPLFormApp [
	^ (CmCommandGroup named: 'Fichier') asSpecGroup
		register: (self section: 'Dossier' with: { AXPLOpenDossierCommand. AXPLSaveCommand. AXPLSaveAsCommand });
		register: (self section: 'Effacer' with: { AXPLResetCommand });
		register: (self section: 'Fenêtre' with: { AXPLCloseCommand });
		yourself
]

{ #category : 'commands' }
AXPLFormApp class >> buildHelpGroupWith: anAXPLFormApp [
	^ (CmCommandGroup named: 'Aide') asSpecGroup
		register: AXPLGuideCommand forSpec;
		register: AXPLAboutCommand forSpec;
		yourself
]

{ #category : 'commands' }
AXPLFormApp class >> buildPsiGroupWith: anAXPLFormApp [
	^ (CmCommandGroup named: 'Ψ') asSpecGroup
		register: (self section: 'Créer' with: { AXPLPsiCreateFieldCommand });
		register: (self section: 'Historique' with: { AXPLPsiUndoCommand. AXPLTraceCommand });
		yourself
]

{ #category : 'commands' }
AXPLFormApp class >> buildMenuBarGroupWith: anAXPLFormApp [
	"Fichier, Champs, Ψ (niveau le plus privilégié seulement), Aide.
	beDisplayedAsGroup : sinon Spec affiche ce groupe comme UN menu
	« Menu » contenant les autres (constaté par la CI)."
	| group |
	group := (CmCommandGroup named: 'Menu') asSpecGroup.
	group beDisplayedAsGroup.
	group register: (self buildFileGroupWith: anAXPLFormApp).
	group register: (self buildFieldsGroupWith: anAXPLFormApp).
	anAXPLFormApp isPsiAvailable ifTrue: [
		group register: (self buildPsiGroupWith: anAXPLFormApp) ].
	group register: (self buildHelpGroupWith: anAXPLFormApp).
	^ group
]

{ #category : 'commands' }
AXPLFormApp >> withThisContext: aCommandOrGroup [
	"Donne la fenêtre comme contexte à toutes les commandes du groupe
	(ce que Spec fait pour rootCommandsGroup)."
	^ SpRecursiveContextSetter visit: aCommandOrGroup toSetContext: self
]

{ #category : 'commands' }
AXPLFormApp >> commandNamed: aName [
	"La commande de ce nom dans les menus, où qu'elle soit (un menu peut
	être fait de parties séparées par un trait), ou nil."
	| search |
	search := nil.
	search := [ :group |
		group entries do: [ :each |
			each name = aName ifTrue: [ ^ each ].
			(each respondsTo: #entries) ifTrue: [ search value: each ] ] ].
	search value: self menuCommands.
	^ nil
]

{ #category : 'commands' }
AXPLFormApp >> menuCommands [
	"Le groupe « Menu » : les commandes de la barre de menus."
	^ self rootCommandsGroup / 'Menu'
]

{ #category : 'commands' }
AXPLFormApp >> fieldActionsFor: aDescription [
	"Les commandes du champ, pour son clic droit et ses raccourcis."
	^ self withThisContext: (self class buildFieldGroupFor: aDescription with: self)
]

{ #category : 'commands' }
AXPLFormApp >> installFieldActions: aCollectionOfDescriptions [
	"Spec construit le menu du clic droit et les raccourcis de chaque champ
	avec ses commandes (actions:) : sur le label et sur le champ de saisie.
	Un LabelMorph ne réagit pas seul au clic droit, d'où l'écoute du
	bouton ; le menu est ouvert par openWithSpecAtPointer, car le chemin
	générique de Spec (showContextMenu) plante pour un label dans Pharo 13
	(MenuMorph ne comprend pas #open) — constaté sur une vraie fenêtre."
	aCollectionOfDescriptions do: [ :description |
		(formPresenter labelFor: description label) ifNotNil: [ :label |
			label actions: (self fieldActionsFor: description).
			label eventHandler whenMouseDownDo: [ :event |
				event yellowButtonPressed ifTrue: [
					label actions asMenuPresenter openWithSpecAtPointer ] ] ].
		(formPresenter widgetFor: description label) ifNotNil: [ :widget |
			widget actions: (self fieldActionsFor: description) ] ]
]

{ #category : 'commands' }
AXPLFormApp >> fieldActionsAt: aLabel [
	"Le groupe de commandes du clic droit sur le champ de ce label (nil
	s'il n'est pas affiché)."
	formPresenter ifNil: [ ^ nil ].
	^ (formPresenter labelFor: aLabel) ifNotNil: [ :label | label actions ]
]

{ #category : 'commands' }
AXPLFormApp >> windowActionsGroup [
	"Les commandes Fichier, Ψ et Aide : Spec en installe les raccourcis clavier
	dans la fenêtre."
	^ self withThisContext: ((CmCommandGroup named: 'Fenêtre') asSpecGroup
		register: (self class buildFileGroupWith: self);
		register: (self class buildPsiGroupWith: self);
		register: (self class buildHelpGroupWith: self);
		yourself)
]

{ #category : 'testing' }
AXPLFormApp >> shows: aCommandClass [
	"Les commandes Ψ ne sont montrées qu'au niveau le plus privilégié :
	ailleurs elles sont cachées, pas grisées."
	^ aCommandClass isPsi not or: [ self isPsiAvailable ]
]

{ #category : 'commands' }
AXPLFormApp >> displayedFields [
	"Les descriptions des champs affichés dans le contexte courant."
	framework ifNil: [ ^ #() ].
	^ self currentContext
		ifNil: [ #() ]
		ifNotNil: [ :context | framework visibleFieldsIn: context ]
]

{ #category : 'testing' }
AXPLFormApp >> isPsiAvailable [
	"Ψ est réservé au niveau le plus privilégié."
	^ levelDropList selectedItem = AXPLFormBuilder mostPrivilegedLevel
]

{ #category : 'accessing' }
AXPLFormApp >> menuBar [
	"La barre de menus (SpMenuBarPresenter), construite depuis les commandes."
	^ menuBar
]

{ #category : 'commands' }
AXPLFormApp >> refreshMenuBar [
	"Les menus suivent le formulaire : ils sont reconstruits depuis les
	commandes à chaque changement (niveau, contexte, Ψ)."
	menuBar := (self rootCommandsGroup / 'Menu') asMenuBarPresenter.
	menuContainer layout: (SpBoxLayout newVertical
		add: menuBar;
		yourself)
]
