"
Vérifier les valeurs et enregistrer le dossier.
"
Class {
	#name : 'AXPLSaveCommand',
	#superclass : 'AXPLCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
AXPLSaveCommand class >> defaultIconName [
	^ #smallSave
]

{ #category : 'accessing' }
AXPLSaveCommand class >> defaultShortcutKey [
	"Ctrl+Maj+S (Cmd+Maj+S sur Mac) : Ctrl+S seul est pris par les champs
	de texte de Pharo (accepter la saisie)."
	^ $s meta shift
]

{ #category : 'testing' }
AXPLSaveCommand >> canBeExecuted [
	^ self app notNil and: [ self app levelDropList selectedItem notNil ]
]

{ #category : 'executing' }
AXPLSaveCommand >> execute [
	self app save
]

{ #category : 'initialization' }
AXPLSaveCommand >> initialize [
	super initialize.
	self
		name: 'Enregistrer';
		description: 'Vérifier les valeurs et enregistrer le dossier.'
]
