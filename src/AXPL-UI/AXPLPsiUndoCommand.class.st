"
Ψ : défaire la dernière intercession.
"
Class {
	#name : 'AXPLPsiUndoCommand',
	#superclass : 'AXPLCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
AXPLPsiUndoCommand class >> defaultIconName [
	^ #smallUndo
]

{ #category : 'accessing' }
AXPLPsiUndoCommand class >> defaultShortcutKey [
	"Ctrl+Maj+U (Cmd+Maj+U sur Mac), « annUler » : Ctrl+Z et Ctrl+Maj+Z
	restent l'annulation et le rétablissement de la frappe dans un champ."
	^ $u meta shift
]

{ #category : 'testing' }
AXPLPsiUndoCommand >> canBeExecuted [
	^ self isPsiAvailable and: [ self app psiEngine canUndo ]
]

{ #category : 'executing' }
AXPLPsiUndoCommand >> execute [
	self app runPsiUndo
]

{ #category : 'initialization' }
AXPLPsiUndoCommand >> initialize [
	super initialize.
	self
		name: 'Annuler la dernière modification Ψ';
		description: 'Ψ : défaire la dernière intercession.'
]

{ #category : 'accessing' }
AXPLPsiUndoCommand class >> defaultToolbarLabel [
	^ 'Annuler Ψ'
]

{ #category : 'testing' }
AXPLPsiUndoCommand class >> isPsi [
	^ true
]
