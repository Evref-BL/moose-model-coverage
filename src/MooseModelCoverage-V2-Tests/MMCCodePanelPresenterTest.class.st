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

{ #category : 'tests' }
MMCCodePanelPresenterTest >> buildWidget [
	"Build the widget of the panel without opening any window."

	builtMorphs add: panel build.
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

{ #category : 'tests' }
MMCCodePanelPresenterTest >> testLinesAreWrappedByDefault [

	self assert: panel wrapLines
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
