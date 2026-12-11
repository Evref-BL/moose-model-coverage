"
UI tests (outside the CI, real windows) of the Layers tab of the Source text panel of MMCCoveragePresenter: Flat/Layers notebook, lazy refresh, rebuild keys, clicks on the layers, preserved Rubric decorations. The windows are always closed by the test that opens them, and only those.
"
Class {
	#name : 'MMCCoveragePresenterLayersTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'model',
		'entities',
		'presenters'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> add: anEntityClass named: aName on: aFileName from: start to: end [

	| entity anchor |
	entity := anEntityClass new.
	entity name: aName.
	model add: entity.
	anchor := FamixJavaIndexedFileAnchor new.
	anchor fileName: aFileName.
	anchor startPos: start.
	anchor endPos: end.
	model add: anchor.
	entity sourceAnchor: anchor.
	entities at: aName put: entity.
	^ entity
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> alphasOf: aPresenter [

	^ (aPresenter decorators collect: [ :each |
		   each highlightColor alpha ]) asArray
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTest >> assertMethodBOutlinedAndEverythingDimmedIn: aPresenter [
	"B.java: methodB is (10 to: 40); it is put forward by the outline while every highlight (its own too) is dimmed, none at full alpha."

	| alphas |
	alphas := self alphasOf: aPresenter.
	self assert: alphas notEmpty.
	self assert: (alphas noneSatisfy: [ :each | each = 1.0 ]).
	self assert: (alphas allSatisfy: [ :each |
			 (each - aPresenter dimmedAlpha) abs < 0.01 ]).
	self
		assert: aPresenter codePanel outlineIntervals
		equals: #( #( 10 40 ) ).
	self
		assert: aPresenter codePanel outlineColor
		equals: aPresenter palette outlineColor
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> clickAt: aGlobalPoint [
	"Dispatch through the hand a synthetic press and release of the left button at aGlobalPoint, then let Morphic run."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aGlobalPoint
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue).
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: aGlobalPoint
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue).
	self waitUpTo: 400 until: [ false ]
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> emptyPointOfRuler: aRuler [
	"A pixel of the flame that is neither on the handle nor on a rectangle."

	| bounds |
	bounds := aRuler bounds.
	bounds top truncated + 2 to: bounds bottom truncated - 2 by: 3 do: [
			:y |
			bounds left truncated + 1 to: bounds right truncated - 1 do: [ :x |
					| point |
					point := x @ y.
					((aRuler isOverResizeHandle: point) not and: [
						 (aRuler frameAtPoint: point) isNil ]) ifTrue: [ ^ point ] ] ].
	^ self fail: 'no empty pixel in the flame'
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> fileNamed: aBaseName of: aPresenter [

	^ aPresenter modelFiles files detect: [ :each |
		  each basename = aBaseName ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> frameColorOf: aName in: aPresenter [
	"The color of the first frame of the entity named aName in the flame diagram."
	| ruler |
	ruler := aPresenter layersPresenter flameRuler.
	^ ruler colorOf: (ruler layout framesOf: (entities at: aName)) first
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> guarded: aBlock [
	"Evaluate aBlock; a watchdog process raises an error in the test process after 30 s (a real window must never block the test runner), and is always terminated."

	| watchdog testProcess |
	testProcess := Processor activeProcess.
	watchdog := [
		            (Delay forSeconds: 30) wait.
		            testProcess signalException:
			            (Error new messageText:
				             'real window test did not finish within 30 s') ]
		            forkAt: Processor userInterruptPriority.
	^ [ aBlock value ] ensure: [ watchdog terminate ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> layersKeyOf: aPresenter [

	^ aPresenter instVarNamed: 'layersKey'
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> newPresenter [
	"Not opened presenter on the inventory of the model (A.java shown), closed in tearDown."

	^ presenters add: (MMCCoveragePresenter forModel: model)
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> outlineSegmentCountOf: aPresenter [
	"Number of outline segments held by the text widget of the code panel."

	^ (aPresenter codePanel textWidget textArea segments select: [ :each |
		   each isKindOf: RubPlainSegmentMorph ]) size
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> rubricSegmentCountOf: aPresenter [
	"Number of decorations held by the Rubric text area of the flat view."

	^ aPresenter textPresenter adapter widget textArea segments size
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> selectMethodBByClickIn: aPresenter ruler: aRuler window: aWindow [
	"Click the rectangle of methodB in the flame."

	| frame |
	frame := aRuler frames detect: [ :each |
		         each entity == (entities at: 'methodB') ].
	aWindow adapter widget comeToFront.
	self clickAt: (aRuler boundsOf: frame) center
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> setUp [
	"A temporary folder and a FamixJava model rooted in it: a/A.java (100 characters, the method onlyInA 1-50), b/B.java (120 characters, the class ClassB 1-90 holding the method methodB 10-40), c/C.java (referenced but absent: unreadable) and d/D.java (empty, referenced by the class ClassD)."

	super setUp.
	folder := FileLocator temp / ('mmc-layers-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference.
	entities := Dictionary new.
	presenters := OrderedCollection new.
	self writeText: (String new: 100 withAll: $x) to: 'a/A.java'.
	self writeText: (String new: 120 withAll: $y) to: 'b/B.java'.
	self writeText: '' to: 'd/D.java'.
	self
		add: FamixJavaMethod
		named: 'onlyInA'
		on: 'a/A.java'
		from: 1
		to: 50.
	self
		add: FamixJavaClass
		named: 'ClassB'
		on: 'b/B.java'
		from: 1
		to: 90.
	self
		add: FamixJavaMethod
		named: 'methodB'
		on: 'b/B.java'
		from: 10
		to: 40.
	self
		add: FamixJavaClass
		named: 'ClassC'
		on: 'c/C.java'
		from: 1
		to: 10.
	self
		add: FamixJavaClass
		named: 'ClassD'
		on: 'd/D.java'
		from: 1
		to: 10
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> showLayersOfB [
	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	^ presenter
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> sourceTextTitleMorphsIn: aWindowMorph [
	"The framed morphs of the window whose label is exactly the title of the source panel."

	^ (aWindowMorph allMorphs select: [ :each |
		   each isKindOf: SpMorphicFrameLayoutMorph ]) select: [ :each |
		  each label asString = 'Source text' ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> systemWindowCount [

	^ World submorphs count: [ :each | each isSystemWindow ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> tearDown [
	"Close the windows of the presenters of the test only, forget the schemes of the models and delete the temporary folder."

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ] ].
	MMCColorSchemeRegistry removeFor: model.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testAChangeMadeOnFlatIsAppliedWhenTheLayersTabIsSelected [
	"Nothing is computed while Flat is selected; the next selection of the Layers tab rebuilds from the new settings."
	| presenter geometry before |
	presenter := self showLayersOfB.
	geometry := presenter layersPresenter flameRuler geometry.
	before := self frameColorOf: 'methodB' in: presenter.
	presenter selectFlatTab.
	presenter colorScheme overrideAt: 'Method' put: (Color r: 0.9 g: 0.1 b: 0.1).
	presenter colorScheme hideType: 'Class'.
	self assert: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	self assert: (self layersKeyOf: presenter) isNil.
	presenter selectLayersTab.
	self deny: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	self assert: presenter layersPresenter flameRuler geometry bandCount equals: 1.
	self deny: (self frameColorOf: 'methodB' in: presenter) equals: before.
	self assert: presenter isLayersKeyCurrent.
	self assert: presenter layersPresenter summaryTexts equals: presenter layeredSummaryRows
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testAThemeChangedOnFlatIsAppliedWhenTheLayersTabIsSelected [
	| presenter geometry |
	presenter := self showLayersOfB.
	geometry := presenter layersPresenter flameRuler geometry.
	presenter selectFlatTab.
	presenter applyTheme: (presenter theme = #dark ifTrue: [ #light ] ifFalse: [ #dark ]).
	self assert: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	presenter selectLayersTab.
	self deny: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	self
		assert: (self frameColorOf: 'ClassB' in: presenter)
		equals: (presenter palette colorForType: 'Class' depth: 0)
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testApplyingAThemeWithTheLayersShownUpdatesTheColorsAndTheFrames [
	| presenter geometry first second |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter applyTheme: #light.
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	first := self frameColorOf: 'ClassB' in: presenter.
	self assert: first equals: (presenter palette colorForType: 'Class' depth: 0).
	presenter applyTheme: #dark.
	self deny: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	second := self frameColorOf: 'ClassB' in: presenter.
	self deny: second equals: first.
	self assert: second equals: (presenter palette colorForType: 'Class' depth: 0).
	self assert: presenter layersPresenter flameRuler layout notNil.
	self assert: presenter layersPresenter summaryTexts equals: presenter layeredSummaryRows.
	presenter applyTheme: #light.
	self assert: (self frameColorOf: 'ClassB' in: presenter) equals: first
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testChangingTheColorSchemeRebuildsTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	key := self layersKeyOf: presenter.
	presenter colorScheme overrideAt: 'Method' put: Color red.
	self
		deny: (self layersKeyOf: presenter) second
		identicalTo: key second.
	self
		deny: presenter layersPresenter flameRuler geometry
		identicalTo: geometry.
	self
		assert: (self layersKeyOf: presenter) second
		identicalTo: presenter palette
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testChangingTheFileWhileOnFlatIsTakenIntoAccountWhenGoingToLayers [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: (self layersKeyOf: presenter) isNil.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter flameRuler geometry bandCount
		equals: 2.
	self
		assert: (self layersKeyOf: presenter) first
		identicalTo: (presenter instVarNamed: 'fileCoverage')
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testChangingTheFileWhileOnLayersRebuildsTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	key := self layersKeyOf: presenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self
		deny: presenter layersPresenter flameRuler geometry
		identicalTo: geometry.
	self deny: (self layersKeyOf: presenter) first identicalTo: key first.
	self
		assert: (self layersKeyOf: presenter) first
		identicalTo: (presenter instVarNamed: 'fileCoverage').
	self
		assert: presenter layersPresenter flameRuler geometry bandCount
		equals: 2
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> testClearEntitySelectionWithNothingSelectedDoesNotRaise [
	"Not opened presenter: no selection, so nothing to do."

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self shouldnt: [ presenter clearEntitySelection ] raise: Error.
	self assert: presenter treePresenter selection selectedItem isNil
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testEmptyFileDoesNotRaise [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter showFile: (self fileNamed: 'D.java' of: presenter).
	presenter refreshLayers.
	presenter refreshHighlights.
	self assert: presenter isLayersTabSelected.
	presenter selectFlatTab.
	presenter showFile: (self fileNamed: 'A.java' of: presenter).
	presenter selectLayersTab.
	self assert: presenter layersPresenter flameRuler geometry notNil
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testFlatIsSelectedByDefault [

	| presenter |
	presenter := self newPresenter.
	self assert: presenter notebookPresenter selectedPageIndex equals: 1.
	self deny: presenter isLayersTabSelected
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testFlatPageProvidesTheSameTextPresenter [

	| presenter text |
	presenter := self newPresenter.
	text := presenter textPresenter.
	self
		assert:
		presenter notebookPresenter pages first presenterProvider value
		identicalTo: presenter codePanel.
	self
		assert:
			presenter notebookPresenter pages first presenterProvider value
				textPresenter
		identicalTo: text.
	self
		assert:
		presenter notebookPresenter pages second presenterProvider value
		identicalTo: presenter layersPresenter
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testFrameTitleOfTheSourceTextPanelIsUnchanged [

	self assert: (self newPresenter panelTitles includes: 'Source text')
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testGeometryOfTheTabHasOneBandPerNestingLevelOfTheFile [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter flameRuler geometry bandCount
		equals: 1.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self
		assert: presenter layersPresenter flameRuler geometry bandCount
		equals: 2.
	self
		assert:
		presenter layersPresenter flameRuler geometry rectangles size
		equals: 2
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testGoingBackToAReadableFileAfterAnUnreadableOneRebuilds [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: presenter layersPresenter flameRuler geometry notNil.
	self
		assert: presenter layersPresenter flameRuler geometry bandCount
		equals: 2
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testHidingATypeRebuildsTheGeometry [

	| presenter geometry |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	self assert: geometry bandCount equals: 2.
	presenter colorScheme hideType: 'Method'.
	self
		deny: presenter layersPresenter flameRuler geometry
		identicalTo: geometry.
	self
		assert: presenter layersPresenter flameRuler geometry bandCount
		equals: 1.
	self
		assert: (self layersKeyOf: presenter) first
		identicalTo: (presenter instVarNamed: 'fileCoverage')
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testHidingATypeWithTheLayersShownUpdatesTheFramesTheLegendAndTheSummary [
	| presenter rowsBefore names |
	presenter := self showLayersOfB.
	rowsBefore := presenter layersPresenter summaryTexts.
	self assert: (presenter layersPresenter flameRuler layout framesOf: (entities at: 'ClassB')) notEmpty.
	presenter colorScheme hideType: 'Class'.
	self assert: (presenter layersPresenter flameRuler layout framesOf: (entities at: 'ClassB')) isEmpty.
	self assert: (presenter layersPresenter flameRuler layout framesOf: (entities at: 'methodB')) notEmpty.
	names := presenter layersPresenter legendMorph typeEntries collect: [ :each | each key ].
	self deny: (names includes: 'Class').
	self assert: (names includes: 'Method').
	self assert: presenter layersPresenter summaryTexts equals: presenter layeredSummaryRows.
	self deny: presenter layersPresenter summaryTexts equals: rowsBefore.
	presenter colorScheme showType: 'Class'.
	self assert: (presenter layersPresenter flameRuler layout framesOf: (entities at: 'ClassB')) notEmpty.
	self assert: ((presenter layersPresenter legendMorph typeEntries collect: [ :each | each key ]) includes: 'Class').
	"The model row depends on the files computed so far: only the row of the file is back as it was"
	self assert: presenter layersPresenter summaryTexts last equals: rowsBefore last
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testInvalidateLayersMakesTheNextRefreshRebuildTheGeometry [
	| presenter geometry |
	presenter := self showLayersOfB.
	geometry := presenter layersPresenter flameRuler geometry.
	presenter refreshLayers.
	self assert: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	presenter invalidateLayers.
	self deny: presenter isLayersKeyCurrent.
	self assert: (self layersKeyOf: presenter) isNil.
	presenter refreshLayers.
	self deny: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	self assert: presenter isLayersKeyCurrent
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testLayerClickedDoesNotRebuildTheGeometry [

	| presenter geometry |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	presenter layerClicked: (entities at: 'methodB').
	self
		assert: presenter layersPresenter flameRuler geometry
		identicalTo: geometry
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testLayerClickedMovesTheEmphasisFromOneEntityToAnother [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	presenter layerClicked: (entities at: 'methodB').
	presenter layerClicked: (entities at: 'ClassB').
	self
		assert: presenter treePresenter selection selectedItem
		identicalTo: (entities at: 'ClassB').
	self
		assert: presenter layersPresenter flameRuler emphasizedEntity
		identicalTo: (entities at: 'ClassB')
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTest >> testLayerClickedSelectsTheEntityInTheTreeAndPutsItForward [
	"Put forward = outlined in the text (10 to: 40), every highlight dimmed."

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	presenter layerClicked: (entities at: 'methodB').
	self
		assert: presenter treePresenter selection selectedItem
		identicalTo: (entities at: 'methodB').
	self
		assert: presenter emphasizedEntityToApply
		identicalTo: (entities at: 'methodB').
	self
		assert: presenter layersPresenter flameRuler emphasizedEntity
		identicalTo: (entities at: 'methodB').
	self assertMethodBOutlinedAndEverythingDimmedIn: presenter
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testLayersPresenterCallbackIsLayerClicked [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	(presenter layersPresenter flameRuler instVarNamed: 'selectionAction')
		value: (entities at: 'methodB').
	self
		assert: presenter treePresenter selection selectedItem
		identicalTo: (entities at: 'methodB')
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testMetricsOfTheTabAreTheLayeredSummaryText [
	"The summary table of the tab shows the rows of the presenter (Layered coverage, Current file)."

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter summaryTexts
		equals: presenter layeredSummaryRows.
	self assert: presenter layeredSummaryRows isNotEmpty.
	self
		assert: (presenter layersPresenter summaryTexts collect: #first)
		equals: #( 'Layered coverage' 'Current file' ).
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self
		assert: presenter layersPresenter summaryTexts
		equals: presenter layeredSummaryRows
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testMorphDimmedAlphaFollowsThePresenter [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter flameRuler dimmedAlpha
		equals: presenter dimmedAlpha
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testNotebookHasTheFlatAndTheLayersPages [
	"The notebook has two pages: the flat text and the layers over the source text."

	| presenter |
	presenter := self newPresenter.
	self
		assert:
			(presenter notebookPresenter pages collect: [ :each | each title ])
				asArray
		equals: #( 'Flat' 'Layers' )
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testNotebookIsInThePresentersOfTheLayout [

	| presenter |
	presenter := self newPresenter.
	self assert:
		(presenter presenters includes: presenter notebookPresenter)
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testOverridingAColorWithTheLayersShownRebuildsTheFramesAndTheLegend [
	| presenter before geometry legend |
	presenter := self showLayersOfB.
	geometry := presenter layersPresenter flameRuler geometry.
	before := self frameColorOf: 'methodB' in: presenter.
	presenter colorScheme overrideAt: 'Method' put: (Color r: 0.1 g: 0.2 b: 0.9).
	self deny: presenter layersPresenter flameRuler geometry identicalTo: geometry.
	self deny: (self frameColorOf: 'methodB' in: presenter) equals: before.
	self
		assert: (self frameColorOf: 'methodB' in: presenter)
		equals: (presenter palette colorForType: 'Method' depth: 1).
	legend := presenter layersPresenter legendMorph typeEntries.
	self
		assert: (legend detect: [ :each | each key = 'Method' ]) value
		equals: (presenter palette colorForType: 'Method' depth: 0)
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> testRealWindowBackgroundClickClearsTheSelectionAndTheEmphasis [
	"After a rectangle click, a click on an empty pixel of the flame clears the tree selection, the emphasis of the flame, the outline, the details text and brings the highlights back to their original alphas."

	| presenter ruler originalAlphas |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			ruler := presenter layersPresenter flameRuler.
			originalAlphas := self alphasOf: presenter.
			self selectMethodBByClickIn: presenter ruler: ruler window: window.
			self assertMethodBOutlinedAndEverythingDimmedIn: presenter.
			self assert: presenter detailsPresenter text isEmpty not.
			self assert: (self outlineSegmentCountOf: presenter) > 0.
			self clickAt: (self emptyPointOfRuler: ruler).
			self assert: presenter treePresenter selection selectedItem isNil.
			self assert: ruler emphasizedEntity isNil.
			self assert: presenter codePanel outlineIntervals isEmpty.
			self assert: (self outlineSegmentCountOf: presenter) equals: 0.
			self assert: presenter detailsPresenter text asString isEmpty.
			self assert: (self alphasOf: presenter) equals: originalAlphas.
			self assert: (self alphasOf: presenter) notEmpty.
			self assert: ((self alphasOf: presenter) noneSatisfy: [ :each |
					 (each - presenter dimmedAlpha) abs < 0.01 ]) ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTest >> testRealWindowClickOnARectangleSelectsItsEntityAndPutsItForward [
	"A click on a frame of the flame ruler selects its entity; it is outlined in the text and every highlight is dimmed."

	| presenter ruler frame |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			ruler := presenter layersPresenter flameRuler.
			frame := ruler frames detect: [ :each |
				         each entity == (entities at: 'methodB') ].
			window adapter widget comeToFront.
			self clickAt: (ruler boundsOf: frame) center.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'methodB').
			self
				assert: ruler emphasizedEntity
				identicalTo: (entities at: 'methodB').
			self assertMethodBOutlinedAndEverythingDimmedIn: presenter ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowClickOnTheClassRectangleSelectsTheClass [

	| presenter ruler frame |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			ruler := presenter layersPresenter flameRuler.
			frame := ruler frames detect: [ :each |
				         each entity == (entities at: 'ClassB') ].
			window adapter widget comeToFront.
			self clickAt: (ruler boundsOf: frame) center.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'ClassB').
			self
				assert: ruler emphasizedEntity
				identicalTo: (entities at: 'ClassB') ]
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> testRealWindowClickOnTheScrollbarRulerDoesNotClearTheSelection [

	| presenter ruler scrollbar |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			ruler := presenter layersPresenter flameRuler.
			self selectMethodBByClickIn: presenter ruler: ruler window: window.
			scrollbar := presenter layersPresenter scrollbarRuler scrollbar.
			self clickAt: scrollbar bounds center.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'methodB').
			self
				assert: ruler emphasizedEntity
				identicalTo: (entities at: 'methodB').
			self assertMethodBOutlinedAndEverythingDimmedIn: presenter ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowFlatLayersFlatKeepsTheRubricDecorations [

	| presenter segments decorators alphas |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			segments := self rubricSegmentCountOf: presenter.
			decorators := presenter decorators.
			alphas := self alphasOf: presenter.
			self assert: segments > 0.
			presenter selectLayersTab.
			self waitUpTo: 500 until: [ false ].
			self
				assert: (self rubricSegmentCountOf: presenter)
				equals: segments.
			presenter selectFlatTab.
			self waitUpTo: 500 until: [ false ].
			self
				assert: (self rubricSegmentCountOf: presenter)
				equals: segments.
			self assert: presenter decorators size equals: decorators size.
			self assert: (self alphasOf: presenter) equals: alphas.
			self assert: presenter textPresenter adapter widget isInWorld ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowFrameTitleStaysSourceTextOnBothTabs [

	| presenter |
	presenter := self newPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| titles |
			titles := self sourceTextTitleMorphsIn: window adapter widget.
			self assert: titles size equals: 1.
			presenter selectLayersTab.
			self waitUpTo: 500 until: [ false ].
			titles := self sourceTextTitleMorphsIn: window adapter widget.
			self assert: titles size equals: 1.
			self assert:
				titles first top < presenter notebookPresenter adapter widget top ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowMetricsAndGeometryAreShownInTheLayersTab [
	"The summary table and the flame diagram belong to the Layers page."

	| presenter ruler |
	presenter := self newPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			self
				assert: presenter layersPresenter summaryTexts
				equals: presenter layeredSummaryRows.
			self assert:
				(presenter layersPresenter summaryPresenters allSatisfy: [ :cells |
					 cells allSatisfy: [ :each | each adapter widget isInWorld ] ]).
			ruler := presenter layersPresenter flameRuler.
			self assert: ruler isInWorld.
			self assert: ruler extent > (0 @ 0) ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowOpensOnFlatAndLayersWaitsForItsTab [

	| presenter |
	presenter := self newPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self deny: presenter isLayersTabSelected.
			self assert: (self layersKeyOf: presenter) isNil.
			presenter selectLayersTab.
			self waitUpTo: 1000 until: [ (self layersKeyOf: presenter) notNil ].
			self assert: (self layersKeyOf: presenter) notNil.
			self assert: presenter layersPresenter flameRuler geometry notNil ]
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> testRealWindowRectangleClickAfterTheResetSelectsAgain [

	| presenter ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			ruler := presenter layersPresenter flameRuler.
			self selectMethodBByClickIn: presenter ruler: ruler window: window.
			self clickAt: (self emptyPointOfRuler: ruler).
			self assert: presenter treePresenter selection selectedItem isNil.
			self selectMethodBByClickIn: presenter ruler: ruler window: window.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'methodB').
			self
				assert: ruler emphasizedEntity
				identicalTo: (entities at: 'methodB').
			self assertMethodBOutlinedAndEverythingDimmedIn: presenter ]
]

{ #category : 'tests - background click' }
MMCCoveragePresenterLayersTest >> testRealWindowSecondBackgroundClickIsANoOp [

	| presenter ruler selectionChanges alphas |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			ruler := presenter layersPresenter flameRuler.
			self selectMethodBByClickIn: presenter ruler: ruler window: window.
			self clickAt: (self emptyPointOfRuler: ruler).
			selectionChanges := 0.
			presenter treePresenter whenSelectionChangedDo: [
				selectionChanges := selectionChanges + 1 ].
			alphas := self alphasOf: presenter.
			self clickAt: (self emptyPointOfRuler: ruler).
			self assert: selectionChanges equals: 0.
			self assert: (self alphasOf: presenter) equals: alphas.
			self assert: presenter treePresenter selection selectedItem isNil.
			self assert: ruler emphasizedEntity isNil.
			self assert: (self outlineSegmentCountOf: presenter) equals: 0 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTest >> testRealWindowSelectionOnLayersIsKeptWhenBackOnFlat [

	| presenter alphasOnLayers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			presenter layerClicked: (entities at: 'methodB').
			alphasOnLayers := self alphasOf: presenter.
			presenter selectFlatTab.
			self waitUpTo: 300 until: [ false ].
			self assert: (self alphasOf: presenter) equals: alphasOnLayers.
			self assertMethodBOutlinedAndEverythingDimmedIn: presenter.
			"The Rubric text area holds one decoration per highlight PLUS one per outline morph (the outline is a RubPlainSegmentMorph added to the same segments): one outline interval here, so decorators + 1."
			self
				assert: (self rubricSegmentCountOf: presenter)
				equals:
				presenter decorators size + presenter codePanel outlineMorphs size ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowTheTreeSelectionMovesTheEmphasisOfTheLayers [

	| presenter morph |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			morph := presenter layersPresenter flameRuler.
			presenter selectEntityInTree: (entities at: 'methodB').
			self
				assert: morph emphasizedEntity
				identicalTo: (entities at: 'methodB').
			presenter treePresenter unselectAll.
			self waitUpTo: 300 until: [ morph emphasizedEntity isNil ].
			self assert: morph emphasizedEntity isNil ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowUnreadableFileOnLayersTabDoesNotRaise [

	| presenter |
	presenter := self newPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			presenter showFile: (self fileNamed: 'C.java' of: presenter).
			self waitUpTo: 300 until: [ false ].
			self assert: presenter layersPresenter flameRuler geometry isNil.
			presenter showFile: (self fileNamed: 'D.java' of: presenter).
			self waitUpTo: 300 until: [ false ].
			self assert: presenter isLayersTabSelected ]
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testRefreshLayersAgainKeepsTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	key := self layersKeyOf: presenter.
	presenter refreshLayers.
	presenter refreshLayers.
	self
		assert: presenter layersPresenter flameRuler geometry
		identicalTo: geometry.
	self assert: (self layersKeyOf: presenter) identicalTo: key
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testRefreshLayersAlwaysRefreshesTheMetrics [
	"The metrics are refreshed even when the geometry is kept."

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter layersPresenter showSummaryRows: #(  ).
	self
		assert: presenter layersPresenter summaryTexts first last
		equals: ''.
	presenter refreshLayers.
	self
		assert: presenter layersPresenter summaryTexts
		equals: presenter layeredSummaryRows
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testRefreshLayersDoesNothingWhileFlatIsSelected [

	| presenter |
	presenter := self newPresenter.
	self assert: (self layersKeyOf: presenter) isNil.
	presenter refreshLayers.
	presenter refreshHighlights.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: (self layersKeyOf: presenter) isNil.
	self assert: presenter layersPresenter flameRuler geometry isNil
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSelectLayersTabThenFlatTab [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	self assert: presenter isLayersTabSelected.
	self assert: presenter notebookPresenter selectedPageIndex equals: 2.
	presenter selectFlatTab.
	self deny: presenter isLayersTabSelected.
	self assert: presenter notebookPresenter selectedPageIndex equals: 1
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSelectingTheLayersTabBuildsTheGeometry [

	| presenter geometry coverage |
	presenter := self newPresenter.
	presenter selectLayersTab.
	coverage := presenter instVarNamed: 'fileCoverage'.
	geometry := presenter layersPresenter flameRuler geometry.
	self assert: geometry notNil.
	self assert: geometry profile identicalTo: coverage layerProfile.
	self
		assert: (self layersKeyOf: presenter) first
		identicalTo: coverage.
	self
		assert: (self layersKeyOf: presenter) second
		identicalTo: presenter palette
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testSelectingTheLayersTabOnAnUnreadableFileDoesNotRaise [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	presenter selectLayersTab.
	self assert: presenter isLayersTabSelected.
	self assert: presenter layersPresenter flameRuler geometry isNil
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSelectionAloneDoesNotChangeTheKeyNorTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	key := self layersKeyOf: presenter.
	presenter selectEntityInTree: (entities at: 'methodB').
	self assert: (self layersKeyOf: presenter) identicalTo: key.
	self
		assert: presenter layersPresenter flameRuler geometry
		identicalTo: geometry.
	presenter selectEntityInTree: (entities at: 'ClassB').
	self assert: (self layersKeyOf: presenter) identicalTo: key.
	self
		assert: presenter layersPresenter flameRuler geometry
		identicalTo: geometry
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSelectionMovesTheEmphasisOfTheLayers [

	| presenter morph |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	morph := presenter layersPresenter flameRuler.
	self assert: morph emphasizedEntity isNil.
	presenter selectEntityInTree: (entities at: 'methodB').
	self
		assert: morph emphasizedEntity
		identicalTo: (entities at: 'methodB').
	presenter selectEntityInTree: (entities at: 'ClassB').
	self
		assert: morph emphasizedEntity
		identicalTo: (entities at: 'ClassB')
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSwitchingBackToLayersWithoutChangeKeepsTheGeometry [

	| presenter geometry |
	presenter := self newPresenter.
	presenter selectLayersTab.
	geometry := presenter layersPresenter flameRuler geometry.
	presenter selectFlatTab.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter flameRuler geometry
		identicalTo: geometry
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testTheKeyIsNotCurrentWhenOneOfItsSettingsDiffersFromTheOneOfTheBuild [
	"The settings are compared by value (hidden types, overrides, theme, font height), the file and the palette by identity."
	| presenter key |
	presenter := self showLayersOfB.
	key := self layersKeyOf: presenter.
	#( 3 4 5 6 ) do: [ :index |
		| changed |
		changed := key copy.
		changed at: index put: (index = 6 ifTrue: [ key last + 1 ] ifFalse: [ Object new ]).
		presenter instVarNamed: 'layersKey' put: changed.
		self deny: presenter isLayersKeyCurrent description: 'index ' , index printString ].
	presenter instVarNamed: 'layersKey' put: key copy.
	self assert: presenter isLayersKeyCurrent.
	presenter instVarNamed: 'layersKey' put: (key copy at: 1 put: Object new; yourself).
	self deny: presenter isLayersKeyCurrent.
	presenter instVarNamed: 'layersKey' put: (key copy at: 2 put: Object new; yourself).
	self deny: presenter isLayersKeyCurrent
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testTheLayersKeyChangesWithTheOverridesTheHiddenTypesTheThemeAndTheFontHeight [
	| presenter key |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	key := presenter currentLayersKey.
	self assert: key size equals: 6.
	self assert: presenter currentLayersKey equals: key.
	presenter colorScheme overrideAt: 'Method' put: Color red.
	self deny: presenter currentLayersKey equals: key.
	key := presenter currentLayersKey.
	presenter colorScheme hideType: 'Class'.
	self deny: presenter currentLayersKey equals: key.
	key := presenter currentLayersKey.
	presenter colorScheme showType: 'Class'.
	self deny: presenter currentLayersKey equals: key.
	key := presenter currentLayersKey.
	presenter applyTheme: (presenter theme = #dark ifTrue: [ #light ] ifFalse: [ #dark ]).
	self deny: presenter currentLayersKey equals: key.
	self assert: presenter currentLayersKey last equals: MMCFontMetrics fontHeight
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTest >> testTheLayersKeyIsNotCurrentBeforeTheFirstBuildAndCurrentAfterIt [
	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self deny: presenter isLayersKeyCurrent.
	presenter selectLayersTab.
	self assert: presenter isLayersKeyCurrent.
	self assert: (self layersKeyOf: presenter) equals: presenter currentLayersKey
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testTheTextPresenterIsTheSameAfterTheTabChanges [

	| presenter text panel |
	presenter := self newPresenter.
	text := presenter textPresenter.
	panel := presenter codePanel.
	presenter selectLayersTab.
	presenter selectFlatTab.
	self assert: presenter textPresenter identicalTo: text.
	self assert: presenter codePanel identicalTo: panel.
	self
		assert:
		presenter notebookPresenter pages first presenterProvider value
		identicalTo: panel.
	self assert: panel textPresenter identicalTo: text
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testUnreadableFileGivesNoGeometryAndNoError [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self assert: presenter layersPresenter flameRuler geometry isNil.
	presenter selectFlatTab.
	presenter selectLayersTab.
	self assert: presenter layersPresenter flameRuler geometry isNil
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> waitUpTo: someMilliseconds until: aBlock [
	"Let Morphic run (100 ms steps) until aBlock is true or someMilliseconds elapsed. Answer the final value of aBlock."

	| waited |
	waited := 0.
	[ aBlock value or: [ waited >= someMilliseconds ] ] whileFalse: [
			(Delay forMilliseconds: 100) wait.
			World doOneCycle.
			waited := waited + 100 ].
	^ aBlock value
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> withOpenWindowOf: aPresenter do: aBlock [
	"Skipped without World. Open aPresenter, wait for the tree rows and for the layout to be stable, evaluate aBlock, then always close the window opened by this test (and only it) and check that the number of windows is the same as before."

	| window windowsBefore previous |
	World ifNil: [ self skip: 'no world' ].
	windowsBefore := self systemWindowCount.
	self guarded: [
			[
				window := aPresenter open.
				window adapter widget extent: aPresenter initialExtent.
				self waitUpTo: 3000 until: [
						| rows |
						rows := aPresenter treePresenter adapter widget container
							        exposedRows.
						rows notNil and: [ rows notEmpty ] ].
				self waitUpTo: 3000 until: [
						| now |
						now := {
							       aPresenter treePresenter adapter widget bounds.
							       aPresenter textPresenter adapter widget bounds }.
						previous = now or: [
								previous := now.
								false ] ].
				self waitUpTo: 500 until: [ false ].
				aBlock value: window ] ensure: [
					window ifNotNil: [
							[ window close ]
								on: Error
								do: [ :e | e return ] ] ] ].
	self assert: self systemWindowCount equals: windowsBefore
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: aString utf8Encoded ]
]
