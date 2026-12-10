"
Ψ : rendre ce champ obligatoire, ou facultatif s'il l'est déjà — la règle
beRequired de SimpleRene, que lisent la validation et le contexte
« Obligatoires seulement » (objectif 2). Le nom de la commande suit
l'état de la description ; elle n'existe pas pour une case à cocher, qui
a toujours une valeur.
"
Class {
	#name : 'AXPLToggleRequiredFieldCommand',
	#superclass : 'AXPLFieldCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'testing' }
AXPLToggleRequiredFieldCommand class >> appliesTo: aDescription [
	^ (aDescription isKindOf: SRBooleanDescription) not
]

{ #category : 'accessing' }
AXPLToggleRequiredFieldCommand class >> menuOrder [
	^ 35
]

{ #category : 'testing' }
AXPLToggleRequiredFieldCommand >> canBeExecuted [
	^ self isPsiAvailable
]

{ #category : 'executing' }
AXPLToggleRequiredFieldCommand >> execute [
	self app runPsiToggleRequired: self field label
]

{ #category : 'initialization' }
AXPLToggleRequiredFieldCommand >> initialize [
	super initialize.
	self
		name: 'Rendre obligatoire (Ψ)';
		description: 'Ψ : rendre ce champ obligatoire ou facultatif (annulable).'
]

{ #category : 'initialization' }
AXPLToggleRequiredFieldCommand >> setField: aDescription [
	super setField: aDescription.
	self name: (aDescription isRequired
		ifTrue: [ 'Rendre facultatif (Ψ)' ]
		ifFalse: [ 'Rendre obligatoire (Ψ)' ])
]
