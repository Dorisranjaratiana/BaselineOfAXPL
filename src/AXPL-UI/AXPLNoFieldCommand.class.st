"
Entrée grisée du menu Champs tant qu'aucun niveau n'est choisi : elle
explique pourquoi le menu est vide (et évite un menu sans entrée, que
Pharo ne sait pas ouvrir).
"
Class {
	#name : 'AXPLNoFieldCommand',
	#superclass : 'AXPLCommand',
	#category : 'AXPL-UI-Commands',
	#package : 'AXPL-UI',
	#tag : 'Commands'
}

{ #category : 'testing' }
AXPLNoFieldCommand >> canBeExecuted [
	^ false
]

{ #category : 'executing' }
AXPLNoFieldCommand >> execute [
	"Jamais exécutée : l'entrée est toujours grisée."
]

{ #category : 'initialization' }
AXPLNoFieldCommand >> initialize [
	super initialize.
	self
		name: 'Aucun champ — choisissez d''abord un niveau';
		description: 'Choisissez un niveau dans la liste en haut à droite pour afficher les champs.'
]
