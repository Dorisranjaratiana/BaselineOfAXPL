"
Commande générée depuis une description (objectif 3 : « créer des
commandes avec les descriptions ») : commandsFor: crée, pour un champ,
une instance de chaque sous-classe concrète qui s'applique à cette
description (appliesTo:). Les commandes dépendent donc de la
description : « Modifier les options… » n'existe que pour un champ à
choix, « Rendre obligatoire / facultatif » suit l'état du champ et
n'existe pas pour une case à cocher. Ajouter une commande = ajouter une
sous-classe ; les menus, les clics droits et les raccourcis la montrent
aussitôt.
"
Class {
	#name : 'AXPLFieldCommand',
	#superclass : 'AXPLCommand',
	#instVars : [
		'field'
	],
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'instance creation' }
AXPLFieldCommand class >> commandsFor: aDescription [
	"Une commande de chaque sorte pour ce champ, dans l'ordre du menu."
	^ ((self allSubclasses select: [ :each | each isAbstract not and: [ each appliesTo: aDescription ] ])
		asSortedCollection: [ :a :b | a menuOrder <= b menuOrder ])
			asArray collect: [ :each | each on: aDescription ]
]

{ #category : 'testing' }
AXPLFieldCommand class >> appliesTo: aDescription [
	"Cette sorte de commande a-t-elle un sens pour ce champ ? Par défaut,
	oui : les sous-classes restreignent selon la description."
	^ true
]

{ #category : 'testing' }
AXPLFieldCommand class >> isAbstract [
	^ self == AXPLFieldCommand
]

{ #category : 'accessing' }
AXPLFieldCommand class >> menuOrder [
	^ 100
]

{ #category : 'instance creation' }
AXPLFieldCommand class >> on: aDescription [
	^ self new setField: aDescription
]

{ #category : 'accessing' }
AXPLFieldCommand >> field [
	"La description SimpleRene du champ visé."
	^ field
]

{ #category : 'initialization' }
AXPLFieldCommand >> setField: aDescription [
	field := aDescription
]

{ #category : 'testing' }
AXPLFieldCommand class >> isPsi [
	"Les commandes d'un champ modifient sa description par Ψ, sauf
	« Pourquoi ce champ ? » (AXPLExplainFieldCommand)."
	^ true
]
