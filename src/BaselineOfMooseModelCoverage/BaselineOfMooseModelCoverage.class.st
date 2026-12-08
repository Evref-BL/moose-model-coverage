Class {
	#name : 'BaselineOfMooseModelCoverage',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMooseModelCoverage',
	#package : 'BaselineOfMooseModelCoverage'
}

{ #category : 'baselines' }
BaselineOfMooseModelCoverage >> baseline: spec [
	"donne l'ensemble des package requis pour la baseline (à inclure dans l'archive définis par Iceberg)"
	<baseline>
	spec for: #common do: [ 
		self defineDependencies: spec.
		self definePackages: spec.
		self defineGroups: spec ]
]

{ #category : 'baselines' }
BaselineOfMooseModelCoverage >> defineDependencies: spec [
	"donne les ref vers le projet qui se trouve sur un depot distance.
	Si Moose est deja charge dans l'image, on utilise la version actuelle et on ne declare pas la dependance : sinon Metacello tente de recharger Moose et ses dependances (ex. Ghost), incompatibles avec Pharo 13, et se bloque."

	self isMooseLoaded ifTrue: [ ^ self ].
	spec
		baseline: 'Moose'
		with: [
		spec repository: 'github://moosetechnology/Moose:development/src' ]
]

{ #category : 'baselines' }
BaselineOfMooseModelCoverage >> defineGroups: spec [
	"default : le code (V1, V2, Compare et Compare-UI) ; Tests : les tests correspondants ; all : tout."

	spec
		group: 'default'
		with: #( 'MooseModelCoverage' 'MooseModelCoverage-V2'
			   'MooseModelCoverage-Compare' 'MooseModelCoverage-Compare-UI' );
		group: 'Tests'
		with: #( 'MooseModelCoverage-Tests' 'MooseModelCoverage-V2-Tests'
			   'MooseModelCoverage-Compare-Tests'
			   'MooseModelCoverage-Compare-UI-Tests' );
		group: 'all' with: #( 'default' 'Tests' )
]

{ #category : 'baselines' }
BaselineOfMooseModelCoverage >> definePackage: aPackageName on: spec [
	"declare un package de code ; il requiert 'Moose' seulement si Moose n'est pas deja charge dans l'image."

	self isMooseLoaded
		ifTrue: [ spec package: aPackageName ]
		ifFalse: [
		spec package: aPackageName with: [ spec requires: #( 'Moose' ) ] ]
]

{ #category : 'baselines' }
BaselineOfMooseModelCoverage >> definePackages: spec [
	"mentionne l'ensemble des packages requis (V1, V2, Compare et Compare-UI du code, avec leurs tests).
	MooseModelCoverage et MooseModelCoverage-V2 ne requierent 'Moose' que si Moose n'est pas deja charge (voir defineDependencies:).
	Les packages de tests dependent du package teste, pas de Moose directement.
	MooseModelCoverage-Compare (comparaison de deux modeles) reutilise les classes publiques de V2 : il en depend (et recupere Moose par transitivite).
	MooseModelCoverage-Compare-UI (presentation pure de la comparaison, sans Spec) depend de Compare."

	self definePackage: 'MooseModelCoverage' on: spec.
	self definePackage: 'MooseModelCoverage-V2' on: spec.
	spec
		package: 'MooseModelCoverage-Compare'
		with: [ spec requires: #( 'MooseModelCoverage-V2' ) ].
	spec
		package: 'MooseModelCoverage-Compare-UI'
		with: [ spec requires: #( 'MooseModelCoverage-Compare' ) ].
	spec
		package: 'MooseModelCoverage-Tests'
		with: [ spec requires: #( 'MooseModelCoverage' ) ].
	spec
		package: 'MooseModelCoverage-V2-Tests'
		with: [ spec requires: #( 'MooseModelCoverage-V2' ) ].
	spec package: 'MooseModelCoverage-Compare-Tests' with: [
			spec requires:
				#( 'MooseModelCoverage-Compare' 'MooseModelCoverage-V2-Tests' ) ].
	spec package: 'MooseModelCoverage-Compare-UI-Tests' with: [
			spec requires:
				#( 'MooseModelCoverage-Compare-UI' 'MooseModelCoverage-Compare-Tests' ) ]
]

{ #category : 'testing' }
BaselineOfMooseModelCoverage >> isMooseLoaded [
	"Indique si Moose est deja charge dans l'image.
	On teste la presence de la classe MooseModel (noyau de Moose) plutot qu'un package ou une baseline : c'est ce dont MooseModelCoverage a reellement besoin, et ca ne depend pas de la maniere dont Moose a ete charge.
	Cette methode est evaluee au chargement de la baseline (dans baseline:), donc l'etat de l'image est celui du moment du chargement."

	^ self class environment includesKey: #MooseModel
]
