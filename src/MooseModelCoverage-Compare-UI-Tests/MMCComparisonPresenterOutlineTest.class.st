"
UI tests (not whitelisted, Spec) of the outline of the entity selected in the navigations or the flames of MMCComparisonPresenter (outlineEntity:side:, entitySelected:side:, refreshFile, theme change), on the typed fixture: f2.txt (abcdefghij) has in A the method 1-6, in B the method 1-3 and the attribute 8-9; f3.txt (abcd) has in A the class 1-4 and the interface 1-4, in B the class 1-4.
"
Class {
	#name : 'MMCComparisonPresenterOutlineTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> assertOutlineIsInFrontAndDrawnOf: aPresenter [
	"Morphic draws the submorphs back to front (Morph>>#drawSubmorphsOn: does reverseDo:): the FIRST submorph is drawn LAST, on top. Every outline morph has a smaller index than every highlight segment (RubUnderlinedSegmentMorph, opaque fills in a comparison), and the first row of its border (the polygon edge is at its top + 1, 2 px wide: rows top and top + 1), drawn on the text area, is the outline color (tolerance 0.05: 32 bits quantisation) even over an opaque fill."

	| area outlines highlights form expected |
	area := aPresenter codePanel textWidget textArea.
	outlines := aPresenter codePanel outlineMorphs.
	highlights := area submorphs select: [ :each |
		              each isKindOf: RubUnderlinedSegmentMorph ].
	self assert: outlines isNotEmpty.
	self
		assert: highlights isNotEmpty
		description: 'no highlight: vacuous'.
	outlines do: [ :outline |
			highlights do: [ :highlight |
					self
						assert: (area submorphs indexOf: outline)
							< (area submorphs indexOf: highlight)
						description: 'the outline is behind a highlight' ] ].
	expected := MMCColorPalette outlineColorForTheme: aPresenter theme.
	form := Form extent: area extent depth: 32.
	(FormCanvas on: form)
		translateBy: area topLeft negated
		during: [ :canvas | area fullDrawOn: canvas ].
	outlines do: [ :outline |
			0 to: 1 do: [ :row |
					| point actual |
					point := outline left + (outline width // 2) - area left
					         @ (outline top + row - area top).
					actual := form colorAt: point.
					self
						assert: (actual diff: expected) < 0.05
						description:
						'border pixel at ' , point printString , ' is '
						, actual printString ] ]
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> assertSegmentsAreDecoratorsPlusOutlineOf: aPresenter [
	"Guard (the comparison never had the stale segment bug): the Rubric segments of the widget are the decorators plus the outline morphs, which are the only RubPlainSegmentMorph."

	self
		assert: aPresenter codePanel textWidget textArea segments size
		equals: aPresenter codePanel decorators size
			+ aPresenter codePanel outlineMorphs size.
	self
		assert: (self outlineSegmentsOnTheWidgetOf: aPresenter) size
		equals: aPresenter codePanel outlineMorphs size
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> attributeOfB: aPresenter [

	^ (self rootsOfSide: #B in: aPresenter) detect: [ :each |
		  each isKindOf: FamixJavaAttribute ]
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> f2Presenter [
	"Typed presenter with f2.txt selected."

	| presenter |
	presenter := self typedPresenter.
	presenter fileSelectionChangedTo:
		(self rowNamed: 'f2.txt' in: presenter).
	^ presenter
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> hoverAt: aPoint [
	"Dispatch a real mouse move (no button) to aPoint (screen coordinates) through the active hand."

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
MMCComparisonPresenterOutlineTest >> methodOf: aSide in: aPresenter [

	^ (self rootsOfSide: aSide in: aPresenter) detect: [ :each |
		  each isKindOf: FamixJavaMethod ]
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> outlineSegmentsOnTheWidgetOf: aPresenter [

	^ aPresenter codePanel textWidget textArea segments select: [ :each |
		  each isKindOf: RubPlainSegmentMorph ]
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> outlinedIntervalsOf: aPresenter [

	^ aPresenter codePanel outlineIntervals
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> rootsOfSide: aSide in: aPresenter [

	^ (aSide == #A
		   ifTrue: [ aPresenter navigationAPresenter ]
		   ifFalse: [ aPresenter navigationBPresenter ]) treePresenter roots
]

{ #category : 'helpers' }
MMCComparisonPresenterOutlineTest >> rowNamed: aName in: aPresenter [

	^ (aPresenter fileRoots flatCollect: [ :each | each files ]) detect: [
		  :each | each relativeName = aName ]
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testAClickOnAFlameWithoutEntityChangesNothing [
	"flameSelected: nil side: ... is ignored: the previous outline stays."

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter flameSelected: nil side: #A.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 1 6 ) )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testClearingTheFileSelectionClearsTheOutline [

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter fileSelectionChangedTo: nil.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  ).
	self assert: presenter codePanel outlineColor isNil
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testClickInTheNavigationTreeOutlinesTheEntity [
	"The real callback of the navigation (onSelect:), not the direct call."

	| presenter navigation |
	presenter := self f2Presenter.
	navigation := presenter navigationBPresenter.
	navigation selectEntity: (self attributeOfB: presenter).
	presenter entitySelected: (self attributeOfB: presenter) side: #B.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 8 9 ) )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testClickOnAFlameOutlinesTheRegionsOfThatSide [

	| presenter |
	presenter := self f2Presenter.
	presenter flameSelected: (self attributeOfB: presenter) side: #B.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 8 9 ) ).
	presenter flameSelected: (self methodOf: #A in: presenter) side: #A.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 1 6 ) )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testEntityWithoutRegionOnTheSideClearsTheOutline [
	"The method of A has no region on B: asking side B for it clears."

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #B.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testNilEntityClearsTheOutline [

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter entitySelected: nil side: #A.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  ).
	self assert: presenter codePanel outlineColor isNil.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter entitySelected: nil side: #B.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testNothingIsOutlinedWhenAFileIsShown [

	self
		assert: (self outlinedIntervalsOf: self f2Presenter)
		equals: #(  )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testRealWindowHoverOverTheOutlineDoesNotRaise [
	"Regression: real mouse moves over the outline of the entity selected in a real window (centre, border, corners of the segment) never raise (the segment holds its border instance variables and is locked)."

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| segment |
			presenter fileSelectionChangedTo:
				(self rowNamed: 'f2.txt' in: presenter).
			presenter entitySelected: (self attributeOfB: presenter) side: #B.
			World doOneCycleNow.
			segment := presenter codePanel outlineMorphs first.
			self assert: segment isLocked.
			{
				segment center.
				(segment left @ segment center y).
				(segment left @ segment top + 1).
				(segment right @ segment bottom - 1) } do: [ :point |
					[ self hoverAt: (segment localPointToGlobal: point) ]
						on: Error
						do: [ :error | self fail: 'hover raised ' , error printString ].
					World doOneCycleNow ] ]
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testRealWindowOutlineIsInFrontOfTheOpaqueFillsOfBothSides [
	"Real window (own reference): after the selection of an entity of side B then of a method of side A, the outline morphs are the front-most segments and a border pixel is the outline color over the opaque fills; same after refreshHighlights and after a theme change."

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter fileSelectionChangedTo:
				(self rowNamed: 'f2.txt' in: presenter).
			presenter entitySelected: (self attributeOfB: presenter) side: #B.
			World doOneCycleNow.
			self assertOutlineIsInFrontAndDrawnOf: presenter.
			presenter codePanel refreshHighlights.
			World doOneCycleNow.
			self assertOutlineIsInFrontAndDrawnOf: presenter.
			presenter applyTheme: #dark.
			World doOneCycleNow.
			self assertOutlineIsInFrontAndDrawnOf: presenter.
			presenter applyTheme: #light.
			World doOneCycleNow.
			self assertOutlineIsInFrontAndDrawnOf: presenter.
			presenter
				entitySelected: (self methodOf: #A in: presenter)
				side: #A.
			World doOneCycleNow.
			self assertOutlineIsInFrontAndDrawnOf: presenter.
			presenter
				entitySelected: (self methodOf: #B in: presenter)
				side: #B.
			World doOneCycleNow.
			self assertOutlineIsInFrontAndDrawnOf: presenter ]
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testRealWindowOutlineMorphsFollowTheSelectionWithoutLeak [
	"Real window (own reference, closed by withOpenWindowOf:do:), the file selected once the window is open: one outline morph per interval, replaced at each selection (20 alternations), none after a nil entity."

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter fileSelectionChangedTo:
				(self rowNamed: 'f2.txt' in: presenter).
			presenter entitySelected: (self attributeOfB: presenter) side: #B.
			self assert: presenter codePanel outlineMorphs size equals: 1.
			self
				assert: presenter codePanel outlineMorphs first borderColor
				equals: (MMCColorPalette outlineColorForTheme: presenter theme).
			1 to: 20 do: [ :index |
					presenter
						entitySelected: (index even
								 ifTrue: [ self methodOf: #A in: presenter ]
								 ifFalse: [ self attributeOfB: presenter ])
						side: (index even
								 ifTrue: [ #A ]
								 ifFalse: [ #B ]).
					self
						assert: (self outlineSegmentsOnTheWidgetOf: presenter) size
						equals: 1 ].
			presenter entitySelected: nil side: #A.
			self assert: (self outlineSegmentsOnTheWidgetOf: presenter) isEmpty ]
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testRealWindowSegmentsStayDecoratorsPlusOutlineMorphsAlongSwitchesZoomAndRefreshes [
	"Real window, guard: with an entity selected, six file switches (f2, f3, f1, f2, f1, f2 : the entity of side A, when the file has one, is selected again after each switch), then zoom 150, refreshHighlights and themeChanged: at each step segments = decorators + outline morphs."

	| presenter |
	presenter := self f2Presenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter
				entitySelected: (self methodOf: #A in: presenter)
				side: #A.
			self assert: presenter codePanel outlineMorphs size equals: 1.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			#( 'f3.txt' 'f1.txt' 'f2.txt' 'f1.txt' 'f2.txt' 'f3.txt' ) do: [
					:name |
					presenter fileSelectionChangedTo:
						(self rowNamed: name in: presenter).
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
					(self rootsOfSide: #A in: presenter)
						detect: [ :each | each isKindOf: FamixJavaMethod ]
						ifFound: [ :method |
								presenter entitySelected: method side: #A.
								self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ] ].
			presenter fileSelectionChangedTo:
				(self rowNamed: 'f2.txt' in: presenter).
			presenter
				entitySelected: (self methodOf: #A in: presenter)
				side: #A.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			self zoomOf: presenter to: 150.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter refreshHighlights.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter themeChanged.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testRefreshFileClearsTheOutline [

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter refreshFile.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testSelectingAnotherFileClearsTheOutline [

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	presenter fileSelectionChangedTo:
		(self rowNamed: 'f3.txt' in: presenter).
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  ).
	self assert: presenter codePanel outlineColor isNil
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testSelectionInNavigationAOutlinesTheRegionOfSideA [

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 1 6 ) ).
	self
		assert: presenter codePanel outlineColor
		equals: (MMCColorPalette outlineColorForTheme: presenter theme)
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testSelectionInNavigationBOutlinesTheRegionsOfSideB [

	| presenter |
	presenter := self f2Presenter.
	presenter entitySelected: (self attributeOfB: presenter) side: #B.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 8 9 ) ).
	presenter entitySelected: (self methodOf: #B in: presenter) side: #B.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 1 3 ) )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testSideBIsNotOutlinedWhenTheTextsAreNotConsistent [
	"The text shown is the one of A: the regions of B would be misplaced. A view state stub says the texts differ (a real fixture cannot: the two models of a comparison share their root folder). Side A is still outlined; a later selection on side B clears the outline of A (nothing is drawn for B)."

	| presenter stub |
	presenter := self f2Presenter.
	stub := (MMCInconsistentTextsViewStateStub on:
			         presenter state comparison)
		        selectFileNamed: 'f2.txt';
		        yourself.
	presenter instVarNamed: 'state' put: stub.
	self deny: stub textsAreConsistent.
	presenter entitySelected: (self attributeOfB: presenter) side: #B.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  ).
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 1 6 ) ).
	presenter entitySelected: (self attributeOfB: presenter) side: #B.
	self assert: (self outlinedIntervalsOf: presenter) equals: #(  )
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testTheOutlineNeverTouchesTheOtherHighlights [
	"The decorators (count and colors) are the same before the selection, with it, and after the selection is cleared."

	| presenter before |
	presenter := self f2Presenter.
	before := presenter decorators collect: [ :each |
		          each highlightColor ].
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	self
		assert:
		(presenter decorators collect: [ :each | each highlightColor ])
		equals: before.
	presenter entitySelected: (self attributeOfB: presenter) side: #B.
	self
		assert:
		(presenter decorators collect: [ :each | each highlightColor ])
		equals: before.
	presenter entitySelected: nil side: #A.
	self
		assert:
		(presenter decorators collect: [ :each | each highlightColor ])
		equals: before
]

{ #category : 'tests' }
MMCComparisonPresenterOutlineTest >> testThemeChangeRecoloursTheOutlineAndKeepsTheIntervals [

	| presenter |
	presenter := self f2Presenter.
	presenter applyTheme: #light.
	presenter entitySelected: (self methodOf: #A in: presenter) side: #A.
	self
		assert: presenter codePanel outlineColor
		equals: (MMCColorPalette outlineColorForTheme: #light).
	presenter applyTheme: #dark.
	self
		assert: presenter codePanel outlineColor
		equals: (MMCColorPalette outlineColorForTheme: #dark).
	self
		assert: (self outlinedIntervalsOf: presenter)
		equals: #( #( 1 6 ) ).
	presenter applyTheme: #light.
	self
		assert: presenter codePanel outlineColor
		equals: (MMCColorPalette outlineColorForTheme: #light)
]
