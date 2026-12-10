"
Ψ : ajouter un champ au formulaire pendant l'exécution.
"
Class {
	#name : 'AXPLPsiCreateFieldCommand',
	#superclass : 'AXPLCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
AXPLPsiCreateFieldCommand class >> defaultIconName [
	^ #add
]

{ #category : 'accessing' }
AXPLPsiCreateFieldCommand class >> defaultShortcutKey [
	"Ctrl+Maj+N (Cmd+Maj+N sur Mac)"
	^ $n meta shift
]

{ #category : 'testing' }
AXPLPsiCreateFieldCommand >> canBeExecuted [
	^ self isPsiAvailable
]

{ #category : 'executing' }
AXPLPsiCreateFieldCommand >> execute [
	self app runPsiCreateField
]

{ #category : 'initialization' }
AXPLPsiCreateFieldCommand >> initialize [
	super initialize.
	self
		name: 'Créer un champ…';
		description: 'Ψ : ajouter un champ au formulaire pendant l''exécution.'
]

{ #category : 'accessing' }
AXPLPsiCreateFieldCommand class >> defaultToolbarLabel [
	^ 'Nouveau champ'
]

{ #category : 'testing' }
AXPLPsiCreateFieldCommand class >> isPsi [
	^ true
]
