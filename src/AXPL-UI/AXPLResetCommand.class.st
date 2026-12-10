"
Tout effacer : nouvel objet, formulaire d'origine, écran neutre.
"
Class {
	#name : 'AXPLResetCommand',
	#superclass : 'AXPLCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
AXPLResetCommand class >> defaultIconName [
	^ #smallCancel
]

{ #category : 'testing' }
AXPLResetCommand >> canBeExecuted [
	^ self app notNil
]

{ #category : 'executing' }
AXPLResetCommand >> execute [
	"Action destructive : seulement dans le menu Dossier, avec confirmation."
	self app runReset
]

{ #category : 'initialization' }
AXPLResetCommand >> initialize [
	super initialize.
	self
		name: 'Réinitialiser…';
		description: 'Tout effacer : nouvel objet, formulaire d''origine, écran neutre.'
]
