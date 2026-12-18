"
Tests of the alpha emphasis of MMCCoveragePresenter: while an entity is selected in the Model tree and has a covered segment in the current file, its segments keep the alpha of their color and every other segment (uncovered ones included) gets dimmedAlpha; no selection (or an entity without covered segment in the file) leaves every alpha at 1.0. Uses the multi file example (no window, no widget): file Beta.java has the segments uncovered, Beta, used, uncovered; file Alpha.java the segments Alpha, next.
"
Class {
	#name : 'MMCCoveragePresenterEmphasisTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenters'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> alphaPresenter [
	"Not opened presenter of the multi file example, showing Alpha.java (segments Alpha, next, Alpha)."

	^ presenters add: MMCCoveragePresenter newMultiFileExample
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> alphasOf: aPresenter [
	"Alpha of the color of each decorator, in the order of the segments."

	^ (aPresenter decorators collect: [ :each |
		   each highlightColor alpha ]) asArray
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> assertAllOpaqueIn: aPresenter [
	"Nothing selected (or nothing to show of the selection): every highlight keeps its own alpha 1.0 and nothing is outlined."

	(self alphasOf: aPresenter) do: [ :each |
		self assert: each equals: 1.0 ].
	self assert: aPresenter codePanel outlineIntervals equals: #(  )
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> assertAlpha: anAlpha isDimmedFor: aPresenter [
	"Up to the 8 bit rounding of Color (0.25 becomes about 0.247)."

	^ self
		  assert: (anAlpha - aPresenter dimmedAlpha) abs < 0.01
		  description: 'dimmed alpha expected, got ' , anAlpha printString
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> assertAlphas: expectedNames allDimmedOutlining: expectedIntervals in: aPresenter [
	"The selected entity is put forward by an outline of its covered segments (expectedIntervals, hand derived from the fixture: inclusive {first. last}, merged when adjacent) in the outline color of the palette, while EVERY highlight, the selected entity's own included, has the alpha dimmedAlpha (up to the 8 bit rounding of Color)."

	| names alphas |
	names := self namesOfSegmentsOf: aPresenter.
	self assert: names equals: expectedNames.
	alphas := self alphasOf: aPresenter.
	self assert: alphas size equals: names size.
	alphas do: [ :each | self assertAlpha: each isDimmedFor: aPresenter ].
	self
		assert: aPresenter codePanel outlineIntervals
		equals: expectedIntervals.
	self
		assert: aPresenter codePanel outlineColor
		equals: aPresenter palette outlineColor
]

{ #category : 'helpers - segments' }
MMCCoveragePresenterEmphasisTest >> assertSegmentsAreDecoratorsPlusOutlineOf: aPresenter [
	"The segments of the widget are exactly the decorators of the presenter (same intervals, nothing stale nor untracked) plus the outline morphs of the code panel, which are the only RubPlainSegmentMorph."

	| highlights |
	self
		assert: (self segmentsOfTheWidgetOf: aPresenter) size
		equals:
		aPresenter decorators size + aPresenter codePanel outlineMorphs size.
	self
		assert: (self outlineSegmentsOnTheWidgetOf: aPresenter) size
		equals: aPresenter codePanel outlineMorphs size.
	highlights := (self segmentsOfTheWidgetOf: aPresenter) select: [
		              :each | each isKindOf: RubUnderlinedSegmentMorph ].
	self
		assert:
			(highlights collect: [ :each | each firstIndex -> each lastIndex ])
				asBag
		equals: (aPresenter decorators collect: [ :each |
				 each interval first -> each interval last ]) asBag
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> betaPresenter [
	"Presenter showing Beta.java (segments uncovered, Beta, used, uncovered)."

	| presenter |
	presenter := self alphaPresenter.
	presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
	^ presenter
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> entityNamed: aString of: aPresenter [
	"The class or method of the Moose model named aString."

	^ (aPresenter model allWithType: FamixJavaClass)
	  , (aPresenter model allWithType: FamixJavaMethod) detect: [ :each |
		  each name = aString ]
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> expectedRubricIntervalOf: aSegment [
	"Rubric intervals have an exclusive end: the decorator of a segment first-last covers first to: last + 1."

	^ aSegment interval first to: aSegment interval last + 1
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> fileNamed: aBasename of: aPresenter [

	^ aPresenter modelFiles files detect: [ :each |
		  each basename = aBasename ]
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> namesOfSegmentsOf: aPresenter [
	"Entity name of each segment of the plan, #uncovered for the uncovered ones."

	^ (aPresenter plan segments collect: [ :each |
			   each isUncovered
				   ifTrue: [ #uncovered ]
				   ifFalse: [ each region entity name ] ]) asArray
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> outlineSegmentsOnTheWidgetOf: aPresenter [
	"The RubPlainSegmentMorph (outline) held by the Rubric text area, whatever the highlights."

	^ aPresenter codePanel textWidget textArea segments select: [ :each |
		  each isKindOf: RubPlainSegmentMorph ]
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> sameDecorators: aCollection as: anotherCollection [
	"True when both collections hold the very same decorators (decorators answers a copy of its collection, so == on it means nothing)."

	^ aCollection size = anotherCollection size and: [
		  (1 to: aCollection size) allSatisfy: [ :each |
			  (aCollection at: each) == (anotherCollection at: each) ] ]
]

{ #category : 'helpers - segments' }
MMCCoveragePresenterEmphasisTest >> segmentsOfTheWidgetOf: aPresenter [
	"Every Rubric segment (highlight or outline) held by the text area of aPresenter."

	^ aPresenter codePanel textWidget textArea segments
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> select: aString in: aPresenter [
	"Select the entity named aString in the Model tree, as a click on it."

	aPresenter selectEntityInTree:
		(self entityNamed: aString of: aPresenter).
	self
		assert: aPresenter treePresenter selection selectedItem name
		equals: aString
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> setUp [

	super setUp.
	presenters := OrderedCollection new
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> tearDown [
	"Close the windows (none expected) and delete the temporary folder of the example presenters (only when under the system temporary directory)."

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ].
			[
				each model rootFolder ifNotNil: [ :root |
						| ref |
						ref := root asFileReference.
						(ref isDirectory and: [
							 ref pathString beginsWith:
								 FileLocator temp asFileReference pathString ]) ifTrue: [
							ref ensureDeleteAll ] ] ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testAllSegmentsOfTheSelectedEntityAreDimmedLikeTheOthersAndOutlined [
	"In Alpha.java the class Alpha has two segments (1 to: 49) and (101 to: 103) around the method next (50 to: 100): the two regions of Alpha are outlined separately (next lies between them), next alone is one outline, and every highlight is dimmed."

	| presenter |
	presenter := self alphaPresenter.
	self select: 'Alpha' in: presenter.
	self
		assertAlphas: #( 'Alpha' 'next' 'Alpha' )
		allDimmedOutlining: #( #( 1 49 ) #( 101 103 ) )
		in: presenter.
	self select: 'next' in: presenter.
	self
		assertAlphas: #( 'Alpha' 'next' 'Alpha' )
		allDimmedOutlining: #( #( 50 100 ) )
		in: presenter
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testAlternatingBetweenTwoFilesThreeTimesKeepsOneSegmentPerDecorator [
	"Real window: showFile: Beta, Alpha, three times, with next selected in Alpha each time (decorators 4 then 3)."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			1 to: 3 do: [ :round |
					self select: 'next' in: presenter.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
					presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
					self assert: presenter decorators size equals: 4.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
					presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
					self assert: presenter decorators size equals: 3.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ] ]
]

{ #category : 'tests - file change' }
MMCCoveragePresenterEmphasisTest >> testChangingFileClearsAnEntityNotVisibleInTheNewFile [
	"File mode: used is not in the tree of Alpha.java, the selection is cleared and nothing is dimmed."

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
	self assert: presenter treePresenter selection selectedItem isNil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - file change' }
MMCCoveragePresenterEmphasisTest >> testChangingFileKeepsTheSelectedEntityButDimsNothingWhenItHasNoSegmentThere [
	"Whole model mode: Beta stays selected when showing Alpha.java, where it has no covered segment, so nothing is dimmed nor outlined; coming back to Beta.java dims every highlight and outlines Beta (42 to: 65)."

	| presenter |
	presenter := self betaPresenter.
	presenter wholeModelTogglePresenter state: true.
	self select: 'Beta' in: presenter.
	presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
	self
		assert: presenter treePresenter selection selectedItem name
		equals: 'Beta'.
	self assertAllOpaqueIn: presenter.
	presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 42 65 ) )
		in: presenter
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testChangingTheSelectionDoesNotRecomputeTheCoverage [
	"Only the colors are rebuilt: same coverage and plan objects, no other file computed."

	| presenter coverage plan |
	presenter := self betaPresenter.
	coverage := presenter fileCoverage.
	plan := presenter plan.
	self select: 'used' in: presenter.
	self select: 'Beta' in: presenter.
	presenter treePresenter unselectAll.
	self assert: presenter fileCoverage == coverage.
	self assert: presenter plan == plan.
	self assert:
		(presenter modelFiles coverageFor: presenter currentFile)
		== coverage.
	self assert: (presenter modelFiles summaryFor:
			 (self fileNamed: 'Gamma.java' of: presenter)) isNil
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testChangingTheSelectionKeepsTheText [

	| presenter text |
	presenter := self betaPresenter.
	text := presenter textPresenter text.
	self select: 'used' in: presenter.
	self assert: presenter textPresenter text equals: text
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testChangingTheSelectionRebuildsTheDecorators [
	| presenter before |
	presenter := self betaPresenter.
	before := presenter decorators.
	self select: 'used' in: presenter.
	self deny: (self sameDecorators: presenter decorators as: before)
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> testClearingTheSelectionClearsTheOutline [

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter treePresenter unselectAll.
	self assertAllOpaqueIn: presenter.
	self assert: presenter codePanel outlineColor isNil
]

{ #category : 'tests - deselection' }
MMCCoveragePresenterEmphasisTest >> testClickInTheTextOnAnEntityPutsItForward [

	| presenter used position |
	presenter := self betaPresenter.
	used := presenter plan segments detect: [ :each |
		        each isUncovered not and: [
			        each region entity name = 'used' ] ].
	position := used interval first + 4.
	presenter textSelectionChangedTo: (position to: position).
	self
		assert: presenter treePresenter selection selectedItem name
		equals: 'used'.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 66 108 ) )
		in: presenter
]

{ #category : 'tests - deselection' }
MMCCoveragePresenterEmphasisTest >> testClickInTheTextOnUncoveredCodeRestoresEveryAlpha [
	"Position 1 of Beta.java (package line) is outside every anchor: the tree selection is cleared."

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter textSelectionChangedTo: (1 to: 1).
	self assert: presenter treePresenter selection selectedItem isNil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testColorSchemeChangeWithAnEntitySelectedKeepsOneSegmentPerDecorator [
	"Real window: an override of the color of Method with next selected (outlined) rebuilds the palette and the highlights; no stale segment, also after a file switch."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self select: 'next' in: presenter.
			presenter colorScheme overrideAt: 'Method' put: Color red.
			self assert: presenter codePanel outlineMorphs size equals: 1.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter colorScheme overrideAt: 'Method' put: Color green.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testDimmedAlphaIsAQuarter [

	self assert: self alphaPresenter dimmedAlpha equals: 0.25
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testDimmedSegmentsKeepTheHueOfThePaletteColor [

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter plan segments
		with: presenter decorators
		do: [ :segment :decorator |
				| base dimmed |
				base := presenter palette colorForSegment: segment.
				dimmed := decorator highlightColor.
				self assert: (dimmed red closeTo: base red).
				self assert: (dimmed green closeTo: base green).
				self assert: (dimmed blue closeTo: base blue) ]
]

{ #category : 'tests - no covered segment' }
MMCCoveragePresenterEmphasisTest >> testEntityToApplyIsNilWithoutSelectionAndTheSelectedEntityOtherwise [

	| presenter used |
	presenter := self betaPresenter.
	self assert: presenter emphasizedEntityToApply isNil.
	used := self entityNamed: 'used' of: presenter.
	presenter selectEntityInTree: used.
	self assert: presenter emphasizedEntityToApply == used.
	presenter treePresenter unselectAll.
	self assert: presenter emphasizedEntityToApply isNil
]

{ #category : 'tests - no covered segment' }
MMCCoveragePresenterEmphasisTest >> testEntityWithoutAnchorDimsNothing [
	"Whole model mode: the class Orphan has no anchor, hence no covered segment in any file: nothing is dimmed."

	| presenter |
	presenter := self alphaPresenter.
	presenter wholeModelTogglePresenter state: true.
	self select: 'Orphan' in: presenter.
	self assert: presenter emphasizedEntityToApply isNil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - no covered segment' }
MMCCoveragePresenterEmphasisTest >> testEntityWithoutAnchorDimsNothingInAnotherFileToo [

	| presenter |
	presenter := self betaPresenter.
	presenter wholeModelTogglePresenter state: true.
	self select: 'Orphan' in: presenter.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - file change' }
MMCCoveragePresenterEmphasisTest >> testNavigatingThroughTheFilesNeverLeavesStaleDimming [

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter nextFile.
	presenter previousFile.
	presenter previousFile.
	self assert: presenter treePresenter selection selectedItem isNil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testNextAndPreviousFileKeepOneSegmentPerDecoratorWithAnEntitySelected [
	"Real window: the methods nextFile and previousFile and their two buttons, with next selected in Alpha.java then used selected in Beta.java."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self select: 'next' in: presenter.
			presenter nextFile.
			self assert: presenter currentFile basename equals: 'Beta.java'.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			self select: 'used' in: presenter.
			self assert: presenter codePanel outlineMorphs size equals: 1.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter previousFile.
			self assert: presenter currentFile basename equals: 'Alpha.java'.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			self select: 'next' in: presenter.
			presenter nextFileButton click.
			self assert: presenter currentFile basename equals: 'Beta.java'.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			self select: 'used' in: presenter.
			presenter previousFileButton click.
			self assert: presenter currentFile basename equals: 'Alpha.java'.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testNoHighlightIsAtFullAlphaWhileSelected [
	"Before: nothing selected, every highlight at the alpha 1.0 and no outline. Selecting used: no highlight at full alpha (used itself is dimmed), used is outlined."

	| presenter |
	presenter := self betaPresenter.
	self assertAllOpaqueIn: presenter.
	self select: 'used' in: presenter.
	self assert:
		((self alphasOf: presenter) noneSatisfy: [ :each | each = 1.0 ]).
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 66 108 ) )
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> testNothingIsOutlinedWithoutSelection [

	| presenter |
	presenter := self alphaPresenter.
	self assert: presenter codePanel outlineIntervals equals: #(  ).
	self assert: presenter codePanel outlineColor isNil
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testNothingSelectedLeavesEveryAlphaAtOne [

	| presenter |
	presenter := self alphaPresenter.
	self assert: presenter decorators size equals: 3.
	self assertAllOpaqueIn: presenter
]

{ #category : 'helpers' }
MMCCoveragePresenterEmphasisTest >> testOneDecoratorPerSegmentWhateverTheSelection [
	"One decorator per segment, with the Rubric interval (end exclusive) of the segment."

	| presenter |
	presenter := self betaPresenter.
	self
		assert: presenter decorators size
		equals: presenter plan segments size.
	self select: 'used' in: presenter.
	self
		assert: presenter decorators size
		equals: presenter plan segments size.
	self
		assert:
		(presenter decorators collect: [ :each | each interval ]) asArray
		equals: (presenter plan segments collect: [ :each |
				 self expectedRubricIntervalOf: each ]) asArray
]

{ #category : 'tests - no covered segment' }
MMCCoveragePresenterEmphasisTest >> testPackageWithoutCoveredSegmentDimsNothing [
	"The package demo has no anchor: selecting it (whole model mode) puts nothing forward."

	| presenter |
	presenter := self alphaPresenter.
	presenter wholeModelTogglePresenter state: true.
	presenter selectEntityInTree:
		(presenter model allWithType: FamixJavaPackage) anyOne.
	self
		assert: presenter treePresenter selection selectedItem name
		equals: 'demo'.
	self assert: presenter emphasizedEntityToApply isNil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - real window' }
MMCCoveragePresenterEmphasisTest >> testRealWindowClickOnAnEntityOfAnotherFileSwitchesTheFileAndPutsItForward [
	"Real Morphic window (closed at the end), whole model mode: a click on the row of the method used (Beta.java) shows Beta.java with used outlined and every highlight dimmed, once the deferred realignment of the tree selection has run (realignTreeSelectionOn: calls refreshEmphasis)."

	| presenter window rows source table |
	presenter := self alphaPresenter.
	[
		window := presenter open.
		presenter wholeModelTogglePresenter state: true.
		presenter treePresenter expandAll.
		table := presenter treePresenter adapter widget.
		source := table dataSource.
		rows := (1 to: source numberOfRows) collect: [ :each |
			        (source elementAt: each) data name ].
		table selectIndex: (rows indexOf: 'used').
		(Delay forMilliseconds: 300) wait.
		self assert: presenter currentFile basename equals: 'Beta.java'.
		self
			assert: presenter treePresenter selection selectedItem name
			equals: 'used'.
		self
			assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
			allDimmedOutlining: #( #( 66 108 ) )
			in: presenter ] ensure: [ window ifNotNil: [ window close ] ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterEmphasisTest >> testRealWindowClicksInTheTreeOfTheCurrentFileMoveTheEmphasis [
	"Real Morphic window (closed at the end) on Beta.java: a click on the row used, then on Beta, then the background (deselectAll of the table) outline used (66-108), then Beta (42-65), then nothing, every highlight being dimmed while a row is selected."

	| presenter window rows source table |
	presenter := self betaPresenter.
	[
		window := presenter open.
		presenter treePresenter expandAll.
		table := presenter treePresenter adapter widget.
		source := table dataSource.
		rows := (1 to: source numberOfRows) collect: [ :each |
			        (source elementAt: each) data name ].
		table selectIndex: (rows indexOf: 'used').
		self
			assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
			allDimmedOutlining: #( #( 66 108 ) )
			in: presenter.
		table selectIndex: (rows indexOf: 'Beta').
		self
			assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
			allDimmedOutlining: #( #( 42 65 ) )
			in: presenter.
		table deselectAll.
		self assertAllOpaqueIn: presenter ] ensure: [
		window ifNotNil: [ window close ] ]
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> testRealWindowOutlineMorphsFollowTheSelectionWithoutLeak [
	"Real window (closed at the end): the outline morphs of the code panel are exactly the intervals of the selection (and no RubPlainSegmentMorph is left on the widget) after the selection of Alpha (2 regions), of next, of nothing, and after 20 selections and file switches. Only the outline morphs are counted: the segments of the highlights are another matter."

	| presenter window |
	presenter := self alphaPresenter.
	[
		window := presenter open.
		self select: 'Alpha' in: presenter.
		self assert: presenter codePanel outlineMorphs size equals: 2.
		self
			assert: (presenter codePanel outlineMorphs collect: [ :each |
						 {
							 each firstIndex.
							 each lastIndex } ])
			equals: #( #( 1 50 ) #( 101 104 ) ).
		presenter codePanel outlineMorphs do: [ :each |
				self
					assert: each borderColor
					equals: presenter palette outlineColor.
				self assert: each color isTransparent ].
		self
			assert: presenter codePanel textWidget textArea segments size
			equals: presenter decorators size + 2.
		self select: 'next' in: presenter.
		self assert: presenter codePanel outlineMorphs size equals: 1.
		self
			assert: (self outlineSegmentsOnTheWidgetOf: presenter) size
			equals: 1.
		presenter treePresenter unselectAll.
		self assert: presenter codePanel outlineMorphs isEmpty.
		self assert: (self outlineSegmentsOnTheWidgetOf: presenter) isEmpty.
		presenter wholeModelTogglePresenter state: true.
		1 to: 20 do: [ :index |
				self
					select: (index even
							 ifTrue: [ 'Alpha' ]
							 ifFalse: [ 'used' ])
					in: presenter.
				self
					assert: (self outlineSegmentsOnTheWidgetOf: presenter) size
					equals: presenter codePanel outlineMorphs size.
				self
					assert: presenter codePanel outlineMorphs size
					equals: (index even
							 ifTrue: [ 2 ]
							 ifFalse: [ 1 ]) ] ] ensure: [
		window ifNotNil: [ window close ] ]
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testReentrantRebuildDuringTheSwitchLeavesTheFinalStateOfTheNewFile [
	"Probe, the number of refreshHighlights runs is not asserted: whatever the events fired in the middle of showFile: (the re-entrant rebuild with the plan of the old file), the final state is the one of the new file: one decorator per segment of its plan, each put once on the widget, and one outline morph per interval of the outline."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self select: 'next' in: presenter.
			presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
			self
				assert: presenter decorators size
				equals: presenter plan segments size.
			self
				assert: presenter codePanel outlineMorphs size
				equals: presenter codePanel outlineIntervals size.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testRefreshEmphasisAfterASilentSelectionChangeAppliesIt [
	"When the selected entity differs from the applied one, refreshEmphasis re-applies the colors (the synchronisation selects without echo)."

	| presenter |
	presenter := self betaPresenter.
	presenter synchronizingDo: [
		presenter selectEntityInTree:
			(self entityNamed: 'used' of: presenter) ].
	self assertAllOpaqueIn: presenter.
	presenter refreshEmphasis.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 66 108 ) )
		in: presenter
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testRefreshEmphasisAnswersWithoutErrorWhenNothingIsDisplayed [

	| presenter |
	presenter := self alphaPresenter.
	self shouldnt: [ presenter refreshEmphasis ] raise: Error
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testRefreshEmphasisWithASelectionKeepsTheDecorators [
	| presenter decorators alphas |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	decorators := presenter decorators.
	alphas := self alphasOf: presenter.
	presenter refreshEmphasis.
	presenter refreshEmphasis.
	self assert: (self sameDecorators: presenter decorators as: decorators).
	self assert: (self alphasOf: presenter) equals: alphas
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testRefreshEmphasisWithoutChangeKeepsTheDecorators [
	"Idempotent: nothing to change, the decorators are not rebuilt."

	| presenter decorators |
	presenter := self betaPresenter.
	decorators := presenter decorators.
	presenter refreshEmphasis.
	presenter refreshEmphasis.
	self assert: (self sameDecorators: presenter decorators as: decorators)
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testRefreshHighlightsGivesTheSameAlphasWithASelection [

	| presenter alphas |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	alphas := self alphasOf: presenter.
	presenter refreshHighlights.
	presenter refreshHighlights.
	self assert: (self alphasOf: presenter) equals: alphas.
	self
		assert: presenter decorators size
		equals: presenter plan segments size
]

{ #category : 'tests - file change' }
MMCCoveragePresenterEmphasisTest >> testReloadingTheCurrentFileKeepsTheEmphasis [
	"loadFile: (used after a change of inventory) keeps the visible selection and its emphasis."

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter loadFile: presenter currentFile.
	self
		assert: presenter treePresenter selection selectedItem name
		equals: 'used'.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 66 108 ) )
		in: presenter
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testReloadingTheSameFileWithAnEntitySelectedKeepsOneSegmentPerDecorator [
	"Real window: updateFileCoverage: with the very coverage of the file (and loadFile:) rebuilds everything. Real behaviour (probed): refreshTree clears the tree selection, so the outline is gone (0 morph) and the 3 decorators of Alpha.java are the 3 segments; selecting next again outlines it (1 morph, 4 segments). No segment is stale at any step."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self select: 'next' in: presenter.
			2 timesRepeat: [
					presenter updateFileCoverage: presenter fileCoverage.
					self assert: presenter decorators size equals: 3.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
					self assert: presenter codePanel outlineMorphs isEmpty.
					self select: 'next' in: presenter.
					self assert: presenter codePanel outlineMorphs size equals: 1.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ].
			presenter loadFile: presenter currentFile.
			self assert: presenter decorators size equals: 3.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testSelectedSegmentsAreTheDimmedPaletteColorAndTheOutlineIsThePaletteOutlineColor [
	"The fill of the selected entity is its palette color at dimmedAlpha (no longer at its own alpha); the selection is shown by the outline in the palette outline color."

	| presenter checked |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	checked := 0.
	presenter plan segments
		with: presenter decorators
		do: [ :segment :decorator |
				(segment isUncovered not and: [
					 segment region entity name = 'used' ]) ifTrue: [
						checked := checked + 1.
						self
							assert: decorator highlightColor
							equals: ((presenter palette colorForSegment: segment) alpha:
									 presenter dimmedAlpha) ] ].
	self assert: checked equals: 1.
	self
		assert: presenter codePanel outlineColor
		equals: presenter palette outlineColor
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testSelectingAMethodPutsItForwardAndDimsTheRest [
	"Beta.java: uncovered, Beta, used, uncovered; used is outlined (66 to: 108), every highlight (used too) is dimmed."

	| presenter |
	presenter := self betaPresenter.
	self assertAllOpaqueIn: presenter.
	self select: 'used' in: presenter.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 66 108 ) )
		in: presenter
]

{ #category : 'tests - deselection' }
MMCCoveragePresenterEmphasisTest >> testSelectingAgainAfterUnselectingDimsAgain [

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter treePresenter unselectAll.
	self select: 'used' in: presenter.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 66 108 ) )
		in: presenter
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> testSelectingAnEntityOfAnotherFileOutlinesItInTheNewFile [

	| presenter |
	presenter := self alphaPresenter.
	presenter wholeModelTogglePresenter state: true.
	self select: 'Alpha' in: presenter.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 1 49 ) #( 101 103 ) ).
	presenter treeSelectionChangedTo:
		(self entityNamed: 'used' of: presenter).
	self assert: presenter currentFile basename equals: 'Beta.java'.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 66 108 ) )
]

{ #category : 'tests - file change' }
MMCCoveragePresenterEmphasisTest >> testSelectingAnEntityOfAnotherFileSwitchesTheFileAndPutsItForward [
	"Whole model mode on Alpha.java, then the method used of Beta.java (notification of the tree selection, as in the file switch tests)."

	| presenter |
	presenter := self alphaPresenter.
	presenter wholeModelTogglePresenter state: true.
	presenter treeSelectionChangedTo: (self entityNamed: 'used' of: presenter).
	self assert: presenter currentFile basename equals: 'Beta.java'.
	self assert: presenter treePresenter selection selectedItem name equals: 'used'.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 66 108 ) )
		in: presenter
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testSelectingAndUnselectingTwentyTimesKeepsOneSegmentPerDecoratorInEachFile [
	"Real window: 20 select / unselect in Alpha.java (next, 1 outline morph) then in Beta.java (used, 1 outline morph)."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			1 to: 20 do: [ :index |
					self select: 'next' in: presenter.
					self assert: presenter codePanel outlineMorphs size equals: 1.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
					presenter treePresenter unselectAll.
					self assert: presenter codePanel outlineMorphs isEmpty.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ].
			presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
			1 to: 20 do: [ :index |
					self select: 'used' in: presenter.
					self assert: presenter codePanel outlineMorphs size equals: 1.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
					presenter treePresenter unselectAll.
					self assert: presenter codePanel outlineMorphs isEmpty.
					self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testSelectingAnotherEntityMovesTheEmphasis [

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	self select: 'Beta' in: presenter.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 42 65 ) )
		in: presenter
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testSelectingTheClassDimsItsMethod [

	| presenter |
	presenter := self betaPresenter.
	self select: 'Beta' in: presenter.
	self
		assertAlphas: #( #uncovered 'Beta' 'used' #uncovered )
		allDimmedOutlining: #( #( 42 65 ) )
		in: presenter
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> testSelectionOutlinesEveryRegionOfTheEntityMergedWhenAdjacent [
	"Alpha: (1 to: 49) and (101 to: 103) around next (50 to: 100): two outlines. next: one. Beta (42 to: 65) and used (66 to: 108) are different entities, adjacent but never merged."

	| presenter |
	presenter := self alphaPresenter.
	self select: 'Alpha' in: presenter.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 1 49 ) #( 101 103 ) ).
	self select: 'next' in: presenter.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 50 100 ) ).
	presenter := self betaPresenter.
	self select: 'Beta' in: presenter.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 42 65 ) ).
	self select: 'used' in: presenter.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 66 108 ) )
]

{ #category : 'tests - outline' }
MMCCoveragePresenterEmphasisTest >> testSwitchingFileClearsTheOutlineOfAnEntityWithoutSegmentThereAndUpdatesTheOthers [
	"Whole model: Beta selected and outlined (42 to: 65) in Beta.java, no outline in Alpha.java where it has no segment, outlined again on the way back."

	| presenter |
	presenter := self betaPresenter.
	presenter wholeModelTogglePresenter state: true.
	self select: 'Beta' in: presenter.
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 42 65 ) ).
	presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
	self assert: presenter codePanel outlineIntervals equals: #(  ).
	presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
	self
		assert: presenter codePanel outlineIntervals
		equals: #( #( 42 65 ) )
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testSwitchingFileThenOpeningTheLayersTabIsConsistent [
	"Real window: next selected in Alpha.java, switch to Beta.java (the Layers tab is not shown, nothing is computed there), then select the Layers tab: the code panel is still consistent, and after the tab refresh too; then back to the flat tab and to Alpha.java."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self select: 'next' in: presenter.
			presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
			presenter selectLayersTab.
			self assert: presenter isLayersTabSelected.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
			self select: 'next' in: presenter.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter selectFlatTab.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testSwitchingFileWithAnEntitySelectedLeavesNoStaleSegment [
	"Regression (real window): Alpha.java has 3 decorators; with next selected the widget holds them plus 1 outline morph. Showing Beta.java (4 decorators) used to leave 5 segments: the text change fires selection events, the re-entrant refresh added segments of the OLD plan which nobody tracked. next is not visible in Beta.java, so the selection is cleared (no outline): 4 segments for 4 decorators. Back to Alpha.java: 3 for 3."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert: presenter decorators size equals: 3.
			self select: 'next' in: presenter.
			self assert: presenter decorators size equals: 3.
			self assert: presenter codePanel outlineMorphs size equals: 1.
			self assert: (self segmentsOfTheWidgetOf: presenter) size equals: 4.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
			self assert: presenter decorators size equals: 4.
			self assert: presenter codePanel outlineMorphs isEmpty.
			self assert: (self segmentsOfTheWidgetOf: presenter) size equals: 4.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
			self assert: (self segmentsOfTheWidgetOf: presenter) size equals: 3.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'tests - deselection' }
MMCCoveragePresenterEmphasisTest >> testTreeSelectionChangedToNilRestoresEveryAlpha [
	"The notification of a tree selection change to nothing is what the tree sends on a click on the background."

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter treePresenter unselectAll.
	presenter treeSelectionChangedTo: nil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - cost' }
MMCCoveragePresenterEmphasisTest >> testTwoUncoveredSegmentsOfTheSameColorGetEqualDimmedColors [
	"Beta.java, 'used' selected: the two uncovered segments have the same palette color and, dimmed, get equal colors (the dimmed colors are memoized by equality, not by identity), at dimmedAlpha."

	| presenter file uncovered |
	presenter := self alphaPresenter.
	file := presenter modelFiles files detect: [ :each |
		        each basename = 'Beta.java' ].
	presenter showFile: file.
	presenter treeFilter: #all.
	presenter selectEntityInTree:
		(presenter plan segments detect: [ :each |
			 each isUncovered not and: [ each region entity name = 'used' ] ])
			region entity.
	uncovered := (presenter plan segments
		              with: presenter decorators asArray
		              collect: [ :segment :decorator |
				              segment isUncovered
					              ifTrue: [ decorator highlightColor ]
					              ifFalse: [ nil ] ]) reject: #isNil.
	self assert: uncovered size equals: 2.
	self assert: uncovered first equals: uncovered last.
	self assertAlpha: uncovered first alpha isDimmedFor: presenter
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testUncoveredSegmentsAreDimmedWhileAnEntityIsSelected [
	| presenter alphas |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	alphas := self alphasOf: presenter.
	self assertAlpha: alphas first isDimmedFor: presenter.
	self assertAlpha: alphas last isDimmedFor: presenter
]

{ #category : 'tests' }
MMCCoveragePresenterEmphasisTest >> testUncoveredZonesGetEqualDimmedColors [
	"Both uncovered zones of Beta.java have the same color, so the same dimmed color."

	| presenter decorators |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	decorators := presenter decorators.
	self assert: decorators first highlightColor equals: decorators last highlightColor
]

{ #category : 'tests - deselection' }
MMCCoveragePresenterEmphasisTest >> testUnselectingTheTreeRestoresEveryAlphaToOne [
	"A click on the background of the tree does treePresenter unselectAll."

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter treePresenter unselectAll.
	self assert: presenter treePresenter selection selectedItem isNil.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - deselection' }
MMCCoveragePresenterEmphasisTest >> testUnselectingTwiceKeepsEveryAlphaAtOne [

	| presenter |
	presenter := self betaPresenter.
	self select: 'used' in: presenter.
	presenter treePresenter unselectAll.
	presenter treePresenter unselectAll.
	self assertAllOpaqueIn: presenter
]

{ #category : 'tests - segments after a file switch' }
MMCCoveragePresenterEmphasisTest >> testZoomThenFileSwitchWithAnEntitySelectedKeepsOneSegmentPerDecorator [
	"Real window: zoom 150 with next selected, then a file switch and back."

	| presenter |
	presenter := self alphaPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self select: 'next' in: presenter.
			presenter codePanel zoomPercent: 150.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			presenter showFile: (self fileNamed: 'Beta.java' of: presenter).
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter.
			self select: 'used' in: presenter.
			presenter showFile: (self fileNamed: 'Alpha.java' of: presenter).
			self assert: presenter codePanel zoomPercent equals: 150.
			self assertSegmentsAreDecoratorsPlusOutlineOf: presenter ]
]

{ #category : 'helpers - segments' }
MMCCoveragePresenterEmphasisTest >> withOpenWindowOf: aPresenter do: aBlock [
	"Open aPresenter in a real window, evaluate aBlock with the window and always close it, through this own reference only. The number of SpWindow is checked to be back to what it was."

	| window windowsBefore |
	World ifNil: [ self skip: 'UI test: needs a World' ].
	windowsBefore := World submorphs count: [ :each |
		                 each isKindOf: SpWindow ].
	window := aPresenter open.
	[ aBlock value: window ] ensure: [ window ifNotNil: [ window close ] ].
	self
		assert: (World submorphs count: [ :each | each isKindOf: SpWindow ])
		equals: windowsBefore
]
