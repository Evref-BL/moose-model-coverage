"
The legend of the layers: the colors of the types (flowed in rows) and of the depths.
"
Class {
	#name : 'MMCLayerLegendMorph',
	#superclass : 'Morph',
	#instVars : [
		'typeEntries',
		'depthEntries'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCLayerLegendMorph >> defaultColor [

	^ Color transparent
]

{ #category : 'accessing' }
MMCLayerLegendMorph >> depthEntries [

	^ depthEntries ifNil: [ #(  ) ]
]

{ #category : 'drawing' }
MMCLayerLegendMorph >> drawOn: aCanvas [
	| font swatch y textColor positions |
	font := StandardFonts buttonFont.
	swatch := self swatchSize.
	textColor := Color gray.
	positions := self typePositions.
	aCanvas clipBy: self bounds during: [ :clipped |
		self typeEntries with: positions do: [ :each :offset |
			| origin |
			origin := self topLeft + offset.
			clipped
				fillRectangle: (origin + (0 @ 3) extent: swatch @ swatch)
				color: each value.
			clipped
				drawString: each key
				in: (origin + (swatch + 6 @ 0) extent: (self entryWidthOf: each key) @ self rowHeight)
				font: font
				color: textColor ].
		self depthEntries isEmpty ifTrue: [ ^ self ].
		y := self top + (positions isEmpty
			      ifTrue: [ 2 ]
			      ifFalse: [ positions last y + self rowHeight + 2 ]).
		clipped
			drawString: 'Depth'
			in: (self left + 4 @ y extent: 60 @ self rowHeight)
			font: font
			color: textColor.
		self depthEntries doWithIndex: [ :each :index |
			| box |
			box := self left + 50 + (index - 1 * (swatch + 14)) @ (y + 3) extent: swatch + 10 @ swatch.
			clipped fillRectangle: box color: each value.
			clipped
				drawString: each key printString
				in: box
				font: font
				color: Color black ] ]
]

{ #category : 'layout' }
MMCLayerLegendMorph >> entryWidthOf: aString [
	^ self swatchSize + 10 + (StandardFonts buttonFont widthOfString: aString) + 16
]

{ #category : 'layout' }
MMCLayerLegendMorph >> flowWidth [
	"Width (in pixels) the type entries are flowed in, left to right then top to bottom: a legend of many types stays short and leaves the room to the source text."

	^ MMCFontMetrics scaled: 520
]

{ #category : 'accessing' }
MMCLayerLegendMorph >> requiredHeight [
	"One row per line of flowed types and one for the depths."

	| lastY |
	lastY := self typePositions isEmpty
		         ifTrue: [ -2 ]
		         ifFalse: [ self typePositions last y ].
	^ lastY + 2 + (self typeEntries isEmpty ifTrue: [ 0 ] ifFalse: [ self rowHeight ])
	  + (self depthEntries isEmpty ifTrue: [ 0 ] ifFalse: [ self rowHeight ]) + 2
]

{ #category : 'accessing' }
MMCLayerLegendMorph >> rowHeight [
	^ MMCFontMetrics lineHeight
]

{ #category : 'accessing' }
MMCLayerLegendMorph >> showTypes: typeAssociations depths: depthAssociations [
	"typeAssociations: type name -> color; depthAssociations: depth -> color."

	typeEntries := typeAssociations.
	depthEntries := depthAssociations.
	self height: self requiredHeight.
	self changed
]

{ #category : 'layout' }
MMCLayerLegendMorph >> swatchSize [
	^ self rowHeight - 6
]

{ #category : 'accessing' }
MMCLayerLegendMorph >> typeEntries [

	^ typeEntries ifNil: [ #(  ) ]
]

{ #category : 'layout' }
MMCLayerLegendMorph >> typePositions [
	"Answer the top left corner, relative to the morph, of the entry of each type: entries are flowed left to right and wrapped at flowWidth."

	| x y |
	x := 4.
	y := 2.
	^ self typeEntries collect: [ :each |
		  | width |
		  width := self entryWidthOf: each key.
		  (x > 4 and: [ x + width > self flowWidth ]) ifTrue: [
			  x := 4.
			  y := y + self rowHeight ].
		  (x @ y) in: [ :point |
			  x := x + width.
			  point ] ]
]
