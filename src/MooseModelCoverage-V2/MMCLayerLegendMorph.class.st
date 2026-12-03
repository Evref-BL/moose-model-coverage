"
Legend of the layered view: a swatch and a name per type present, then a swatch per depth of the heat band.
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

	| font swatch y textColor |
	font := StandardFonts buttonFont.
	swatch := self rowHeight - 6.
	textColor := Color gray.
	y := self top + 2.
	self typeEntries do: [ :each |
			aCanvas
				fillRectangle: (self left + 4 @ (y + 3) extent: swatch @ swatch)
				color: each value.
			aCanvas
				drawString: each key
				in: (self left + swatch + 10 @ y extent:
						 self width - swatch - 10 @ self rowHeight)
				font: font
				color: textColor.
			y := y + self rowHeight ].
	self depthEntries isEmpty ifTrue: [ ^ self ].
	aCanvas
		drawString: 'Depth'
		in: (self left + 4 @ y extent: 60 @ self rowHeight)
		font: font
		color: textColor.
	self depthEntries doWithIndex: [ :each :index |
			| box |
			box := self left + 50 + (index - 1 * (swatch + 14)) @ (y + 3)
				       extent: swatch + 10 @ swatch.
			aCanvas fillRectangle: box color: each value.
			aCanvas
				drawString: each key printString
				in: (box translateBy: 0 @ 0)
				font: font
				color: Color black ]
]

{ #category : 'accessing' }
MMCLayerLegendMorph >> requiredHeight [
	"One row per type and one for the depths."

	^ self typeEntries size + (self depthEntries isEmpty
		   ifTrue: [ 0 ]
		   ifFalse: [ 1 ]) * self rowHeight + 4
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

{ #category : 'accessing' }
MMCLayerLegendMorph >> typeEntries [

	^ typeEntries ifNil: [ #(  ) ]
]
