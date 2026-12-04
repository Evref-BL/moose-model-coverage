"
The stretch of a frame in the band of its level (see MMCFlameSmoothing): the part of the band between the boundaries C_(k-1) and C_k from bounds top to bounds bottom. Not an isolated shape: its sides are pieces of the polylines shared with the neighbour bands. points: the left side from the top to the bottom, then the right side from the bottom to the top (leftCount is the size of the left side).
"
Class {
	#name : 'MMCFlameArea',
	#superclass : 'Object',
	#instVars : [
		'frame',
		'points',
		'leftCount',
		'firstLine',
		'lastLine',
		'bounds'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCFlameArea >> bounds [
	"The smallest rectangle containing the polygon."

	^ bounds
]

{ #category : 'testing' }
MMCFlameArea >> containsPoint: aPoint [
	"True when aPoint (local coordinates) is inside the polygon or on its border."

	| inside x y |
	x := aPoint x.
	y := aPoint y.
	((x between: bounds left and: bounds right) and: [
		 y between: bounds top and: bounds bottom ]) ifFalse: [ ^ false ].
	inside := false.
	1 to: points size do: [ :i |
			| a b |
			a := points at: i.
			b := points at: i \\ points size + 1.
			(self point: aPoint isOnSegmentFrom: a to: b) ifTrue: [ ^ true ].
			(a y > y ~= (b y > y) and: [
				 x < (b x - a x * (y - a y) / (b y - a y) + a x) ]) ifTrue: [
				inside := inside not ] ].
	^ inside
]

{ #category : 'accessing' }
MMCFlameArea >> firstLine [
	"First line of the frame (line of the diagram)."

	^ firstLine
]

{ #category : 'accessing' }
MMCFlameArea >> frame [

	^ frame
]

{ #category : 'accessing' }
MMCFlameArea >> frame: aFrame [

	frame := aFrame
]

{ #category : 'converting' }
MMCFlameArea >> insetPointsBy: anInteger [
	"The vertices with the edges brought closer by anInteger pixels: the left ones to the right, the right ones to the left, the top and bottom ones inside (the outline of a leaf)."

	| result last |
	result := Array new: points size.
	last := points size.
	points withIndexDo: [ :each :i |
			| dx dy |
			dx := i <= leftCount
				      ifTrue: [ anInteger ]
				      ifFalse: [ anInteger negated ].
			dy := 0.
			i = 1 ifTrue: [ dy := anInteger ].
			i = leftCount ifTrue: [ dy := anInteger negated ].
			i = (leftCount + 1) ifTrue: [ dy := anInteger negated ].
			i = last ifTrue: [ dy := anInteger ].
			result at: i put: each + (dx @ dy) ].
	^ result
]

{ #category : 'accessing' }
MMCFlameArea >> lastLine [

	^ lastLine
]

{ #category : 'accessing' }
MMCFlameArea >> leftCount [
	"Number of points of the left edge (the first ones of #points)."

	^ leftCount
]

{ #category : 'accessing' }
MMCFlameArea >> leftPoints [
	"The left edge from top to bottom."

	^ points first: leftCount
]

{ #category : 'testing' }
MMCFlameArea >> point: aPoint isOnSegmentFrom: a to: b [

	| cross |
	cross := b x - a x * (aPoint y - a y)
	         - (b y - a y * (aPoint x - a x)).
	cross = 0 ifFalse: [ ^ false ].
	^ (aPoint x between: (a x min: b x) and: (a x max: b x)) and: [
		  aPoint y between: (a y min: b y) and: (a y max: b y) ]
]

{ #category : 'accessing' }
MMCFlameArea >> points [
	"The vertices: the left edge from top to bottom, then the right edge from bottom to top."

	^ points
]

{ #category : 'accessing' }
MMCFlameArea >> points: aPointCollection leftCount: anInteger firstLine: aFirst lastLine: aLast [

	| xs ys |
	points := aPointCollection asArray.
	leftCount := anInteger.
	firstLine := aFirst.
	lastLine := aLast.
	xs := points collect: [ :each | each x ].
	ys := points collect: [ :each | each y ].
	bounds := xs min @ ys min corner: xs max @ ys max
]

{ #category : 'converting' }
MMCFlameArea >> pointsTranslatedBy: aPoint [
	"The vertices moved by aPoint (to the screen)."

	^ points collect: [ :each | each + aPoint ]
]

{ #category : 'accessing' }
MMCFlameArea >> rightPoints [
	"The right edge from top to bottom."

	^ (points allButFirst: leftCount) reversed
]
