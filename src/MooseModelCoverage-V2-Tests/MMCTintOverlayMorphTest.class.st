"
Tests of MMCTintOverlayMorph without any window: the text area is a fixed pitch stub (MMCStubTextArea: 10 characters of 8 pixels per line, lines of 10 pixels), the canvas one that records the rectangles filled (MMCRecordingCanvas), or a real FormCanvas on a Form. Pure logic (no World): can run in CI.
"
Class {
	#name : 'MMCTintOverlayMorphTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCTintOverlayMorphTest >> oneTintPerLineOn: anArea [
	"For each line, a tint of its 5 first characters (depth 1)."
	^ (1 to: anArea lineCount) collect: [ :line |
		  | first |
		  first := line - 1 * 10 + 1.
		  self tintFrom: first to: first + 4 depth: 1 fine: false ]
]

{ #category : 'helpers' }
MMCTintOverlayMorphTest >> overlayOn: anArea tints: someTints [
	"An overlay on anArea (set as noteNewOwner: would do for a Rubric text area), background red for the depths over 0, blue for the others, green underline for the fine tints."
	| overlay |
	overlay := MMCTintOverlayMorph new.
	overlay instVarNamed: 'area' put: anArea.
	overlay
		tints: someTints
		colors: [ :tint | tint depth > 0 ifTrue: [ Color red ] ifFalse: [ Color blue ] ]
		underlines: [ :tint | Color green ].
	^ overlay
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testAFineTintHasASolidUnderlineOfTwoPixelsAtTheBottomOfItsRectangles [
	| area overlay canvas |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 3 to: 5 depth: 2 fine: true }.
	canvas := MMCRecordingCanvas clipRect: (0 @ 0 corner: 80 @ 200).
	overlay drawOn: canvas.
	self assert: canvas fills size equals: 2.
	self assert: canvas fills first key equals: (16 @ 0 corner: 40 @ 10).
	self assert: canvas fills first value equals: Color red.
	self assert: canvas fills second key equals: (16 @ 9 corner: 40 @ 11).
	self assert: canvas fills second value equals: Color green
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testATintEndingAtTheEndOfALineHasNoRectangleOnTheNextLine [
	| area overlay |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 1 to: 10 depth: 1 fine: false }.
	self
		assert: (overlay rectanglesOf: overlay tints first) asArray
		equals: { (0 @ 0 corner: 80 @ 10) }
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testATintOfWholeLinesHasOneRectanglePerLine [
	| area overlay |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 11 to: 30 depth: 1 fine: false }.
	self
		assert: (overlay rectanglesOf: overlay tints first) asArray
		equals: {
				(0 @ 10 corner: 80 @ 20).
				(0 @ 20 corner: 80 @ 30) }
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testColorsAreComputedOncePerDepthAndFineness [
	| area overlay canvas calls |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	calls := 0.
	overlay := MMCTintOverlayMorph new.
	overlay instVarNamed: 'area' put: area.
	overlay
		tints: (self oneTintPerLineOn: area)
		colors: [ :tint |
			calls := calls + 1.
			Color red ]
		underlines: [ :tint | Color green ].
	canvas := MMCRecordingCanvas clipRect: (0 @ 0 corner: 80 @ 200).
	overlay drawOn: canvas.
	overlay drawOn: canvas.
	self assert: canvas fills size equals: 40.
	self assert: calls equals: 1
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testDrawingAHugeTextOnlyVisitsTheVisibleLines [
	"100000 lines and as many tints: a clip of 5 lines draws a few rectangles, in far less time than a pass over all the tints would take (binary searches)."
	| area overlay canvas elapsed |
	area := MMCStubTextArea lines: 100000 charactersPerLine: 10.
	overlay := self overlayOn: area tints: (self oneTintPerLineOn: area).
	canvas := MMCRecordingCanvas clipRect: (0 @ 500000 corner: 80 @ 500050).
	elapsed := [ overlay drawOn: canvas ] timeToRun.
	self assert: canvas fills size <= 8.
	self assert: canvas fills notEmpty.
	canvas := MMCRecordingCanvas clipRect: (0 @ 999990 corner: 80 @ 1000000).
	elapsed := elapsed + [ overlay drawOn: canvas ] timeToRun.
	self assert: canvas fills size <= 4.
	self assert: canvas fills notEmpty.
	self assert: elapsed < (Duration seconds: 2)
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testDrawingOnARealFormHonoursTheClip [
	"The tint of every line is only painted in the clipping rectangle of the canvas."
	| area overlay form canvas |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: (self oneTintPerLineOn: area).
	form := Form extent: 80 @ 200 depth: 32.
	form fillWhite.
	canvas := FormCanvas on: form.
	canvas clipBy: (0 @ 50 corner: 80 @ 80) during: [ :clipped | overlay drawOn: clipped ].
	self assert: (form colorAt: 10 @ 55) equals: Color red.
	self assert: (form colorAt: 10 @ 75) equals: Color red.
	self assert: (form colorAt: 10 @ 45) equals: Color white.
	self assert: (form colorAt: 10 @ 85) equals: Color white
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testDrawingOnARealFormPaintsTheTintOnlyUnderItsCharacters [
	| area overlay form canvas |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 3 to: 5 depth: 1 fine: false }.
	form := Form extent: 80 @ 200 depth: 32.
	form fillWhite.
	canvas := FormCanvas on: form.
	overlay drawOn: canvas.
	self assert: (form colorAt: 20 @ 5) equals: Color red.
	self assert: (form colorAt: 36 @ 5) equals: Color red.
	self assert: (form colorAt: 10 @ 5) equals: Color white.
	self assert: (form colorAt: 44 @ 5) equals: Color white.
	self assert: (form colorAt: 20 @ 15) equals: Color white
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testDrawingOnlyVisitsTheLinesInTheClip [
	"A tint on each of the 20 lines; the clip shows the lines 6 to 8 (a line at the border may be drawn too, never farther)."
	| area overlay canvas tops |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: (self oneTintPerLineOn: area).
	canvas := MMCRecordingCanvas clipRect: (0 @ 50 corner: 80 @ 80).
	overlay drawOn: canvas.
	tops := canvas fills collect: [ :each | each key top ].
	self assert: (tops includesAll: #( 50 60 70 )).
	self assert: tops size <= 5.
	self assert: (tops allSatisfy: [ :each | each between: 40 and: 80 ]).
	self assert: (canvas fills allSatisfy: [ :each | each value = Color red ])
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testDrawingOutsideOfTheTextDrawsNothing [
	| area overlay canvas |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: (self oneTintPerLineOn: area).
	canvas := MMCRecordingCanvas clipRect: (0 @ 500 corner: 80 @ 600).
	overlay drawOn: canvas.
	self assert: canvas fills isEmpty
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testDrawingWithoutTextAreaOrWithoutTintsDrawsNothing [
	| canvas overlay |
	canvas := MMCRecordingCanvas clipRect: (0 @ 0 corner: 80 @ 200).
	MMCTintOverlayMorph new drawOn: canvas.
	overlay := self overlayOn: (MMCStubTextArea lines: 20 charactersPerLine: 10) tints: #(  ).
	overlay drawOn: canvas.
	self assert: canvas fills isEmpty
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testRectanglesAreEmptyWhileThereIsNoTextArea [
	| overlay |
	overlay := MMCTintOverlayMorph new.
	self assert: (overlay rectanglesOf: (self tintFrom: 1 to: 5 depth: 1 fine: false)) isEmpty.
	self assert: overlay tints isEmpty
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testRectanglesInWorldFollowTheRectanglesOfTheTextArea [
	"Outside of a transforming morph, the coordinates of the world are the ones of the text area; the first rectangle is at the top of the first line of the tint."
	| area overlay tint |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	tint := self tintFrom: 25 to: 36 depth: 1 fine: false.
	overlay := self overlayOn: area tints: { tint }.
	self
		assert: (overlay rectanglesInWorldOf: tint)
		equals: (overlay rectanglesOf: tint).
	self assert: (overlay rectanglesInWorldOf: tint) first top equals: 20.
	self assert: (overlay rectanglesInWorldOf: tint) size equals: 2
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testRectanglesOfATintOfOneLineStartAtItsFirstCharacterAndEndAfterItsLast [
	| area overlay |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 3 to: 5 depth: 1 fine: false }.
	self
		assert: (overlay rectanglesOf: overlay tints first) asArray
		equals: { (16 @ 0 corner: 40 @ 10) }
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testRectanglesOfATintOverSeveralLinesAreOnePerLine [
	"From the character 8 (line 1) to the character 25 (line 3): the end of the first line, the whole second one, the beginning of the third."
	| area overlay |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 8 to: 25 depth: 1 fine: false }.
	self
		assert: (overlay rectanglesOf: overlay tints first) asArray
		equals: {
				(56 @ 0 corner: 80 @ 10).
				(0 @ 10 corner: 80 @ 20).
				(0 @ 20 corner: 40 @ 30) }
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testTheOverlayIsTransparentForTheMouse [
	| overlay |
	overlay := self overlayOn: (MMCStubTextArea lines: 20 charactersPerLine: 10) tints: #(  ).
	overlay bounds: (0 @ 0 corner: 80 @ 200).
	self deny: (overlay containsPoint: 5 @ 5).
	self deny: (overlay containsPoint: 79 @ 199)
]

{ #category : 'tests' }
MMCTintOverlayMorphTest >> testTintsReplacesTheTintsAndForgetsTheMemoizedColors [
	| area overlay canvas |
	area := MMCStubTextArea lines: 20 charactersPerLine: 10.
	overlay := self overlayOn: area tints: { self tintFrom: 1 to: 5 depth: 1 fine: false }.
	canvas := MMCRecordingCanvas clipRect: (0 @ 0 corner: 80 @ 200).
	overlay drawOn: canvas.
	self assert: canvas fills first value equals: Color red.
	overlay
		tints: { self tintFrom: 1 to: 5 depth: 1 fine: false }
		colors: [ :tint | Color yellow ]
		underlines: [ :tint | Color green ].
	canvas := MMCRecordingCanvas clipRect: (0 @ 0 corner: 80 @ 200).
	overlay drawOn: canvas.
	self assert: canvas fills first value equals: Color yellow.
	self assert: overlay tints size equals: 1
]

{ #category : 'helpers' }
MMCTintOverlayMorphTest >> tintFrom: first to: last depth: aDepth fine: aBoolean [
	^ MMCLayerTint
		  interval: (first to: last)
		  depth: aDepth
		  isFine: aBoolean
		  entity: nil
]
