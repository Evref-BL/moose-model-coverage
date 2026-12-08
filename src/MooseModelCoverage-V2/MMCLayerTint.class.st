"
A run of characters of the source text with the same coverage depth (0: not covered), shown with one background tint in the Layers tab. isFine: the characters are covered by a leaf region. entity: the entity of the finest region, nil when not covered. The interval is inclusive and 1-based.
"
Class {
	#name : 'MMCLayerTint',
	#superclass : 'Object',
	#instVars : [
		'interval',
		'depth',
		'isFine',
		'entity'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLayerTint class >> interval: anInterval depth: anInteger isFine: aBoolean entity: anEntity [

	^ self new
		  setInterval: anInterval
		  depth: anInteger
		  isFine: aBoolean
		  entity: anEntity
]

{ #category : 'accessing' }
MMCLayerTint >> characterCount [

	^ interval size
]

{ #category : 'accessing' }
MMCLayerTint >> depth [

	^ depth
]

{ #category : 'accessing' }
MMCLayerTint >> entity [

	^ entity
]

{ #category : 'accessing' }
MMCLayerTint >> interval [

	^ interval
]

{ #category : 'accessing' }
MMCLayerTint >> isCovered [

	^ depth > 0
]

{ #category : 'accessing' }
MMCLayerTint >> isFine [

	^ isFine
]

{ #category : 'accessing' }
MMCLayerTint >> printOn: aStream [

	aStream
		nextPutAll: 'Tint ';
		print: interval first;
		nextPut: $-;
		print: interval last;
		nextPutAll: ' depth ';
		print: depth;
		nextPutAll: (isFine
				 ifTrue: [ ' fine' ]
				 ifFalse: [ '' ])
]

{ #category : 'accessing' }
MMCLayerTint >> setInterval: anInterval depth: anInteger isFine: aBoolean entity: anEntity [

	interval := anInterval.
	depth := anInteger.
	isFine := aBoolean.
	entity := anEntity
]
