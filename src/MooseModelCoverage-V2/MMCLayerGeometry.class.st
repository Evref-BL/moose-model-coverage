"
Pure geometry (no Morph, Spec or World) of the layered view of a file: one vertical band (column) per nesting row of an MMCLayerProfile, plus a heat band on the right showing the depth per line. The Y axis is aligned on the lines of the flat text: y = (first line - 1) * pixelsPerLine. Colors come from injected blocks (colorBlock: region row -> color; heatColorBlock: depth -> color).
"
Class {
	#name : 'MMCLayerGeometry',
	#superclass : 'Object',
	#instVars : [
		'profile',
		'lineOf',
		'lineCount',
		'lineHeight',
		'pixelsPerLine',
		'bandWidth',
		'colorBlock',
		'heatColorBlock',
		'rectangles',
		'heatRectangles',
		'bandCount'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLayerGeometry class >> for: aFileCoverage lineHeight: aLineHeight bandWidth: aBandWidth [

	^ self
		  profile: aFileCoverage layerProfile
		  lineCount: aFileCoverage lineCount
		  lineOf: [ :position | aFileCoverage lineOf: position ]
		  lineHeight: aLineHeight
		  bandWidth: aBandWidth
]

{ #category : 'instance creation' }
MMCLayerGeometry class >> profile: aProfile lineCount: anInteger lineOf: aBlock lineHeight: aLineHeight bandWidth: aBandWidth [
	"aBlock answers the 1-based line of a character position."

	^ self basicNew
		  setProfile: aProfile
		  lineCount: anInteger
		  lineOf: aBlock
		  lineHeight: aLineHeight
		  bandWidth: aBandWidth;
		  yourself
]

{ #category : 'accessing' }
MMCLayerGeometry >> bandCount [
	"Number of region bands (the heat band is not counted)."

	^ bandCount
]

{ #category : 'accessing' }
MMCLayerGeometry >> bandWidth [

	^ bandWidth
]

{ #category : 'initialization' }
MMCLayerGeometry >> colorBlock: aBlock [
	"aBlock answers the color of a region given the region and its 1-based row."

	self assert: rectangles isNil.
	colorBlock := aBlock
]

{ #category : 'private' }
MMCLayerGeometry >> computeHeatRectangles [

	| depths result line |
	depths := self lineDepths.
	result := OrderedCollection new.
	line := 1.
	[ line <= lineCount ] whileTrue: [
			| depth last |
			depth := depths at: line.
			last := line.
			[ last < lineCount and: [ (depths at: last + 1) = depth ] ]
				whileTrue: [ last := last + 1 ].
			depth > 0 ifTrue: [
					result add: (MMCLayerRect new
							 bounds: (Rectangle
									  origin: self heatBandLeft @ (line - 1 * pixelsPerLine)
									  extent: bandWidth @ (last - line + 1 * pixelsPerLine));
							 color: (heatColorBlock value: depth);
							 isLeaf: false;
							 interval: (line to: last);
							 depth: depth;
							 yourself) ].
			line := last + 1 ].
	^ result asArray
]

{ #category : 'private' }
MMCLayerGeometry >> computeRectangles [

	| result |
	result := OrderedCollection new.
	profile bandRows doWithIndex: [ :band :row |
			band do: [ :association |
					| first last region |
					region := association key.
					first := self lineOfPosition: association value first.
					last := (self lineOfPosition: association value last) max: first.
					result add: (MMCLayerRect new
							 bounds: (Rectangle
									  origin: row - 1 * bandWidth @ (first - 1 * pixelsPerLine)
									  extent: bandWidth @ (last - first + 1 * pixelsPerLine));
							 region: region;
							 entity: region entity;
							 color: (colorBlock value: region value: row);
							 isLeaf: (profile isLeaf: region);
							 row: row;
							 interval: association value;
							 depth: row;
							 yourself) ] ].
	^ result asArray
]

{ #category : 'initialization' }
MMCLayerGeometry >> fitHeight: aNumber [
	"Scale the vertical axis so that the whole file fits in aNumber pixels: pixelsPerLine is aNumber / lineCount, at least 1 and at most the line height. Must be sent before the rectangles are asked for."

	self assert: rectangles isNil.
	pixelsPerLine := (aNumber // lineCount max: 1) min: lineHeight
]

{ #category : 'accessing' }
MMCLayerGeometry >> heatBandLeft [

	^ bandCount * bandWidth
]

{ #category : 'initialization' }
MMCLayerGeometry >> heatColorBlock: aBlock [
	"aBlock answers the color of a depth."

	self assert: rectangles isNil.
	heatColorBlock := aBlock
]

{ #category : 'hit testing' }
MMCLayerGeometry >> heatRectangleAt: aPoint [
	"Answer the heat rectangle under aPoint, or nil."

	^ self heatRectangles
		  detect: [ :each | each containsPoint: aPoint ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MMCLayerGeometry >> heatRectangles [
	"The rectangles of the heat band: consecutive lines of the same depth (greatest depth of the characters of the line) are grouped. Lines without covered character have no rectangle."

	^ heatRectangles ifNil: [
		  heatRectangles := self computeHeatRectangles ]
]

{ #category : 'accessing' }
MMCLayerGeometry >> lineCount [

	^ lineCount
]

{ #category : 'private' }
MMCLayerGeometry >> lineDepths [
	"Answer an Array of the greatest depth of the characters of each line."

	| depths |
	depths := Array new: lineCount withAll: 0.
	profile segments do: [ :segment |
			| first last |
			first := self lineOfPosition: segment interval first.
			last := (self lineOfPosition: segment interval last) max: first.
			first to: last do: [ :line |
					segment depth > (depths at: line) ifTrue: [
						depths at: line put: segment depth ] ] ].
	^ depths
]

{ #category : 'private' }
MMCLayerGeometry >> lineOfPosition: aPosition [

	^ ((lineOf value: aPosition) ifNil: [ 1 ]) min: lineCount
]

{ #category : 'accessing' }
MMCLayerGeometry >> pixelsPerLine [

	^ pixelsPerLine
]

{ #category : 'accessing' }
MMCLayerGeometry >> profile [

	^ profile
]

{ #category : 'hit testing' }
MMCLayerGeometry >> rectangleAt: aPoint [
	"Answer the rectangle of the deepest region under aPoint (among equal rows, the one with the fewest characters), or nil."

	| best |
	best := nil.
	self rectangles do: [ :each |
			(each containsPoint: aPoint) ifTrue: [
					(best isNil or: [
							 each row > best row or: [
								 each row = best row and: [
									 each characterCount < best characterCount ] ] ]) ifTrue: [
						best := each ] ] ].
	^ best
]

{ #category : 'accessing' }
MMCLayerGeometry >> rectangles [
	"The rectangles of the regions, band by band, in increasing order of start."

	^ rectangles ifNil: [ rectangles := self computeRectangles ]
]

{ #category : 'hit testing' }
MMCLayerGeometry >> rectanglesOf: anEntity [
	"Answer the region rectangles whose entity is anEntity."

	^ self rectangles select: [ :each | each entity == anEntity ]
]

{ #category : 'hit testing' }
MMCLayerGeometry >> regionAt: aPoint [

	^ (self rectangleAt: aPoint) ifNotNil: [ :each | each region ]
]

{ #category : 'initialization' }
MMCLayerGeometry >> setProfile: aProfile lineCount: anInteger lineOf: aBlock lineHeight: aLineHeight bandWidth: aBandWidth [

	profile := aProfile.
	lineCount := anInteger max: 1.
	lineOf := aBlock.
	lineHeight := aLineHeight max: 1.
	pixelsPerLine := lineHeight.
	bandWidth := aBandWidth max: 1.
	colorBlock := [ :region :row | Color gray ].
	heatColorBlock := [ :depth | Color gray ].
	bandCount := aProfile bandRows size
]

{ #category : 'accessing' }
MMCLayerGeometry >> totalHeight [

	^ lineCount * pixelsPerLine
]

{ #category : 'accessing' }
MMCLayerGeometry >> totalWidth [
	"The region bands plus the heat band."

	^ bandCount + 1 * bandWidth
]
