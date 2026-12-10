"
Ouvrir un dossier enregistré (valeurs et modifications Ψ).
"
Class {
	#name : 'AXPLOpenDossierCommand',
	#superclass : 'AXPLCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
AXPLOpenDossierCommand class >> defaultIconName [
	^ #open
]

{ #category : 'accessing' }
AXPLOpenDossierCommand class >> defaultShortcutKey [
	"Ctrl+Maj+O (Cmd+Maj+O sur Mac) : Ctrl+O seul est déjà pris par
	Pharo (Ctrl+O puis W ouvre le Playground…)."
	^ $o meta shift
]

{ #category : 'testing' }
AXPLOpenDossierCommand >> canBeExecuted [
	^ self app notNil
]

{ #category : 'executing' }
AXPLOpenDossierCommand >> execute [
	self app runOpenDossier
]

{ #category : 'initialization' }
AXPLOpenDossierCommand >> initialize [
	super initialize.
	self
		name: 'Ouvrir…';
		description: 'Ouvrir un dossier enregistré (valeurs et modifications Ψ).'
]

{ #category : 'accessing' }
AXPLOpenDossierCommand class >> defaultToolbarLabel [
	^ 'Ouvrir'
]
