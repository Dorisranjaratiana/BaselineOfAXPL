"
Objectif 3 (S. Ducasse) : les actions de la fenêtre AXΨL sont des
commandes Commander2 (CmCommand), dont Spec construit les menus
(AXPLFormApp class >> buildCommandsGroupWith:forRoot:). Le contexte d'une
commande est la fenêtre AXPLFormApp.

	AXPLCommand                      abstrait
	 ├─ AXPLOpenDossierCommand, AXPLSaveCommand, AXPLResetCommand     (menu Dossier)
	 ├─ AXPLPsiCreateFieldCommand, AXPLPsiUndoCommand, AXPLTraceCommand (menu Ψ)
	 └─ AXPLFieldCommand              abstrait : générées depuis une description
	     ├─ AXPLExplainFieldCommand          Pourquoi ce champ ?
	     ├─ AXPLRelabelFieldCommand          Renommer… (Ψ)
	     ├─ AXPLChangeLevelFieldCommand      Changer le niveau… (Ψ)
	     ├─ AXPLToggleRequiredFieldCommand   Rendre obligatoire / facultatif (Ψ)   sauf case à cocher
	     ├─ AXPLEditOptionsFieldCommand      Modifier les options… (Ψ)             champs à choix
	     ├─ AXPLEditExplanationFieldCommand  Modifier l'explication… (Ψ)
	     └─ AXPLRemoveFieldCommand           Supprimer (Ψ)

Les mêmes commandes servent partout, et c'est Spec qui fabrique chaque
endroit où on les trouve :
  - la barre de menus Dossier / Champs / Ψ (asMenuBarPresenter) ;
  - le menu du clic droit sur un champ (actions: du label et du champ de
    saisie) ;
  - les boutons de la fenêtre (asButtonPresenter) et le menu du bouton Ψ
    (asMenuPresenter) ;
  - les raccourcis clavier (defaultShortcutKey, installés par actions:).
"
Class {
	#name : 'AXPLCommand',
	#superclass : 'CmCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
AXPLCommand class >> defaultShortcutKey [
	"Le raccourci clavier de la commande (nil : aucun). Spec l'affiche dans
	les menus et l'installe dans la fenêtre."
	^ nil
]

{ #category : 'accessing' }
AXPLCommand class >> defaultIconName [
	"L'icône de la commande (nil : aucune), montrée par les menus et les
	boutons que Spec construit."
	^ nil
]

{ #category : 'testing' }
AXPLCommand class >> isAbstract [
	^ self == AXPLCommand
]

{ #category : 'accessing' }
AXPLCommand >> app [
	"La fenêtre AXPLFormApp sur laquelle agit la commande."
	^ self context
]

{ #category : 'converting' }
AXPLCommand >> asSpecCommand [
	"La commande telle que Spec l'utilise, avec son raccourci clavier."
	| specCommand |
	specCommand := super asSpecCommand.
	self class defaultShortcutKey ifNotNil: [ :key | specCommand shortcutKey: key ].
	self class defaultIconName ifNotNil: [ :icon | specCommand iconName: icon ].
	^ specCommand
]

{ #category : 'testing' }
AXPLCommand >> isPsiAvailable [
	^ self app notNil and: [ self app isPsiAvailable ]
]

{ #category : 'accessing' }
AXPLCommand class >> defaultToolbarLabel [
	"Le texte court affiché sous l'icône dans la barre d'outils (nil : le
	nom de la commande)."
	^ nil
]

{ #category : 'testing' }
AXPLCommand class >> isPsi [
	"Une commande Ψ (réflexivité) n'est montrée qu'au niveau le plus
	privilégié : ailleurs elle est cachée — pas seulement grisée — dans
	les menus, la barre d'outils et le clic droit."
	^ false
]
