"
A rectangle of the layered view: a region of one nesting row (band) with its geometry, color, and leaf flag, or a heat rectangle (no region) standing for lines of constant depth. Pure data, no Morph dependency.
"
Class {
	#name : 'MMCLayerRect',
	#superclass : 'Object',
	#instVars : [
		'bounds',
		'region',
		'entity',
		'color',
		'isLeaf',
		'row',
		'interval',
		'depth'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCLayerRect >> bounds [

	^ bounds
]

{ #category : 'accessing' }
MMCLayerRect >> bounds: aRectangle [

	bounds := aRectangle
]

{ #category : 'accessing' }
MMCLayerRect >> characterCount [

	^ interval ifNil: [ 0 ] ifNotNil: [ :each | each size ]
]

{ #category : 'accessing' }
MMCLayerRect >> color [

	^ color
]

{ #category : 'accessing' }
MMCLayerRect >> color: aColor [

	color := aColor
]

{ #category : 'accessing' }
MMCLayerRect >> containsPoint: aPoint [

	^ bounds containsPoint: aPoint
]

{ #category : 'accessing' }
MMCLayerRect >> depth [
	"The number of regions covering the characters: row for a region, the constant depth of the lines for a heat rectangle."

	^ depth
]

{ #category : 'accessing' }
MMCLayerRect >> depth: anInteger [

	depth := anInteger
]

{ #category : 'accessing' }
MMCLayerRect >> entity [

	^ entity
]

{ #category : 'accessing' }
MMCLayerRect >> entity: anEntity [

	entity := anEntity
]

{ #category : 'accessing' }
MMCLayerRect >> interval [
	"The clamped character interval of the region (of the lines for a heat rectangle)."

	^ interval
]

{ #category : 'accessing' }
MMCLayerRect >> interval: anInterval [

	interval := anInterval
]

{ #category : 'accessing' }
MMCLayerRect >> isHeat [

	^ region isNil
]

{ #category : 'accessing' }
MMCLayerRect >> isLeaf [

	^ isLeaf == true
]

{ #category : 'accessing' }
MMCLayerRect >> isLeaf: aBoolean [

	isLeaf := aBoolean
]

{ #category : 'accessing' }
MMCLayerRect >> region [
	"The region, nil for a heat rectangle."

	^ region
]

{ #category : 'accessing' }
MMCLayerRect >> region: aRegion [

	region := aRegion
]

{ #category : 'accessing' }
MMCLayerRect >> row [
	"The 1-based nesting row (band) of the region, nil for a heat rectangle."

	^ row
]

{ #category : 'accessing' }
MMCLayerRect >> row: anInteger [

	row := anInteger
]
