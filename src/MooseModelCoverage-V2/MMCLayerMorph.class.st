"
Draws the rectangles of an MMCLayerGeometry: thin outline, accented leaf regions, the emphasized entity opaque and the others dimmed (dimmedAlpha). A click on a region evaluates selectionAction with its entity; the tooltip describes the region (or the depth) under the mouse.
"
Class {
	#name : 'MMCLayerMorph',
	#superclass : 'Morph',
	#instVars : [
		'geometry',
		'emphasizedEntity',
		'dimmedAlpha',
		'selectionAction',
		'typeNameBlock'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'drawing' }
MMCLayerMorph >> accentOf: aRect [
	"The color of the frame of a leaf region."

	^ Color white alpha:
		  ((emphasizedEntity isNil or: [ aRect entity == emphasizedEntity ])
			   ifTrue: [ 0.9 ]
			   ifFalse: [ 0.4 ])
]

{ #category : 'events' }
MMCLayerMorph >> balloonText [
	"Describe the region (or the depth) under the mouse."

	| hand |
	geometry ifNil: [ ^ nil ].
	hand := self currentWorld ifNotNil: [ :world | world activeHand ].
	hand ifNil: [ ^ nil ].
	^ self tooltipAt: (self pointFromWorld: hand position)
]

{ #category : 'drawing' }
MMCLayerMorph >> colorOf: aRect [
	"The fill color of a region rectangle: dimmed when another entity is emphasized."

	^ (emphasizedEntity notNil and: [ aRect entity ~~ emphasizedEntity ])
		  ifTrue: [ aRect color alpha: self dimmedAlpha ]
		  ifFalse: [ aRect color ]
]

{ #category : 'accessing' }
MMCLayerMorph >> dimmedAlpha [

	^ dimmedAlpha ifNil: [ 0.25 ]
]

{ #category : 'accessing' }
MMCLayerMorph >> dimmedAlpha: aNumber [

	dimmedAlpha := aNumber
]

{ #category : 'drawing' }
MMCLayerMorph >> drawOn: aCanvas [

	| origin clip |
	geometry ifNil: [ ^ self ].
	origin := self topLeft.
	clip := aCanvas clipRect.
	geometry rectangles do: [ :each |
			| box |
			box := each bounds translateBy: origin.
			(box intersects: clip) ifTrue: [
					aCanvas fillRectangle: box color: (self colorOf: each).
					aCanvas frameRectangle: box color: (Color black alpha: 0.35).
					each isLeaf ifTrue: [
							aCanvas
								frameRectangle: (box insetBy: 1)
								width: 2
								color: (self accentOf: each) ] ] ].
	geometry heatRectangles do: [ :each |
			| box |
			box := each bounds translateBy: origin.
			(box intersects: clip) ifTrue: [
				aCanvas fillRectangle: box color: each color ] ]
]

{ #category : 'accessing' }
MMCLayerMorph >> emphasizedEntity [

	^ emphasizedEntity
]

{ #category : 'accessing' }
MMCLayerMorph >> emphasizedEntity: anEntity [

	emphasizedEntity == anEntity ifTrue: [ ^ self ].
	emphasizedEntity := anEntity.
	self changed
]

{ #category : 'accessing' }
MMCLayerMorph >> geometry [

	^ geometry
]

{ #category : 'accessing' }
MMCLayerMorph >> geometry: aGeometry [
	"Show aGeometry: the morph takes its size."

	geometry := aGeometry.
	self extent: (geometry
			 ifNil: [ 0 @ 0 ]
			 ifNotNil: [ :each | each totalWidth @ each totalHeight ]).
	self changed
]

{ #category : 'events' }
MMCLayerMorph >> handlesMouseDown: anEvent [

	^ true
]

{ #category : 'events' }
MMCLayerMorph >> localPointOf: aGlobalPoint [

	^ aGlobalPoint - self topLeft
]

{ #category : 'events' }
MMCLayerMorph >> mouseDown: anEvent [

	| rect |
	(geometry isNil or: [ selectionAction isNil ]) ifTrue: [ ^ self ].
	rect := geometry rectangleAt: (self localPointOf: anEvent position).
	(rect notNil and: [ rect entity notNil ]) ifTrue: [
		selectionAction value: rect entity ]
]

{ #category : 'events' }
MMCLayerMorph >> nameOfEntity: anEntity [

	anEntity ifNil: [ ^ '?' ].
	^ [ anEntity mooseName asString ]
		  on: Error
		  do: [ :error | anEntity printString ]
]

{ #category : 'accessing' }
MMCLayerMorph >> onSelect: aBlock [
	"aBlock is evaluated with the entity of the clicked region."

	selectionAction := aBlock
]

{ #category : 'events' }
MMCLayerMorph >> tooltipAt: aLocalPoint [
	"Answer the tooltip of the region under aLocalPoint (name, type, interval, characters, depth, leaf), of the heat band, or nil."

	| rect heat |
	geometry ifNil: [ ^ nil ].
	rect := geometry rectangleAt: aLocalPoint.
	rect ifNotNil: [ ^ self tooltipOf: rect ].
	heat := geometry heatRectangleAt: aLocalPoint.
	heat ifNotNil: [
			^ 'Depth ' , heat depth printString , ', lines '
			  , heat interval first printString , '-'
			  , heat interval last printString ].
	^ nil
]

{ #category : 'events' }
MMCLayerMorph >> tooltipOf: aRect [

	| entity |
	entity := aRect entity.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: (self nameOfEntity: entity);
				  nextPutAll: ' (';
				  nextPutAll: (self typeNameOfEntity: entity);
				  nextPut: $);
				  lf;
				  nextPutAll: 'Interval ';
				  print: aRect interval first;
				  nextPutAll: '-';
				  print: aRect interval last;
				  nextPutAll: ', ';
				  print: aRect characterCount;
				  nextPutAll: ' characters';
				  lf;
				  nextPutAll: 'Depth ';
				  print: aRect depth;
				  nextPutAll: ', leaf: ';
				  nextPutAll: (aRect isLeaf
						   ifTrue: [ 'yes' ]
						   ifFalse: [ 'no' ]) ]
]

{ #category : 'accessing' }
MMCLayerMorph >> typeNameBlock: aBlock [
	"aBlock answers the type name of an entity."

	typeNameBlock := aBlock
]

{ #category : 'events' }
MMCLayerMorph >> typeNameOfEntity: anEntity [

	anEntity ifNil: [ ^ '?' ].
	^ [
		  (typeNameBlock ifNil: [
			   [ :each | MMCTypeName ofClass: each class ] ]) value: anEntity ]
		  on: Error
		  do: [ :error | anEntity class name ]
]

{ #category : 'events' }
MMCLayerMorph >> wantsBalloon [

	^ true
]
