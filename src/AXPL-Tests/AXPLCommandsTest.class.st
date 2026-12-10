"
Tests de l'objectif 3 (S. Ducasse) : des commandes Commander2 générées
depuis les descriptions, et la barre de menus que Spec construit avec
elles dans la fenêtre AXPLFormApp. Aucun dialogue n'est ouvert : on
vérifie quelles commandes existent, quand elles sont exécutables, et ce
qu'elles produisent.
"
Class {
	#name : 'AXPLCommandsTest',
	#superclass : 'TestCase',
	#instVars : [
		'client',
		'app'
	],
	#category : 'AXPL-Tests',
	#package : 'AXPL-Tests'
}

{ #category : 'running' }
AXPLCommandsTest >> setUp [
	super setUp.
	client := ClientHopital new.
	app := AXPLFormApp new.
	app targetObject: client
]

{ #category : 'private' }
AXPLCommandsTest >> menu [
	^ app rootCommandsGroup / 'Menu'
]

{ #category : 'private' }
AXPLCommandsTest >> namesIn: aCommandGroup [
	^ (aCommandGroup entries collect: [ :each | each name ]) asArray
]

{ #category : 'tests' }
AXPLCommandsTest >> testDesCommandesGenereesPourChaqueDescription [
	"« créer des commandes avec les descriptions »"
	| nom commands |
	nom := app psiEngine readDescription: 'Nom'.
	commands := AXPLFieldCommand commandsFor: nom.
	self
		assert: (commands collect: [ :each | each class ]) asArray
		equals: { AXPLExplainFieldCommand. AXPLRelabelFieldCommand. AXPLChangeLevelFieldCommand.
			AXPLToggleRequiredFieldCommand. AXPLEditExplanationFieldCommand. AXPLRemoveFieldCommand }.
	self assert: (commands allSatisfy: [ :each | each field == nom ]).
	self assert: (commands allSatisfy: [ :each | each isKindOf: CmCommand ]).
]

{ #category : 'tests' }
AXPLCommandsTest >> testLaBarreDeMenusEstConstruiteParSpecDepuisLesCommandes [
	"« et créer des menus avec les commandes (Spec fait déjà cela) »"
	app levelDropList selectItem: #expert.
	self assert: (self namesIn: self menu) equals: #( 'Dossier' 'Champs' 'Ψ' ).
	self assert: (app menuBar isKindOf: SpMenuBarPresenter).
	self
		assert: (app menuBar menuGroups first menuItems collect: [ :each | each name ]) asArray
		equals: #( 'Dossier' 'Champs' 'Ψ' ).
]

{ #category : 'tests' }
AXPLCommandsTest >> testLeMenuChampsSuitLesChampsAffiches [
	"Un sous-menu par champ affiché : il suit le niveau et le contexte."
	#( #simple #expert ) do: [ :lvl |
		app levelDropList selectItem: lvl.
		self
			assert: (self namesIn: self menu / 'Champs')
			equals: (((AXPLFramework for: client) visibleFieldsAt: lvl) collect: [ :d | d label ]) asArray ].
	self
		assert: (self namesIn: self menu / 'Champs' / 'Nom')
		equals: #( 'Pourquoi ce champ ?' 'Renommer… (Ψ)' 'Changer le niveau… (Ψ)'
			'Rendre facultatif (Ψ)' 'Modifier l''explication… (Ψ)' 'Supprimer (Ψ)' ).
]

{ #category : 'tests' }
AXPLCommandsTest >> testLesCommandesPsiSeulementAuNiveauLePlusPrivilegie [
	"Hors du niveau le plus privilégié, les commandes Ψ sont cachées (pas
	seulement grisées) : plus de menu Ψ, et seul « Pourquoi ce champ ? »
	reste dans le menu de chaque champ."
	#( #simple #base ) do: [ :lvl |
		app levelDropList selectItem: lvl.
		self assert: (self namesIn: self menu) equals: #( 'Dossier' 'Champs' ).
		self assert: (self namesIn: self menu / 'Champs' / 'Nom') equals: #( 'Pourquoi ce champ ?' ).
		self assert: (self menu / 'Champs' / 'Nom' / 'Pourquoi ce champ ?') canBeExecuted ].
	app levelDropList selectItem: #expert.
	self assert: (self namesIn: self menu) equals: #( 'Dossier' 'Champs' 'Ψ' ).
	self assert: (self menu / 'Champs' / 'Nom' / 'Supprimer (Ψ)') canBeExecuted.
	self assert: (self menu / 'Ψ' / 'Créer un champ…') canBeExecuted
]

{ #category : 'tests' }
AXPLCommandsTest >> testAnnulerPsiExecutableSeulementSIlYAQuelqueChoseAAnnuler [
	app levelDropList selectItem: #expert.
	self deny: (self menu / 'Ψ' / 'Annuler la dernière modification Ψ') canBeExecuted.
	app psiEngine createField: 'Note interne' type: SRStringDescription level: #simple.
	app updateInterface.
	self assert: (self menu / 'Ψ' / 'Annuler la dernière modification Ψ') canBeExecuted.
	self assert: ((self namesIn: self menu / 'Champs') includes: 'Note interne').
]

{ #category : 'tests' }
AXPLCommandsTest >> testPourquoiCeChamp [
	| command text |
	app levelDropList selectItem: #simple.
	command := self menu / 'Champs' / 'Nom' / 'Pourquoi ce champ ?'.
	text := command innerCommand explanationText.
	self assert: (text includesSubstring: 'champ obligatoire').
	self assert: (text includesSubstring: 'Visible à partir du niveau Simple').
	self assert: (text includesSubstring: 'déclaré').
	self assert: (text includesSubstring: ((app psiEngine readDescription: 'Nom') commentFor: #simple)).
]

{ #category : 'tests' }
AXPLCommandsTest >> testReinitialiserParLaCommande [
	"Réinitialiser demande confirmation : sans accord, rien ne change."
	app levelDropList selectItem: #base.
	[ (self menu / 'Dossier' / 'Réinitialiser') execute ] valueSupplyingAnswer: false.
	self assert: app levelDropList selectedItem equals: #base.
	[ (self menu / 'Dossier' / 'Réinitialiser') execute ] valueSupplyingAnswer: true.
	self assert: app levelDropList selectedItem isNil.
	self assert: app formPresenter isNil
]

{ #category : 'tests' }
AXPLCommandsTest >> testLeContexteDesCommandesEstLaFenetre [
	app levelDropList selectItem: #expert.
	self assert: (self menu / 'Dossier' / 'Enregistrer') context identicalTo: app.
	self assert: (self menu / 'Champs' / 'Nom' / 'Supprimer (Ψ)') context identicalTo: app.
]

{ #category : 'private' }
AXPLCommandsTest >> commandNamesFor: aLabel [
	^ ((AXPLFieldCommand commandsFor: (app psiEngine readDescription: aLabel))
		collect: [ :each | each name ]) asArray
]

{ #category : 'tests - description' }
AXPLCommandsTest >> testLesCommandesDependentDeLaDescription [
	"Point 4 : les commandes générées dépendent de la description du champ."
	"Un champ à choix a « Modifier les options… » ; un texte ne l'a pas."
	self assert: ((self commandNamesFor: 'Sexe') includes: 'Modifier les options… (Ψ)').
	self deny: ((self commandNamesFor: 'Nom') includes: 'Modifier les options… (Ψ)').
	"Obligatoire ou facultatif : le nom suit l'état de la description."
	self assert: ((self commandNamesFor: 'Nom') includes: 'Rendre facultatif (Ψ)').
	self assert: ((self commandNamesFor: 'Allergies') includes: 'Rendre obligatoire (Ψ)').
	"Une case à cocher a toujours une valeur : pas de commande obligatoire."
	self deny: ((self commandNamesFor: 'Urgent') anySatisfy: [ :each | each beginsWith: 'Rendre' ]).
	"Les commandes communes restent pour tous."
	#( 'Nom' 'Sexe' 'Urgent' 'Date d''Admission' ) do: [ :label |
		self assert: ((self commandNamesFor: label) includes: 'Pourquoi ce champ ?') ]
]

{ #category : 'tests - description' }
AXPLCommandsTest >> testRendreObligatoireParPsi [
	| engine |
	engine := app psiEngine.
	engine setRequired: true ofDescription: 'Allergies'.
	self assert: (engine readDescription: 'Allergies') isRequired.
	self assert: ((app framework visibleFieldsIn: (AXPLContext level: #expert) & AXPLContext requiredOnly)
		anySatisfy: [ :d | d label = 'Allergies' ]).
	self assert: engine lastUndoableChange equals: 'Obligatoire : Allergies'.
	"Déjà dans cet état : rien de plus n'est tracé."
	engine setRequired: true ofDescription: 'Allergies'.
	self assert: engine changes size equals: 1.
	engine undoLast.
	self deny: (engine readDescription: 'Allergies') isRequired.
	"La commande du menu porte le nouveau nom une fois le champ obligatoire."
	engine setRequired: false ofDescription: 'Nom'.
	self assert: ((self commandNamesFor: 'Nom') includes: 'Rendre obligatoire (Ψ)')
]

{ #category : 'tests - description' }
AXPLCommandsTest >> testModifierLesOptionsParPsi [
	| engine |
	engine := app psiEngine.
	engine setOptions: #( 'F' 'M' ) ofDescription: 'Sexe'.
	self assert: (engine readDescription: 'Sexe') options asArray equals: #( 'F' 'M' ).
	self should: [ engine setOptions: #( 'A' ) ofDescription: 'Nom' ] raise: Error.
	self should: [ engine setOptions: #() ofDescription: 'Sexe' ] raise: Error.
	engine undoLast.
	self assert: (engine readDescription: 'Sexe') options asArray equals: #( 'Masculin' 'Féminin' 'Autre' )
]

{ #category : 'tests - description' }
AXPLCommandsTest >> testObligatoireEtOptionsRejouesDepuisUneSauvegarde [
	| autre |
	app psiEngine setRequired: true ofDescription: 'Allergies'.
	app psiEngine setOptions: #( 'F' 'M' ) ofDescription: 'Sexe'.
	autre := AXPLFramework for: ClientHopital new.
	autre psiEngine replayChanges: app psiEngine changes.
	self assert: (autre psiEngine readDescription: 'Allergies') isRequired.
	self assert: (autre psiEngine readDescription: 'Sexe') options asArray equals: #( 'F' 'M' ).
	self assert: autre psiEngine canUndo
]

{ #category : 'tests - clic droit' }
AXPLCommandsTest >> testClicDroitSurChaqueChampAvecSesCommandes [
	"Point 1 : Spec construit le menu du clic droit de chaque champ avec
	les commandes générées depuis sa description (actions:)."
	| actions |
	app levelDropList selectItem: #expert.
	app framework visibleFieldsIn: app currentContext.
	(app framework visibleFieldsIn: app currentContext) do: [ :description |
		actions := app fieldActionsAt: description label.
		self assert: actions notNil.
		self
			assert: (self namesIn: actions)
			equals: (self commandNamesFor: description label).
		self assert: ((app formPresenter widgetFor: description label) actions) notNil ].
	self
		assert: ((app fieldActionsAt: 'Nom') / 'Supprimer (Ψ)') context
		identicalTo: app.
	self assert: ((app fieldActionsAt: 'Nom') / 'Supprimer (Ψ)') canBeExecuted.
	"Le menu du clic droit est bien un menu Spec construit depuis ces commandes."
	self assert: ((app fieldActionsAt: 'Nom') asMenuPresenter isKindOf: SpMenuPresenter)
]

{ #category : 'tests - clic droit' }
AXPLCommandsTest >> testClicDroitSuitLeNiveau [
	app levelDropList selectItem: #simple.
	self assert: (self namesIn: (app fieldActionsAt: 'Nom')) equals: #( 'Pourquoi ce champ ?' ).
	self assert: ((app fieldActionsAt: 'Nom') / 'Pourquoi ce champ ?') canBeExecuted.
	self assert: (app fieldActionsAt: 'Allergies') isNil.
	app levelDropList selectItem: #expert.
	self assert: ((app fieldActionsAt: 'Nom') / 'Supprimer (Ψ)') canBeExecuted
]

{ #category : 'tests - un seul chemin' }
AXPLCommandsTest >> testLesBoutonsSontConstruitsDepuisLesCommandes [
	"Point 2 : les boutons passent par les commandes (asButtonPresenter) ;
	il n'y a plus de chemin codé à la main. Les boutons Ψ sont cachés hors
	du niveau le plus privilégié."
	app levelDropList selectItem: #simple.
	self assert: (app toolBarButtonNamed: 'Trace Ψ') isNil.
	self assert: (app toolBarButtonNamed: 'Créer un champ…') isNil.
	self assert: (app toolBarButtonNamed: 'Enregistrer') isEnabled.
	app levelDropList selectItem: #expert.
	self assert: (app toolBarButtonNamed: 'Trace Ψ') isEnabled.
	self assert: (app toolBarButtonNamed: 'Créer un champ…') isEnabled.
	"Rien à annuler : grisé (momentanément impossible), pas caché."
	self deny: (app toolBarButtonNamed: 'Annuler la dernière modification Ψ') isEnabled.
	self deny: (AXPLFormApp includesSelector: #runPsiMenu).
	self deny: (AXPLFormApp includesSelector: #runPsiSelectFieldThenDo:)
]

{ #category : 'tests - un seul chemin' }
AXPLCommandsTest >> testLaBarreDOutilsSuitLeNiveau [
	"La barre ne reprend que les commandes fréquentes, icône et texte :
	Ouvrir, Enregistrer ; en Expert s'ajoute le groupe Ψ. Réinitialiser
	n'est que dans le menu Dossier. Le niveau se choisit à droite de la
	barre, et le titre de la fenêtre l'indique."
	#( #simple #base ) do: [ :lvl |
		app levelDropList selectItem: lvl.
		self
			assert: (app toolBarButtons collect: [ :each | each label ])
			equals: #( 'Ouvrir' 'Enregistrer' ).
		self assert: (app windowTitle endsWith: '· ' , lvl asString capitalized) ].
	app levelDropList selectItem: #expert.
	self
		assert: (app toolBarButtons collect: [ :each | each label ])
		equals: #( 'Ouvrir' 'Enregistrer' 'Nouveau champ' 'Annuler Ψ' 'Trace Ψ' ).
	self
		assert: (app toolBarButtons collect: [ :each | each help ])
		equals: #( 'Ouvrir… (Shift+Ctrl+O)' 'Enregistrer (Shift+Ctrl+S)'
			'Créer un champ… (Shift+Ctrl+N)' 'Annuler la dernière modification Ψ (Shift+Ctrl+U)'
			'Trace Ψ (Shift+Ctrl+T)' ).
	app toolBarButtons do: [ :each | self assert: each icon notNil ].
	self assert: (app levelDropList display value: #expert) equals: 'Niveau : Expert'.
	self assert: (self namesIn: self menu / 'Dossier') equals: #( 'Ouvrir…' 'Enregistrer' 'Réinitialiser' ).
	self assert: (app bodyContainer layout presenters allSatisfy: [ :each | (each isKindOf: SpButtonPresenter) not ])
]

{ #category : 'tests - raccourcis' }
AXPLCommandsTest >> testRaccourcisClavierDesCommandes [
	"Point 3 : chaque commande principale a un raccourci, que Spec montre
	dans les menus et installe dans la fenêtre (actions:)."
	| keys |
	app levelDropList selectItem: #expert.
	self assert: (self menu / 'Dossier' / 'Ouvrir…') shortcutKey equals: $o meta shift.
	self assert: (self menu / 'Dossier' / 'Enregistrer') shortcutKey equals: $s meta shift.
	self assert: (self menu / 'Ψ' / 'Créer un champ…') shortcutKey equals: $n meta shift.
	self assert: (self menu / 'Ψ' / 'Annuler la dernière modification Ψ') shortcutKey equals: $u meta shift.
	self assert: (self menu / 'Ψ' / 'Trace Ψ') shortcutKey equals: $t meta shift.
	self assert: ((app fieldActionsAt: 'Nom') / 'Pourquoi ce champ ?') shortcutKey equals: $p meta shift.
	keys := app windowActionsGroup asKMCategory allEntries keymaps collect: [ :each | each shortcut ].
	#( $o $s $n $u $t ) do: [ :char | self assert: (keys includes: char meta shift) ].
	"Deux commandes n'ont jamais le même raccourci."
	self assert: keys asSet size equals: keys size.
	"Aucun ne prend un raccourci des champs de texte de Pharo (copier,
	refaire la frappe, accepter…) : il ne marcherait pas dans un champ."
	(KMRepository default categories
		detect: [ :each | each name = #RubTextEditor ]
		ifNone: [ nil ]) ifNotNil: [ :textCategory |
			| textKeys |
			textKeys := textCategory allEntries keymaps collect: [ :each | each shortcut ].
			keys do: [ :key | self deny: (textKeys includes: key) ] ]
]

{ #category : 'tests - raccourcis' }
AXPLCommandsTest >> testLesRaccourcisSontInstallesDansLaFenetre [
	"La fenêtre ouverte porte les raccourcis des commandes Dossier et Ψ."
	| window keys |
	window := app open.
	[ keys := window adapter widget kmDispatcher directKeymaps allEntries keymaps
		collect: [ :each | each shortcut ].
	  #( $o $s $n $u $t ) do: [ :char | self assert: (keys includes: char meta shift) ] ]
		ensure: [ window close ]
]

