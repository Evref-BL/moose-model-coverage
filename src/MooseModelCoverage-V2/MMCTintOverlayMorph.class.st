"
One transparent morph on the text area of the Layers tab that draws all the background tints of the source text (MMCLayerTintPlan) at once, only for the lines in the clipping rectangle of the draw. It replaces one Rubric segment morph per tint: thousands of morphs were slow to add, to remove (quadratic), to lay out again on each resize and to draw. The tints are read in a plan sorted by position (binary search); the rectangles follow the lines of the paragraph at each draw, so a wrap change or a font change needs no update. A tint is a translucent background; a fine one (covered by a leaf region) also gets a solid underline. The morph never takes the mouse (containsPoint: is false).
"
Class {
	#name : 'MMCTintOverlayMorph',
	#superclass : 'Morph',
	#instVars : [
		'tints',
		'colorBlock',
		'underlineBlock',
		'colors',
		'area',
		'spans',
		'spansLines'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'drawing' }
MMCTintOverlayMorph >> colorsOf: aTint [
	"The pair (background color, underline color or nil) of aTint, memoized by depth and fineness."

	^ colors
		  at: aTint depth * 2 + (aTint isFine
				   ifTrue: [ 1 ]
				   ifFalse: [ 0 ])
		  ifAbsentPut: [
				  (colorBlock value: aTint) -> (aTint isFine
					   ifTrue: [ underlineBlock value: aTint ]
					   ifFalse: [ nil ]) ]
]

{ #category : 'geometry' }
MMCTintOverlayMorph >> containsPoint: aPoint [
	"Transparent for the mouse: the text under the tints keeps its events."

	^ false
]

{ #category : 'initialization' }
MMCTintOverlayMorph >> delete [

	area ifNotNil: [ :each | each announcer unsubscribe: self ].
	area := nil.
	super delete
]

{ #category : 'drawing' }
MMCTintOverlayMorph >> drawOn: aCanvas [
	"The tints touching the clipping rectangle: only the lines in it are drawn (binary searches on the lines and on the tints)."

	| paragraph lines clip firstLine lastLine index |
	(area isNil or: [ tints isEmpty ]) ifTrue: [ ^ self ].
	paragraph := area paragraph.
	paragraph ifNil: [ ^ self ].
	lines := self linesOf: paragraph.
	lines isEmpty ifTrue: [ ^ self ].
	clip := aCanvas clipRect.
	firstLine := self firstLineBelow: clip top in: lines.
	firstLine > lines size ifTrue: [ ^ self ].
	lastLine := (self firstLineBelow: clip bottom + 1 in: lines) min:
		            lines size.
	index := self firstTintEndingAt: (lines at: firstLine) first.
	[
		index <= tints size and: [
			(tints at: index) interval first <= (lines at: lastLine) last ] ]
		whileTrue: [
				| tint pair |
				tint := tints at: index.
				pair := self colorsOf: tint.
				(self
					 rectanglesOf: tint
					 paragraph: paragraph
					 lines: lines
					 from: firstLine
					 to: lastLine) do: [ :each |
						aCanvas fillRectangle: each color: pair key.
						pair value ifNotNil: [ :underline |
								aCanvas
									fillRectangle:
									(each left @ (each bottom - 1) corner:
										 each right @ (each bottom + 1))
									color: underline ] ].
				index := index + 1 ]
]

{ #category : 'private' }
MMCTintOverlayMorph >> firstLineBelow: aNumber in: aLines [
	"Index of the first line whose bottom is not above aNumber (binary search), the number of lines + 1 when none."

	| low high middle |
	low := 1.
	high := aLines size + 1.
	[ low < high ] whileTrue: [
			middle := low + high // 2.
			(aLines at: middle) bottom < aNumber
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'private' }
MMCTintOverlayMorph >> firstTintEndingAt: aPosition [
	"Index of the first tint ending at aPosition or after (binary search), the number of tints + 1 when none."

	| low high middle |
	low := 1.
	high := tints size + 1.
	[ low < high ] whileTrue: [
			middle := low + high // 2.
			(tints at: middle) interval last < aPosition
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'geometry' }
MMCTintOverlayMorph >> fitToArea [
	"Same bounds as the text area."

	area ifNil: [ ^ self ].
	self bounds = area bounds ifFalse: [ self bounds: area bounds ]
]

{ #category : 'initialization' }
MMCTintOverlayMorph >> initialize [

	super initialize.
	tints := #(  ).
	colors := Dictionary new.
	self
		color: Color transparent;
		borderWidth: 0
]

{ #category : 'private' }
MMCTintOverlayMorph >> linesOf: aParagraph [
	"The lines of the paragraph and the spans (first position of each) kept while the lines are the same."

	| lines |
	lines := aParagraph lines.
	(spansLines == lines and: [ spans lineCount = lines size ]) ifFalse: [
			spansLines := lines.
			spans := MMCLineSpans
				         firstPositions:
				         (lines collect: [ :each | each first ]) asArray
				         size: area text size ].
	^ lines
]

{ #category : 'geometry' }
MMCTintOverlayMorph >> noteNewOwner: aMorph [
	"Follow the extent of the text area (the tints are drawn in its coordinates)."

	super noteNewOwner: aMorph.
	area ifNotNil: [ :previous | previous announcer unsubscribe: self ].
	area := (aMorph isKindOf: RubAbstractTextArea)
		        ifTrue: [ aMorph ]
		        ifFalse: [ nil ].
	area ifNil: [ ^ self ].
	area announcer when: RubExtentChanged send: #fitToArea to: self.
	self fitToArea
]

{ #category : 'geometry' }
MMCTintOverlayMorph >> rectanglesInWorldOf: aTint [
	"The rectangles of aTint (see #rectanglesOf:) in the coordinates of the world (the text area is scrolled in a transforming morph): the first one is at the top of the first line of the tint, as the rectangles of the flame diagram."

	^ (self rectanglesOf: aTint) collect: [ :each |
			  (self localPointToGlobal: each topLeft) corner:
				  (self localPointToGlobal: each bottomRight) ]
]

{ #category : 'geometry' }
MMCTintOverlayMorph >> rectanglesOf: aTint [
	"All the rectangles (area coordinates) of aTint, one per line it covers; empty while the text is not laid out."

	| paragraph lines |
	area ifNil: [ ^ #(  ) ].
	paragraph := area paragraph.
	lines := paragraph ifNotNil: [ self linesOf: paragraph ].
	(lines isNil or: [ lines isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ self
		  rectanglesOf: aTint
		  paragraph: paragraph
		  lines: lines
		  from: 1
		  to: lines size
]

{ #category : 'geometry' }
MMCTintOverlayMorph >> rectanglesOf: aTint paragraph: aParagraph lines: aLines from: aFirstLine to: aLastLine [
	"The rectangles (area coordinates), one per line, covered by aTint on the lines aFirstLine to aLastLine (indices of lines): from the first character of the tint to the end of its line, whole lines, up to the character after the last one. Lines where nothing is covered give no rectangle."

	| first end tintFirstLine tintLastLine result |
	first := aTint interval first.
	end := aTint interval last + 1.
	tintFirstLine := spans lineOfPosition: first.
	tintLastLine := (spans lineOfPosition: end) max: tintFirstLine.
	result := OrderedCollection new.
	(tintFirstLine max: aFirstLine) to: (tintLastLine min: aLastLine) do: [
			:index |
			| line left right |
			line := aLines at: index.
			left := index = tintFirstLine
				        ifTrue: [ (aParagraph characterBlockForIndex: first) left ]
				        ifFalse: [ line left ].
			right := index = tintLastLine
				         ifTrue: [ (aParagraph characterBlockForIndex: end) left ]
				         ifFalse: [ line left + line actualWidth ].
			right > left ifTrue: [
				result add: (left @ line top corner: right @ line bottom) ] ].
	^ result
]

{ #category : 'accessing' }
MMCTintOverlayMorph >> tints [
	"The tints (MMCLayerTint, sorted by position, not overlapping) drawn."

	^ tints
]

{ #category : 'accessing' }
MMCTintOverlayMorph >> tints: anArray colors: aColorBlock underlines: anUnderlineBlock [
	"Draw anArray of MMCLayerTint (sorted by position). aColorBlock answers the translucent color of the background of a tint, anUnderlineBlock the color of the underline of a fine one. The colors are memoized by depth and fineness."

	tints := anArray.
	colorBlock := aColorBlock.
	underlineBlock := anUnderlineBlock.
	colors := Dictionary new.
	self changed
]
