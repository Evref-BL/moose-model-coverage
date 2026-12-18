"
UI-only tests (Spec presenter and Rubric widget, no SpWindow, nothing opened in the World) of MMCCodePanelPresenter: highlights, text, selection, widget hooks, cursor subscription, context menu, class side decorators. The widget is built with #build and deleted in tearDown (by reference).
"
Class {
	#name : 'MMCCodePanelPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'panel',
		'builtMorphs'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> baseFontSize [

	^ panel baseFont pointSize
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> buildWidget [
	"Build the widget of the panel without opening any window."

	builtMorphs add: panel build.
	^ panel textWidget
]

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> fontSize [

	^ panel textWidget textArea font pointSize
]

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> numberRulers [

	^ panel textWidget rulers select: [ :each |
		  each key = MMCLineNumberRuler key ]
]

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> numberedText: aLineCount [
	"aLineCount lines 'line NN abcdefgh'."

	^ String streamContents: [ :stream |
			  1 to: aLineCount do: [ :index |
					  stream
						  nextPutAll: 'line ';
						  nextPutAll: (index printPaddedWith: $0 to: 2);
						  nextPutAll: ' abcdefgh';
						  nextPut: Character lf ] ]
]

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> openBuiltMorphWith: aLineCount [
	"Put a text of aLineCount lines in the panel, build it and open the built morph in the World (no window; deleted by tearDown). Answer the text widget."

	| morph |
	panel text: (self numberedText: aLineCount).
	morph := panel build.
	builtMorphs add: morph.
	morph extent: 400 @ 200.
	morph openInWorld.
	World doOneCycleNow.
	^ panel textWidget
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> segmentCount [
	"The number of decorations on the widget."

	^ panel textWidget textArea segments size
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> setUp [
	"UI-only: a Spec presenter and a Rubric widget (never opened in a window)."

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	builtMorphs := OrderedCollection new.
	panel := MMCCodePanelPresenter new
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> specFrom: aFirst to: anEnd color: aColor [

	^ Dictionary new
		  at: #firstIndex put: aFirst;
		  at: #endIndex put: anEnd;
		  at: #color put: aColor;
		  yourself
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> tearDown [

	(builtMorphs ifNil: [ #(  ) ]) do: [ :each |
			[ each delete ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testAddHighlightKeepsTheExclusiveEndIndex [

	panel addHighlightFrom: 3 endIndex: 8 color: Color red.
	self assert: panel decorators size equals: 1.
	self assert: panel decorators first interval equals: (3 to: 8).
	self assert: panel decorators first highlightColor equals: Color red
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testApplyDecoratorsReplacesTheOldDecorations [

	| small area |
	small := panel newText.
	small text: 'hello world'.
	builtMorphs add: small build.
	area := small adapter widget textArea.
	MMCCodePanelPresenter
		applyDecorators: {
				(MMCCodePanelPresenter
					 decoratorFrom: 1
					 endIndex: 3
					 color: Color red).
				(MMCCodePanelPresenter
					 decoratorFrom: 5
					 endIndex: 7
					 color: Color blue) }
		to: small.
	self assert: area segments size equals: 2.
	MMCCodePanelPresenter
		applyDecorators: { (MMCCodePanelPresenter
				 decoratorFrom: 2
				 endIndex: 4
				 color: Color green) }
		to: small.
	self assert: area segments size equals: 1.
	MMCCodePanelPresenter applyDecorators: #(  ) to: small.
	self assert: area segments size equals: 0
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testApplyDecoratorsWithoutWidgetIsANoOp [

	| small |
	small := panel newText.
	self
		shouldnt: [
				MMCCodePanelPresenter
					applyDecorators:
					{ (MMCCodePanelPresenter
						 decoratorFrom: 1
						 endIndex: 2
						 color: Color red) }
					to: small ]
		raise: Error.
	self deny: small hasAdapter
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testApplyHighlightsIsIdempotent [
	"Applying the highlights again and again never accumulates segments: the widget holds exactly the decorators."

	self openBuiltMorphWith: 20.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	panel addHighlightFrom: 40 endIndex: 45 color: Color yellow.
	3 timesRepeat: [ panel applyHighlights ].
	self assert: panel decorators size equals: 2.
	self assert: self segmentCount equals: 2
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testApplyHighlightsRemovesAnUntrackedSegment [
	"Regression: a segment added directly to the widget (what a re-entrant rebuild, fired by the selection events of #text:, used to leave behind with the highlights of the old plan) is not known by the panel. The next #applyHighlights removes it: the segments are the decorators again. Before the fix #applyHighlights did not remove the highlights of the widget first, so the extra segment stayed (3 segments for 2 decorators)."

	| widget extra |
	widget := self openBuiltMorphWith: 20.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	panel addHighlightFrom: 40 endIndex: 45 color: Color yellow.
	panel applyHighlights.
	extra := RubUnderlinedSegmentMorph from: 60 to: 70.
	widget addSegment: extra.
	self assert: self segmentCount equals: 3.
	self assert: (widget textArea segments includes: extra).
	panel applyHighlights.
	self assert: self segmentCount equals: panel decorators size.
	self deny: (widget textArea segments includes: extra).
	self deny: (widget textArea submorphs includes: extra)
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testApplyHighlightsReplacesNothingBeforeItIsCalled [
	"#highlightSpecs: only changes the collection; the widget is updated by #applyHighlights (after the decorations are removed by #refreshHighlights)."

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	self buildWidget.
	self assert: self segmentCount equals: 1.
	panel highlightSpecs: { (self specFrom: 6 to: 9 color: Color blue) }.
	self assert: self segmentCount equals: 1.
	panel refreshHighlights.
	self assert: self segmentCount equals: 1.
	self assert: panel decorators size equals: 1
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testApplyHighlightsWithoutWidgetIsANoOp [

	panel addHighlightFrom: 1 endIndex: 2 color: Color red.
	self shouldnt: [ panel applyHighlights ] raise: Error.
	self assert: panel decorators size equals: 1.
	self assert: panel textWidget isNil
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testBaseFontNeverCompounds [

	| base |
	self openBuiltMorphWith: 30.
	base := self baseFontSize.
	5 timesRepeat: [ panel zoomIn ].
	self assert: self fontSize equals: (base * 15 / 10) rounded.
	self assert: self baseFontSize equals: base.
	5 timesRepeat: [ panel zoomOut ].
	self assert: panel zoomPercent equals: 100.
	self assert: self fontSize equals: base.
	self assert: panel textWidget textArea font == panel baseFont.
	self assert: self baseFontSize equals: base
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testClearHighlightsRemovesThemFromTheWidgetAndForgetsThem [

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	self buildWidget.
	panel clearHighlights.
	self assert: self segmentCount equals: 0.
	self assert: panel decorators isEmpty
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testContextMenuHasInspectOnlyWhenAnEntityBlockIsSet [

	panel entityAtPositionBlock: [ :position |
		position ifNotNil: [ #entity ] ].
	self
		assert:
			((panel contextMenuAt: 3) menuGroups first menuItems collect: #name)
				asArray
		equals: #( 'Inspect' 'Copy' )
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testContextMenuWithoutEntityBlockOnlyHasCopy [

	| items |
	items := (panel contextMenuAt: nil) menuGroups first menuItems.
	self assert: (items collect: #name) asArray equals: #( 'Copy' ).
	"nothing selected"
	self deny: items first isEnabled
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testCursorMovedBlockAddedAfterTheBuildIsSubscribedAtOnce [

	| moves |
	moves := OrderedCollection new.
	panel text: 'hello world'.
	self buildWidget.
	panel whenCursorMovedDo: [ :interval | moves add: interval ].
	panel selectionInterval: (3 to: 5).
	self assert: moves asArray equals: { (3 to: 5) }.
	panel selectionInterval: (1 to: 0).
	self assert: moves last equals: (1 to: 0)
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testCursorMovedBlockAddedBeforeTheBuildIsSubscribedWhenBuilt [

	| moves |
	moves := OrderedCollection new.
	panel text: 'hello world'.
	panel whenCursorMovedDo: [ :interval | moves add: interval ].
	self buildWidget.
	panel selectionInterval: (2 to: 4).
	self assert: moves asArray equals: { (2 to: 4) }
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testCursorMovedBlockWithoutArgumentIsCalled [

	| count |
	count := 0.
	panel text: 'hello world'.
	self buildWidget.
	panel whenCursorMovedDo: [ count := count + 1 ].
	panel selectionInterval: (2 to: 3).
	self assert: count equals: 1
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testDecoratorClassSideBuildsAHighlightOfTheGivenColor [

	| decorator |
	decorator := MMCCodePanelPresenter
		             decoratorFrom: 2
		             endIndex: 9
		             color: Color yellow.
	self assert: decorator interval equals: (2 to: 9).
	self assert: decorator highlightColor equals: Color yellow
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testDefaultTextIsEmptyWithoutHighlight [

	self assert: panel textPresenter text isEmpty.
	self assert: panel decorators isEmpty
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testEntityAtPositionAnswersNilWithoutBlock [

	self assert: (panel entityAtPosition: 3) isNil
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testExtraItemsBlockAnsweringNilAddsNothing [

	panel contextMenuExtraItemsBlock: [ :position | nil ].
	self
		assert:
			((panel contextMenuAt: 1) menuGroups first menuItems collect: #name)
				asArray
		equals: #( 'Copy' )
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testExtraItemsComeAfterCopyAndReceiveThePosition [

	panel contextMenuExtraItemsBlock: [ :position |
		{ [ :item | item name: 'Extra ' , position printString ] } ].
	self
		assert:
			((panel contextMenuAt: 5) menuGroups first menuItems collect: #name)
				asArray
		equals: #( 'Copy' 'Extra 5' )
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testForgetHighlightsEmptiesTheCollection [

	panel addHighlightFrom: 1 endIndex: 2 color: Color red.
	panel forgetHighlights.
	self assert: panel decorators isEmpty
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testHidingLineNumbersBeforeTheWidgetInstallsNoRuler [

	panel showLineNumbers: true.
	panel showLineNumbers: false.
	self buildWidget.
	self assert: self numberRulers isEmpty
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testHidingLineNumbersRemovesTheRuler [

	panel showLineNumbers: true.
	self buildWidget.
	self assert: self numberRulers size equals: 1.
	panel showLineNumbers: false.
	self deny: panel showsLineNumbers.
	self assert: self numberRulers isEmpty
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testHighlightSpecsReplaceThePreviousHighlights [

	panel addHighlightFrom: 1 endIndex: 2 color: Color red.
	panel highlightSpecs: {
			(self specFrom: 4 to: 6 color: Color blue).
			(self specFrom: 8 to: 9 color: Color green) }.
	self assert: panel decorators size equals: 2.
	self assert: (panel decorators collect: #interval) asArray equals: {
			(4 to: 6).
			(8 to: 9) }.
	self
		assert: (panel decorators collect: #highlightColor) asArray
		equals: {
				Color blue.
				Color green }
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testHighlightsAreKeptByTheZoom [

	| widget segments submorphs |
	panel addHighlightFrom: 1 endIndex: 8 color: Color red.
	panel addHighlightFrom: 20 endIndex: 30 color: Color blue.
	widget := self openBuiltMorphWith: 30.
	segments := self segmentCount.
	submorphs := widget textArea submorphs size.
	self assert: segments equals: 2.
	{ 150. 60. 100 } do: [ :percent |
			panel zoomPercent: percent.
			self assert: self segmentCount equals: segments.
			self assert: widget textArea submorphs size equals: submorphs ]
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testHighlightsArePutOnTheWidgetWhenItIsBuilt [

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	panel addHighlightFrom: 6 endIndex: 9 color: Color blue.
	self buildWidget.
	self assert: self segmentCount equals: 2
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testInspectIsEnabledOnlyWhenAnEntityIsFoundAtThePosition [

	| found |
	panel entityAtPositionBlock: [ :position |
		position ifNotNil: [ position -> position ] ].
	found := (panel contextMenuAt: 3) menuGroups first menuItems first.
	self assert: found isEnabled.
	self deny:
		(panel contextMenuAt: nil) menuGroups first menuItems first
			isEnabled
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testInspectRunsTheInspectBlockWithTheEntity [

	| inspected |
	panel entityAtPositionBlock: [ :position |
		position ifNotNil: [ #entity -> position ] ].
	panel inspectBlock: [ :entity | inspected := entity ].
	(panel contextMenuAt: 7) menuGroups first menuItems first action
		value.
	self assert: inspected equals: #entity -> 7
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testLineNumberRulerFollowsTheZoom [

	| base |
	panel showLineNumbers: true.
	self openBuiltMorphWith: 30.
	base := self baseFontSize.
	panel zoomPercent: 150.
	self
		assert: self numberRulers first fontToUse pointSize
		equals: (base * 3 / 2) rounded
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testLineNumbersAreOffByDefault [

	self deny: panel showsLineNumbers.
	self buildWidget.
	self assert: self numberRulers isEmpty
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testLineNumbersKeepTheOtherRulers [

	| before |
	self buildWidget.
	before := panel textWidget rulers size.
	panel showLineNumbers: true.
	self assert: panel textWidget rulers size equals: before + 1.
	panel showLineNumbers: false.
	self assert: panel textWidget rulers size equals: before
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testLineNumbersSetAfterTheWidgetInstallTheRuler [

	self buildWidget.
	self assert: self numberRulers isEmpty.
	panel showLineNumbers: true.
	self assert: panel showsLineNumbers.
	self assert: self numberRulers size equals: 1.
	self assert: self numberRulers first key equals: #mmcLineNumbers.
	self assert: self numberRulers first level equals: 3
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testLineNumbersSetBeforeTheWidgetInstallTheRulerWhenBuilt [

	panel showLineNumbers: true.
	self assert: panel showsLineNumbers.
	self buildWidget.
	self assert: self numberRulers size equals: 1.
	self assert: self numberRulers first class equals: MMCLineNumberRuler.
	self assert: self numberRulers first key equals: #mmcLineNumbers.
	self assert: self numberRulers first level equals: 3
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testLineNumbersWithoutWidgetDoNotFail [

	self shouldnt: [ panel showLineNumbers: true ] raise: Error.
	self shouldnt: [ panel showLineNumbers: false ] raise: Error.
	self assert: panel textWidget isNil
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testLinesAreWrappedByDefault [

	self assert: panel wrapLines
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testNoZoomIsAppliedAfterTheBuildAt100 [

	| calls |
	calls := 0.
	panel whenZoomChangedDo: [ calls := calls + 1 ].
	self openBuiltMorphWith: 30.
	self waitUpTo: 400 until: [ false ].
	self assert: calls equals: 0.
	self assert: self fontSize equals: self baseFontSize
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testRefreshAndClearWithoutWidgetDoNotFail [

	panel addHighlightFrom: 1 endIndex: 2 color: Color red.
	self shouldnt: [ panel refreshHighlights ] raise: Error.
	self assert: panel decorators size equals: 1.
	self shouldnt: [ panel clearHighlights ] raise: Error.
	self assert: panel decorators isEmpty
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testRefreshHighlightsIsIdempotent [

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	panel addHighlightFrom: 6 endIndex: 9 color: Color blue.
	self buildWidget.
	panel refreshHighlights.
	panel refreshHighlights.
	self assert: self segmentCount equals: 2
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testResetZoomGivesBackTheBaseFont [

	| base |
	self openBuiltMorphWith: 30.
	base := self baseFontSize.
	panel zoomPercent: 200.
	panel zoomPercent: 150.
	self assert: self fontSize equals: (base * 15 / 10) rounded.
	panel resetZoom.
	self assert: self fontSize equals: base
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testSelectionIntervalRoundTrips [

	panel text: 'hello world'.
	self buildWidget.
	panel selectionInterval: (2 to: 4).
	self assert: panel selectionInterval equals: (2 to: 4).
	self
		assert: panel textWidget textArea editor selection asString
		equals: 'ell'
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testSeveralZoomChangedBlocksAreAllCalled [

	| first second |
	first := 0.
	second := 0.
	self openBuiltMorphWith: 30.
	panel whenZoomChangedDo: [ first := first + 1 ].
	panel whenZoomChangedDo: [ second := second + 1 ].
	panel zoomIn.
	self assert: first equals: 1.
	self assert: second equals: 1
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testShowIntervalSelectsTheInterval [

	panel text: ((1 to: 50)
			 inject: ''
			 into: [ :acc :i | acc , 'line ' , i printString , String lf ]).
	self buildWidget.
	self shouldnt: [ panel showInterval: (30 to: 40) ] raise: Error.
	self assert: panel selectionInterval equals: (30 to: 40)
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testShowIntervalWithoutWidgetOnlySelects [

	panel text: 'hello world'.
	self shouldnt: [ panel showInterval: (2 to: 4) ] raise: Error.
	self assert: panel selectionInterval equals: (2 to: 4)
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testShowTextPutsTheCaretAtTheStartAndTheNewHighlights [

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	self buildWidget.
	panel selectionInterval: (3 to: 5).
	panel
		showText: 'xyz abc'
		highlightSpecs: { (self specFrom: 1 to: 3 color: Color green) }.
	self assert: panel textPresenter text asString equals: 'xyz abc'.
	self assert: panel selectionInterval equals: (1 to: 0).
	self assert: self segmentCount equals: 1.
	self assert: panel decorators size equals: 1.
	self
		assert: panel decorators first highlightColor
		equals: Color green
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testShowTextWithoutWidgetKeepsTheHighlightsForTheBuild [

	panel
		showText: 'hello world'
		highlightSpecs: { (self specFrom: 1 to: 4 color: Color red) }.
	self assert: panel decorators size equals: 1.
	self buildWidget.
	self assert: self segmentCount equals: 1
]

{ #category : 'tests - line numbers' }
MMCCodePanelPresenterTest >> testShowingLineNumbersTwiceKeepsOneRuler [

	self buildWidget.
	panel showLineNumbers: true.
	panel showLineNumbers: true.
	self assert: self numberRulers size equals: 1
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testTextDoesNotResetTheSelectionOfAPanelWithoutWidget [

	panel text: 'hello'.
	panel selectionInterval: (2 to: 3).
	panel text: 'abcdefg'.
	self assert: panel selectionInterval equals: (2 to: 3)
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testTextHasNoSelectionUntilSomethingIsSelected [

	self deny: panel textHasSelection.
	panel text: 'hello world'.
	self buildWidget.
	panel selectionInterval: (1 to: 0).
	self deny: panel textHasSelection.
	panel selectionInterval: (1 to: 3).
	self assert: panel textHasSelection.
	self assert:
		(panel contextMenuAt: nil) menuGroups first menuItems last isEnabled
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testTextPositionWithoutWidgetIsNil [

	self assert: (panel textPositionAtGlobalPoint: 10 @ 10) isNil.
	self assert: panel mouseTextPosition isNil
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testTextPresenterIsAReadOnlyText [

	self assert: panel textPresenter class identicalTo: SpTextPresenter.
	self deny: panel textPresenter isEditable.
	self assert: panel textWidget isNil
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testTextRemovesTheDecorationsOfTheWidgetButKeepsTheHighlights [

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	panel addHighlightFrom: 6 endIndex: 9 color: Color blue.
	self buildWidget.
	panel text: 'bye'.
	self assert: panel textPresenter text asString equals: 'bye'.
	self assert: self segmentCount equals: 0.
	self assert: panel decorators size equals: 2.
	panel applyHighlights.
	self assert: self segmentCount equals: 2
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testTopVisibleLineIsPreservedByTheZoom [

	| widget |
	widget := self openBuiltMorphWith: 80.
	widget scrollPane scrollBy:
		0 @ (widget textArea paragraph lines first height * 30) negated.
	World doOneCycleNow.
	self assert: (self topLineOf: widget) equals: 30.
	{ 150. 60. 100. 300 } do: [ :percent |
			panel zoomPercent: percent.
			World doOneCycleNow.
			self assert: (self topLineOf: widget) equals: 30 ]
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testTwoCursorBlocksAreBothCalledOnceAndDoNotDisturbEachOther [

	| a b |
	a := OrderedCollection new.
	b := OrderedCollection new.
	panel text: 'hello world'.
	panel whenCursorMovedDo: [ :i | a add: i ].
	self buildWidget.
	panel whenCursorMovedDo: [ :i | b add: i ].
	panel selectionInterval: (4 to: 6).
	self assert: a size equals: 1.
	self assert: b size equals: 1
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testWidgetBuiltBlockMayReplaceTheHighlights [

	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	panel whenWidgetBuiltDo: [ :widget |
			panel highlightSpecs: {
					(self specFrom: 1 to: 3 color: Color blue).
					(self specFrom: 5 to: 7 color: Color green).
					(self specFrom: 9 to: 10 color: Color gray) } ].
	self buildWidget.
	self assert: self segmentCount equals: 3
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testWidgetBuiltBlocksRunInOrderWithTheWidgetBeforeTheHighlights [

	| log |
	log := OrderedCollection new.
	panel text: 'hello world'.
	panel addHighlightFrom: 1 endIndex: 4 color: Color red.
	panel whenWidgetBuiltDo: [ :widget |
			log add: {
					#first.
					widget.
					widget textArea segments size } ].
	panel whenWidgetBuiltDo: [ log add: #second ].
	self assert: log isEmpty.
	self buildWidget.
	self assert: log size equals: 2.
	self assert: log first first equals: #first.
	self assert: log first second identicalTo: panel textWidget.
	"the highlights were not on the widget yet"
	self assert: log first third equals: 0.
	self assert: log second equals: #second.
	self assert: self segmentCount equals: 1
]

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testWrapLinesCanBeSwitchedOffAndOn [

	panel wrapLines: false.
	self deny: panel wrapLines.
	panel wrapLines: true.
	self assert: panel wrapLines
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomChangedBlockIsCalledAfterTheFontWasApplied [

	| seen |
	self openBuiltMorphWith: 30.
	panel whenZoomChangedDo: [ seen := self fontSize ].
	panel zoomPercent: 200.
	self assert: seen equals: self fontSize.
	self assert: seen equals: self baseFontSize * 2
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomChangedBlockIsCalledOncePerAppliedZoomWithThePanel [

	| calls |
	calls := OrderedCollection new.
	self openBuiltMorphWith: 30.
	panel whenZoomChangedDo: [ :each | calls add: each ].
	panel zoomIn.
	self assert: calls size equals: 1.
	self assert: calls first == panel.
	panel zoomIn.
	panel zoomOut.
	self assert: calls size equals: 3
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomChangedBlockIsNotCalledWhenTheZoomDoesNotChange [

	| count |
	count := 0.
	self openBuiltMorphWith: 30.
	panel whenZoomChangedDo: [ count := count + 1 ].
	panel zoomPercent: 100.
	panel resetZoom.
	panel zoomPercent: 300.
	panel zoomIn.
	self assert: count equals: 1
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomChangesTheFontSizeOfTheTextArea [

	| base |
	self openBuiltMorphWith: 30.
	base := self baseFontSize.
	self assert: self fontSize equals: base.
	panel zoomPercent: 150.
	self assert: self fontSize equals: (base * 3 / 2) rounded.
	panel zoomPercent: 60.
	self assert: self fontSize equals: (base * 6 / 10) rounded.
	panel zoomPercent: 300.
	self assert: self fontSize equals: base * 3
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomIsAt100ByDefaultAndSharedWithThePanel [

	self assert: panel zoomPercent equals: 100.
	self assert: panel zoom isDefault.
	panel zoomPercent: 120.
	self assert: panel zoom percent equals: 120
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomKeepsTheFontFamily [

	self openBuiltMorphWith: 30.
	panel zoomPercent: 150.
	self
		assert: panel textWidget textArea font familyName
		equals: panel baseFont familyName
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomPercentIsClampedAndSnappedByThePanel [

	panel zoomPercent: 1000.
	self assert: panel zoomPercent equals: 300.
	panel zoomPercent: 104.
	self assert: panel zoomPercent equals: 100.
	panel resetZoom.
	panel zoomIn.
	self assert: panel zoomPercent equals: 110.
	panel zoomOut.
	panel zoomOut.
	self assert: panel zoomPercent equals: 90
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomSetBeforeTheBuildIsAppliedAfterTheBuild [

	| calls |
	calls := 0.
	panel whenZoomChangedDo: [ calls := calls + 1 ].
	panel zoomPercent: 150.
	self openBuiltMorphWith: 30.
	self
		assert: (self waitUpTo: 2000 until: [ calls > 0 ])
		description: 'the zoom set before the build was never applied'.
	self
		assert: self fontSize
		equals: (self baseFontSize * 3 / 2) rounded.
	self assert: calls equals: 1.
	self assert: panel zoomPercent equals: 150
]

{ #category : 'tests - zoom' }
MMCCodePanelPresenterTest >> testZoomWithoutWidgetDoesNotFailAndNotifiesNobody [

	| count |
	count := 0.
	panel whenZoomChangedDo: [ count := count + 1 ].
	self shouldnt: [ panel zoomPercent: 150 ] raise: Error.
	self shouldnt: [ panel zoomIn ] raise: Error.
	self shouldnt: [ panel resetZoom ] raise: Error.
	self assert: count equals: 0.
	self assert: panel textWidget isNil
]

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> topLineOf: aWidget [
	"The index of the paragraph line at the top of the pane, computed from the lines of the paragraph."

	^ aWidget textArea paragraph lines findFirst: [ :each |
		  each bottom > aWidget scrollPane offset y ]
]

{ #category : 'helpers - zoom and line numbers' }
MMCCodePanelPresenterTest >> waitUpTo: someMilliseconds until: aBlock [
	"Let Morphic run (50 ms steps) until aBlock is true or someMilliseconds elapsed."

	| waited |
	waited := 0.
	[ aBlock value or: [ waited >= someMilliseconds ] ] whileFalse: [
			(Delay forMilliseconds: 50) wait.
			World doOneCycleNow.
			waited := waited + 50 ].
	^ aBlock value
]
