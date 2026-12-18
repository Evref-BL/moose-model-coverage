"
UI-only tests (skipped without a World) of the outline of MMCCodePanelPresenter (outlineIntervals:color:, clearOutline, ...): RubPlainSegmentMorph per interval, replacement without leak, survival to the text replacement and to the highlights, zoom, pixels. The panel morph is opened in the World without any window and deleted by tearDown (only the morphs created here).
"
Class {
	#name : 'MMCCodePanelOutlineTest',
	#superclass : 'TestCase',
	#instVars : [
		'panel',
		'builtMorphs'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> assertOutlineMorphsAreInFront [
	"Morphic draws the submorphs BACK TO FRONT, i.e. in reverse order (Morph>>#drawSubmorphsOn: does submorphs reverseDo:): the FIRST submorph is drawn LAST, on top. Rubric's #addSegment: uses #addMorphBack:, so the outline morphs must have a smaller index in the submorphs of the text area than every highlight segment (RubUnderlinedSegmentMorph)."

	| area highlights |
	area := panel textWidget textArea.
	highlights := area submorphs select: [ :each |
		              each isKindOf: RubUnderlinedSegmentMorph ].
	self
		assert: highlights isNotEmpty
		description: 'no highlight segment: vacuous test'.
	self assert: panel outlineMorphs isNotEmpty.
	panel outlineMorphs do: [ :outline |
			| outlineIndex |
			outlineIndex := area submorphs indexOf: outline.
			self
				assert: outlineIndex > 0
				description: 'outline not in the text area'.
			highlights do: [ :highlight |
					self
						assert: outlineIndex < (area submorphs indexOf: highlight)
						description: 'outline index ' , outlineIndex printString
							, ' is not in front of highlight index '
							, (area submorphs indexOf: highlight) printString ] ]
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> clickAt: aPoint [
	"Dispatch a real press and release of the left button at aPoint (screen coordinates) through the active hand."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aPoint
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue).
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: aPoint
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> formOfTheTextAreaOf: aWidget [
	"The text area drawn (fullDrawOn:) on a 32 bits form of its own size."

	| area form |
	area := aWidget textArea.
	form := Form extent: area extent depth: 32.
	(FormCanvas on: form)
		translateBy: area topLeft negated
		during: [ :canvas | area fullDrawOn: canvas ].
	^ form
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> hoverAt: aPoint [
	"Dispatch a real mouse move (no button) to aPoint (screen coordinates) through the active hand, as Morphic does when the user moves the mouse (the event needs its startPoint)."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseMoveEvent basicNew
			 setType: #mouseMove
			 startPoint: hand position
			 endPoint: aPoint
			 trail: { aPoint }
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> hoverPointsOf: aSegment [
	"The centre, the middle of the left border and two opposite corners of aSegment, in screen coordinates (the segment bounds are in the coordinates of the scrolled text area)."

	^ {
		  aSegment center.
		  (aSegment left @ aSegment center y).
		  (aSegment left @ aSegment top + 1).
		  (aSegment right @ aSegment bottom - 1) } collect: [ :each |
		  aSegment localPointToGlobal: each ]
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> numberedText: aLineCount [
	"aLineCount lines 'line NN abcdefgh' of 17 characters (line n starts at 17 * (n - 1) + 1 and its 8 last letters at +8)."

	^ String streamContents: [ :stream |
			  1 to: aLineCount do: [ :index |
					  stream
						  nextPutAll: 'line ';
						  nextPutAll: (index printPaddedWith: $0 to: 2);
						  nextPutAll: ' abcdefgh';
						  nextPut: Character lf ] ]
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> openBuiltMorphWith: aLineCount [
	"Put a text of aLineCount lines in the panel, build it and open the built morph in the World (no window, deleted by tearDown). Answer the text widget."

	| morph |
	panel text: (self numberedText: aLineCount).
	morph := panel build.
	builtMorphs add: morph.
	morph extent: 400 @ 200.
	morph openInWorld.
	World doOneCycleNow.
	^ panel textWidget
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> outlineSegmentsOnTheWidget [
	"The RubPlainSegmentMorph held by the widget."

	^ panel textWidget textArea segments select: [ :each |
		  each isKindOf: RubPlainSegmentMorph ]
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> segmentCount [
	"The number of Rubric segments (decorations) on the widget."

	^ panel textWidget textArea segments size
]

{ #category : 'running' }
MMCCodePanelOutlineTest >> setUp [
	"UI-only: a Spec presenter and a Rubric widget (never opened in a window)."

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	builtMorphs := OrderedCollection new.
	panel := MMCCodePanelPresenter new
]

{ #category : 'running' }
MMCCodePanelOutlineTest >> tearDown [

	(builtMorphs ifNil: [ #(  ) ]) do: [ :each |
			[ each delete ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testApplyHighlightsRemovesAnUntrackedSegmentAndRedrawsTheOutlineOnce [
	"Regression: an untracked segment (see MMCCodePanelPresenterTest>>testApplyHighlightsRemovesAnUntrackedSegment) is removed by #applyHighlights; the outline morphs are not duplicated: they are redrawn exactly once per interval (merged intervals), still in front of the highlights, also after two more applications. Segments = decorators + outline morphs."

	| widget |
	widget := self openBuiltMorphWith: 20.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	panel addHighlightFrom: 40 endIndex: 45 color: Color yellow.
	panel applyHighlights.
	panel outlineIntervals: #( #( 1 8 ) #( 100 110 ) ) color: Color red.
	widget addSegment: (RubUnderlinedSegmentMorph from: 60 to: 70).
	self assert: self segmentCount equals: 5.
	panel applyHighlights.
	self assert: panel outlineMorphs size equals: 2.
	self assert: self outlineSegmentsOnTheWidget size equals: 2.
	self
		assert: self segmentCount
		equals: panel decorators size + panel outlineMorphs size.
	self assertOutlineMorphsAreInFront.
	2 timesRepeat: [ panel applyHighlights ].
	self assert: self outlineSegmentsOnTheWidget size equals: 2.
	self assert: self segmentCount equals: 4.
	self assertOutlineMorphsAreInFront
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testBorderPixelsAreTheOutlineColorOverOpaqueFills [
	"Opaque fills (alpha 1) under a multi-line outline of the characters 20 to 70 (line 2 from its 3rd letter to the first letter of line 5; the polygon is stepped). The 2 px border is drawn over the fills: top edge (2 rows), left edge of the last line (2 columns), right edge of the middle lines, bottom edge. The left edge of the first line lies on a fractional x (about 11.5), antialiased: only its red component is checked."

	| widget form morph x firstLineY redSum |
	widget := self openBuiltMorphWith: 20.
	panel addHighlightFrom: 1 endIndex: 120 color: Color blue.
	panel addHighlightFrom: 40 endIndex: 100 color: Color green.
	panel applyHighlights.
	panel outlineIntervals: #( #( 20 70 ) ) color: Color red.
	World doOneCycleNow.
	form := self formOfTheTextAreaOf: widget.
	morph := panel outlineMorphs first.
	x := morph left + 40 - widget textArea left.
	"top edge, first and second row"
	0 to: 1 do: [ :row |
			self
				assert:
				(form colorAt: x @ (morph top + row - widget textArea top))
				equals: Color red ].
	"left edge of the last line, first and second column"
	0 to: 1 do: [ :column |
			self
				assert: (form colorAt: morph left + column - widget textArea left
						 @ (morph bottom - 8 - widget textArea top))
				equals: Color red ].
	"right edge of the middle lines, second column of the border"
	self
		assert: (form colorAt: morph right - 2 - widget textArea left
				 @ (morph center y - widget textArea top))
		equals: Color red.
	"bottom edge"
	self
		assert: (form colorAt: morph left + 4 - widget textArea left
				 @ (morph bottom - 1 - widget textArea top))
		equals: Color red.
	"left edge of the first line: antialiased, the border carries red over the blue fill"
	firstLineY := (widget textArea paragraph characterBlockForIndex: 20)
		              top + 9.
	redSum := ((8 to: 13) collect: [ :column |
		           (form colorAt: column @ firstLineY) red ]) sum.
	self
		assert: redSum > 0.8
		description: 'red sum ' , redSum printString
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testClearOutlineRemovesTheMorphsAndForgetsTheOutline [

	self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	panel clearOutline.
	self assert: panel outlineMorphs isEmpty.
	self assert: panel outlineIntervals isEmpty.
	self assert: panel outlineColor isNil.
	self assert: self segmentCount equals: 0
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testContainsPointDoesNotRaiseOnATransparentOutline [
	"The transparent fill branch of RubSegmentMorph>>containsPoint: computes with borderWidth (nil + 1 before the fix). Checked on the border, inside and outside of a laid-out outline, for the transparent fill and for the Layers fill (alpha 0.15)."

	| widget transparent filled |
	widget := self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	World doOneCycleNow.
	transparent := panel outlineMorphs first.
	filled := MMCCodePanelPresenter
		          outlineSegmentFrom: 69
		          to: 77
		          color: Color blue
		          fillColor: (Color green alpha: 0.15).
	widget addSegment: filled.
	World doOneCycleNow.
	[
		{
			transparent.
			filled } do: [ :segment |
				{
					segment center.
					(segment left @ segment center y).
					(segment right - 1 @ segment center y).
					(segment left @ segment top + 1).
					(segment topLeft - 20).
					(segment bottomRight + 20) } do: [ :point |
						| answer |
						answer := [ segment containsPoint: point ]
							          on: Error
							          do: [ :error |
							          self fail:
								          'containsPoint: raised ' , error printString ].
						self assert: (answer = true or: [ answer = false ]) ].
				self deny: (segment containsPoint: segment topLeft - 20).
				self deny: (segment containsPoint: segment bottomRight + 20) ].
		self assert:
			(transparent containsPoint: transparent left @ transparent center y).
		self assert: (filled containsPoint: filled center) ] ensure: [
		filled delete ]
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testHoverEventsOverAnOutlinedIntervalDoNotRaise [
	"Real mouse moves through the hand over the outline of a panel shown in its own window (centre, border and corners of the segment, then away) never raise."

	self withOpenPanelWindowDo: [ :window |
			| segment |
			panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
			3 timesRepeat: [ World doOneCycleNow ].
			segment := panel outlineMorphs first.
			(self hoverPointsOf: segment) do: [ :point |
					[ self hoverAt: point ]
						on: Error
						do: [ :error | self fail: 'hover raised ' , error printString ].
					World doOneCycleNow ].
			self hoverAt: window adapter widget bounds bottomRight + 100 ]
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testNilEmptyIntervalsOrNilColorClearTheOutline [

	self openBuiltMorphWith: 20.
	{
		[ panel outlineIntervals: nil color: Color red ].
		[ panel outlineIntervals: #(  ) color: Color red ].
		[ panel outlineIntervals: #( #( 1 8 ) ) color: nil ].
		[
			panel
				outlineIntervals: {
						nil.
						#( 5 4 ) }
				color: Color red ] } do: [ :clearing |
			panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
			self assert: panel outlineMorphs size equals: 1.
			clearing value.
			self assert: panel outlineMorphs isEmpty.
			self assert: panel outlineIntervals isEmpty.
			self assert: panel outlineColor isNil.
			self assert: self segmentCount equals: 0 ]
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineAddsOneTransparentBorderedSegmentPerInterval [

	| widget morphs |
	widget := self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) #( 69 76 ) ) color: Color red.
	morphs := panel outlineMorphs.
	self assert: morphs size equals: 2.
	self assert: self segmentCount equals: 2.
	morphs do: [ :each |
			self assert: each class equals: RubPlainSegmentMorph.
			self assert: each color isTransparent.
			self assert: each borderWidth equals: 2.
			self assert: each borderColor equals: Color red.
			self assert: (widget textArea segments includes: each) ].
	"The Rubric end is exclusive: end = last + 1."
	self assert: morphs first firstIndex equals: 1.
	self assert: morphs first lastIndex equals: 9.
	self assert: morphs last firstIndex equals: 69.
	self assert: morphs last lastIndex equals: 77
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineIsClampedToTheCurrentText [

	self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) #( 69 76 ) ) color: Color red.
	panel text: 'abcde'.
	self assert: panel outlineIntervals equals: #( #( 1 5 ) ).
	self assert: panel outlineMorphs size equals: 1.
	self assert: panel outlineMorphs first lastIndex equals: 6.
	panel text: ''.
	self assert: panel outlineIntervals isEmpty.
	self assert: panel outlineMorphs isEmpty.
	"The specification is kept: a longer text shows it again."
	panel text: (self numberedText: 20).
	self assert: panel outlineIntervals equals: #( #( 1 8 ) #( 69 76 ) ).
	self assert: panel outlineMorphs size equals: 2
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineIsInFrontOfTheHighlightsWhenSetAfterThem [
	"The outline set after the highlights is added behind them by Rubric: applyOutline moves it to the front."

	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 1 endIndex: 120 color: Color blue.
	panel addHighlightFrom: 40 endIndex: 100 color: Color green.
	panel applyHighlights.
	panel outlineIntervals: #( #( 20 70 ) ) color: Color red.
	self assertOutlineMorphsAreInFront
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineIsTransparentToMouseEvents [
	"The locked outline is skipped when looking for the morph to handle an event: a click over the outlined text puts the caret on the clicked character, the cursor handlers fire."

	self withOpenPanelWindowDo: [ :window |
			| segment area point block expected moves |
			panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
			3 timesRepeat: [ World doOneCycleNow ].
			segment := panel outlineMorphs first.
			area := panel textWidget textArea.
			point := segment localPointToGlobal: segment center.
			self assert: segment isLocked.
			self deny:
				((World morphsAt: point unlocked: true) includes: segment).
			self assert:
				((World morphsAt: point unlocked: true) includes: area).
			block := area paragraph characterBlockAtPoint:
				         (area globalPointToLocal: point).
			expected := block stringIndex.
			moves := OrderedCollection new.
			panel whenCursorMovedDo: [ :interval | moves add: interval ].
			self clickAt: point.
			World doOneCycleNow.
			self assert: area editor pointIndex equals: expected.
			self assert: moves notEmpty.
			self assert: moves last first equals: expected.
		"The hand is over the outlined text: the entity block receives the position of the character under the mouse."
		panel entityAtPositionBlock: [ :position | position ].
		self assert: panel mouseTextPosition notNil.
		self
			assert: panel mouseTextPosition
			equals: (panel textPositionAtGlobalPoint: point).
		self
			assert: (panel entityAtPosition: panel mouseTextPosition)
			equals: (panel textPositionAtGlobalPoint: point) ]
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineMergesAdjacentIntervalsIntoOneMorph [

	self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 10 20 ) #( 1 9 ) ) color: Color blue.
	self assert: panel outlineMorphs size equals: 1.
	self assert: panel outlineIntervals equals: #( #( 1 20 ) ).
	self assert: panel outlineMorphs first lastIndex equals: 21
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineReplacesThePreviousOneWithoutLeak [

	| submorphs |
	self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	submorphs := panel textWidget textArea submorphs size.
	1 to: 20 do: [ :index |
			panel
				outlineIntervals: { {
						index.
						(index + 3) } }
				color: Color green.
			self assert: panel outlineMorphs size equals: 1.
			self assert: self segmentCount equals: 1 ].
	self assert: panel outlineIntervals equals: #( #( 20 23 ) ).
	self assert: panel outlineMorphs first firstIndex equals: 20.
	self
		assert: panel outlineMorphs first borderColor
		equals: Color green.
	self
		assert: panel textWidget textArea submorphs size
		equals: submorphs
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineSegmentHasItsBorderInstanceVariablesSet [
	"Morph>>borderWidth: and #borderColor: only change the border style: the segment must also hold its own borderWidth and borderColor instance variables (read by RubSegmentMorph>>containsPoint:), and be locked."

	| transparent filled |
	transparent := MMCCodePanelPresenter
		               outlineSegmentFrom: 1
		               to: 9
		               color: Color red.
	filled := MMCCodePanelPresenter
		          outlineSegmentFrom: 1
		          to: 9
		          color: Color blue
		          fillColor: (Color green alpha: 0.15).
	{
		(transparent -> Color red).
		(filled -> Color blue) } do: [ :pair |
			| segment |
			segment := pair key.
			self assert: segment class equals: RubPlainSegmentMorph.
			self assert: (segment instVarNamed: 'borderWidth') equals: 2.
			self
				assert: (segment instVarNamed: 'borderColor')
				equals: pair value.
			self assert: segment borderStyle width equals: 2.
			self assert: segment borderStyle color equals: pair value.
			self assert: segment isLocked.
			self assert: segment isLocked ].
	self assert: transparent color isTransparent.
	self assert: filled color equals: (Color green alpha: 0.15)
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineSetBeforeTheWidgetExistsIsDrawnAfterTheBuild [

	panel text: (self numberedText: 20).
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	self assert: panel outlineMorphs isEmpty.
	self assert: panel outlineIntervals equals: #( #( 1 8 ) ).
	self
		assert: panel textWidget isNil
		description: 'no widget before the build'.
	builtMorphs add: panel build.
	builtMorphs last extent: 400 @ 200.
	builtMorphs last openInWorld.
	World doOneCycleNow.
	self assert: panel outlineMorphs size equals: 1.
	self assert: self segmentCount equals: 1.
	self assert: panel outlineMorphs first borderColor equals: Color red
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineStaysInFrontAfterZoom [
	"The zoom removes the highlights, changes the font, puts the highlights again then the outline: the outline is in front at 100, 150 and 100 %."

	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 1 endIndex: 120 color: Color blue.
	panel applyHighlights.
	panel outlineIntervals: #( #( 20 70 ) ) color: Color red.
	{ 100. 150. 100 } do: [ :percent |
			panel zoomPercent: percent.
			World doOneCycleNow.
			self assertOutlineMorphsAreInFront ]
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineStaysInFrontWhenTheHighlightsAreAppliedAgain [
	"applyHighlights, refreshHighlights and showText:highlightSpecs: put the highlights after an outline already set, then draw the outline again: it is still in front."

	| spec |
	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 1 endIndex: 120 color: Color blue.
	panel applyHighlights.
	panel outlineIntervals: #( #( 20 70 ) #( 150 160 ) ) color: Color red.
	self assertOutlineMorphsAreInFront.
	panel applyHighlights.
	self assertOutlineMorphsAreInFront.
	panel refreshHighlights.
	self assertOutlineMorphsAreInFront.
	spec := Dictionary new
		        at: #firstIndex put: 20;
		        at: #endIndex put: 100;
		        at: #color put: Color orange;
		        yourself.
	panel showText: (self numberedText: 20) highlightSpecs: { spec }.
	World doOneCycleNow.
	self assert: panel outlineMorphs size equals: 2.
	self assertOutlineMorphsAreInFront
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineSurvivesApplyHighlights [
	"applyHighlights puts the highlights then draws the outline again, replacing (never adding to) the previous outline morphs. The highlights themselves are not deduplicated by applyHighlights (not the concern of the outline), so only the outline morphs are counted."

	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	panel applyHighlights.
	panel applyHighlights.
	self assert: panel outlineMorphs size equals: 1.
	self assert: self outlineSegmentsOnTheWidget size equals: 1.
	self
		assert: self outlineSegmentsOnTheWidget first
		identicalTo: panel outlineMorphs first
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testOutlineSurvivesShowTextWithHighlightSpecs [

	| spec |
	self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	spec := Dictionary new
		        at: #firstIndex put: 20;
		        at: #endIndex put: 30;
		        at: #color put: Color blue;
		        yourself.
	panel showText: (self numberedText: 10) highlightSpecs: { spec }.
	self assert: panel outlineIntervals equals: #( #( 1 8 ) ).
	self assert: panel outlineMorphs size equals: 1.
	self assert: panel decorators size equals: 1.
	self assert: self segmentCount equals: 2.
	self assert: self outlineSegmentsOnTheWidget size equals: 1
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testPixelsBorderIsTheOutlineColorAndTheInteriorIsUnchanged [
	"The left border is drawn in the outline color, the inside of the segment is the same pixels as without outline (transparent fill)."

	| widget before after morph edge inside |
	widget := self openBuiltMorphWith: 20.
	before := self formOfTheTextAreaOf: widget.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	World doOneCycleNow.
	after := self formOfTheTextAreaOf: widget.
	morph := panel outlineMorphs first.
	edge := morph left - widget textArea left
	        @ (morph center y - widget textArea top).
	self assert: (after colorAt: edge) equals: Color red.
	self deny: (before colorAt: edge) = Color red.
	inside := (morph bounds insetBy: 3) translateBy:
		          widget textArea topLeft negated.
	self assert: (inside width > 0 and: [ inside height > 0 ]).
	self
		assert: (after copy: inside) bits
		equals: (before copy: inside) bits
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testRemoveHighlightsFromWidgetRemovesTheMorphsButKeepsTheSpecification [

	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	panel applyHighlights.
	panel removeHighlightsFromWidget.
	self assert: panel outlineMorphs isEmpty.
	self assert: self segmentCount equals: 0.
	self assert: panel outlineIntervals equals: #( #( 1 8 ) ).
	self assert: panel outlineColor equals: Color red.
	panel applyHighlights.
	self assert: panel outlineMorphs size equals: 1.
	self assert: self segmentCount equals: 2
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testReplacedMorphsAreDeleted [

	| first |
	self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 1 8 ) ) color: Color red.
	first := panel outlineMorphs first.
	panel outlineIntervals: #( #( 20 30 ) ) color: Color red.
	self deny: (panel textWidget textArea segments includes: first).
	self deny: first owner notNil
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testSegmentsOnTheWidgetAreTheDecoratorsPlusTheOutlineMorphs [

	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	panel addHighlightFrom: 40 endIndex: 45 color: Color yellow.
	panel applyHighlights.
	self assert: self segmentCount equals: panel decorators size.
	panel
		outlineIntervals: #( #( 1 8 ) #( 69 76 ) #( 100 110 ) )
		color: Color red.
	self
		assert: self segmentCount
		equals: panel decorators size + panel outlineMorphs size.
	self assert: self segmentCount equals: 5
]

{ #category : 'tests' }
MMCCodePanelOutlineTest >> testZoomKeepsOneAlignedMorphPerInterval [
	"Line 5 starts at 69. At each zoom the morph is the box of the characters: its top is within 2 px of the top of the character block of the paragraph."

	| widget |
	widget := self openBuiltMorphWith: 20.
	panel outlineIntervals: #( #( 69 76 ) #( 120 125 ) ) color: Color red.
	{ 100. 150. 100 } do: [ :percent |
			panel zoomPercent: percent.
			World doOneCycleNow.
			self assert: panel outlineMorphs size equals: 2.
			self assert: self segmentCount equals: 2.
			panel outlineMorphs with: #( 69 120 ) do: [ :morph :first |
					| block |
					block := widget textArea paragraph characterBlockForIndex: first.
					self
						assert: (morph top - block top) abs <= 2
						description:
							'zoom ' , percent printString , ' morph top '
							, morph top printString , ' block top ' , block top printString ] ]
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> waitUpTo: someMilliseconds until: aBlock [
	"Let Morphic run (50 ms steps) until aBlock is true or someMilliseconds elapsed."

	| waited |
	waited := 0.
	[ aBlock value or: [ waited >= someMilliseconds ] ] whileFalse: [
			(Delay forMilliseconds: 50) wait.
			World doOneCycleNow.
			waited := waited + 50 ].
	^ aBlock value
]

{ #category : 'helpers' }
MMCCodePanelOutlineTest >> withOpenPanelWindowDo: aBlock [
	"Open the panel (20 numbered lines) in its own window, in front, evaluate aBlock with the window, then always close this window and only it."

	| window |
	panel text: (self numberedText: 20).
	window := panel open.
	[
		window adapter widget
			extent: 400 @ 300;
			comeToFront.
		3 timesRepeat: [ World doOneCycleNow ].
		aBlock value: window ] ensure: [
			[ window close ]
				on: Error
				do: [ :e | e return ] ]
]
