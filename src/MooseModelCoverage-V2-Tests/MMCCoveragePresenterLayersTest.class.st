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

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> clickRectangle: aRect of: aMorph [
	"Dispatch through the hand a synthetic press and release of the left button on the center of aRect (coordinates of the morph), then let Morphic run."

	| point hand |
	point := aMorph localPointToGlobal: aRect bounds center.
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: point
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue).
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: point
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue).
	self waitUpTo: 400 until: [ false ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> fileNamed: aBaseName of: aPresenter [

	^ aPresenter modelFiles files detect: [ :each |
		  each basename = aBaseName ]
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

{ #category : 'helpers' }
MMCCoveragePresenterLayersTest >> rubricSegmentCountOf: aPresenter [
	"Number of decorations held by the Rubric text area of the flat view."

	^ aPresenter textPresenter adapter widget textArea segments size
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

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testChangingTheColorSchemeRebuildsTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter selectLayersTab.
	geometry := presenter layersPresenter layerMorph geometry.
	key := self layersKeyOf: presenter.
	presenter colorScheme overrideAt: 'Method' put: Color red.
	self
		deny: (self layersKeyOf: presenter) second
		identicalTo: key second.
	self
		deny: presenter layersPresenter layerMorph geometry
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
		assert: presenter layersPresenter layerMorph geometry bandCount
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
	geometry := presenter layersPresenter layerMorph geometry.
	key := self layersKeyOf: presenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self
		deny: presenter layersPresenter layerMorph geometry
		identicalTo: geometry.
	self deny: (self layersKeyOf: presenter) first identicalTo: key first.
	self
		assert: (self layersKeyOf: presenter) first
		identicalTo: (presenter instVarNamed: 'fileCoverage').
	self
		assert: presenter layersPresenter layerMorph geometry bandCount
		equals: 2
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
	self assert: presenter layersPresenter layerMorph geometry notNil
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
		assert: presenter layersPresenter layerMorph geometry bandCount
		equals: 1.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self
		assert: presenter layersPresenter layerMorph geometry bandCount
		equals: 2.
	self
		assert:
		presenter layersPresenter layerMorph geometry rectangles size
		equals: 2
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testGoingBackToAReadableFileAfterAnUnreadableOneRebuilds [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: presenter layersPresenter layerMorph geometry notNil.
	self
		assert: presenter layersPresenter layerMorph geometry bandCount
		equals: 2
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testHidingATypeRebuildsTheGeometry [

	| presenter geometry |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	geometry := presenter layersPresenter layerMorph geometry.
	self assert: geometry bandCount equals: 2.
	presenter colorScheme hideType: 'Method'.
	self
		deny: presenter layersPresenter layerMorph geometry
		identicalTo: geometry.
	self
		assert: presenter layersPresenter layerMorph geometry bandCount
		equals: 1.
	self
		assert: (self layersKeyOf: presenter) first
		identicalTo: (presenter instVarNamed: 'fileCoverage')
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testLayerClickedDoesNotRebuildTheGeometry [

	| presenter geometry |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	geometry := presenter layersPresenter layerMorph geometry.
	presenter layerClicked: (entities at: 'methodB').
	self
		assert: presenter layersPresenter layerMorph geometry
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
		assert: presenter layersPresenter layerMorph emphasizedEntity
		identicalTo: (entities at: 'ClassB')
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testLayerClickedSelectsTheEntityInTheTreeAndPutsItForward [

	| presenter alphas |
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
		assert: presenter layersPresenter layerMorph emphasizedEntity
		identicalTo: (entities at: 'methodB').
	alphas := self alphasOf: presenter.
	self assert: (alphas includes: 1.0).
	self assert: (alphas anySatisfy: [ :each | each < 1.0 ])
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testLayersPresenterCallbackIsLayerClicked [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	presenter layersPresenter layerMorph mouseDown:
		(MouseButtonEvent new
			 setType: #mouseDown
			 position: presenter layersPresenter layerMorph topLeft
				 + (presenter layersPresenter layerMorph geometry rectanglesOf:
						  (entities at: 'methodB')) first bounds center
			 which: 4
			 buttons: 4
			 hand: nil
			 stamp: 0).
	self
		assert: presenter treePresenter selection selectedItem
		identicalTo: (entities at: 'methodB')
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testMetricsOfTheTabAreTheLayeredSummaryText [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter metricsPresenter text
		equals: presenter layeredSummaryText.
	self assert:
		presenter layersPresenter metricsPresenter text isNotEmpty.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self
		assert: presenter layersPresenter metricsPresenter text
		equals: presenter layeredSummaryText
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testMorphDimmedAlphaFollowsThePresenter [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter layerMorph dimmedAlpha
		equals: presenter dimmedAlpha
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testNotebookHasTheFlatAndTheLayersPages [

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

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowClickOnARectangleSelectsItsEntityAndPutsItForward [

	| presenter morph rect alphas |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter layerMorph geometry notNil ].
			morph := presenter layersPresenter layerMorph.
			rect := (morph geometry rectanglesOf: (entities at: 'methodB'))
				        first.
			self clickRectangle: rect of: morph.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'methodB').
			self
				assert: morph emphasizedEntity
				identicalTo: (entities at: 'methodB').
			alphas := self alphasOf: presenter.
			self assert: (alphas includes: 1.0).
			self assert: (alphas anySatisfy: [ :each | each < 1.0 ]) ]
]

{ #category : 'tests - real window' }
MMCCoveragePresenterLayersTest >> testRealWindowClickOnTheClassRectangleSelectsTheClass [

	| presenter morph rect |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter layerMorph geometry notNil ].
			morph := presenter layersPresenter layerMorph.
			rect := (morph geometry rectanglesOf: (entities at: 'ClassB'))
				        first.
			self clickRectangle: rect of: morph.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'ClassB').
			self
				assert: morph emphasizedEntity
				identicalTo: (entities at: 'ClassB') ]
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

	| presenter morph |
	presenter := self newPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter layerMorph geometry notNil ].
			morph := presenter layersPresenter layerMorph.
			self assert: morph isInWorld.
			self assert: morph extent > (0 @ 0).
			self
				assert: presenter layersPresenter metricsPresenter text
				equals: presenter layeredSummaryText.
			self assert:
				presenter layersPresenter metricsPresenter adapter widget
					isInWorld ]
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
			self assert: presenter layersPresenter layerMorph geometry notNil ]
]

{ #category : 'tests - real window' }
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
			self assert: (alphasOnLayers anySatisfy: [ :each | each < 1.0 ]).
			self
				assert: (self rubricSegmentCountOf: presenter)
				equals: presenter decorators size ]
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
				until: [ presenter layersPresenter layerMorph geometry notNil ].
			morph := presenter layersPresenter layerMorph.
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
			self assert: presenter layersPresenter layerMorph geometry isNil.
			presenter showFile: (self fileNamed: 'D.java' of: presenter).
			self waitUpTo: 300 until: [ false ].
			self assert: presenter isLayersTabSelected ]
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testRefreshLayersAgainKeepsTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter selectLayersTab.
	geometry := presenter layersPresenter layerMorph geometry.
	key := self layersKeyOf: presenter.
	presenter refreshLayers.
	presenter refreshLayers.
	self
		assert: presenter layersPresenter layerMorph geometry
		identicalTo: geometry.
	self assert: (self layersKeyOf: presenter) identicalTo: key
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testRefreshLayersAlwaysRefreshesTheMetrics [
	"The metrics are refreshed even when the geometry is kept."

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter layersPresenter metricsText: 'stale'.
	presenter refreshLayers.
	self
		assert: presenter layersPresenter metricsPresenter text
		equals: presenter layeredSummaryText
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
	self assert: presenter layersPresenter layerMorph geometry isNil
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
	geometry := presenter layersPresenter layerMorph geometry.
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
	self assert: presenter layersPresenter layerMorph geometry isNil
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSelectionAloneDoesNotChangeTheKeyNorTheGeometry [

	| presenter geometry key |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	geometry := presenter layersPresenter layerMorph geometry.
	key := self layersKeyOf: presenter.
	presenter selectEntityInTree: (entities at: 'methodB').
	self assert: (self layersKeyOf: presenter) identicalTo: key.
	self
		assert: presenter layersPresenter layerMorph geometry
		identicalTo: geometry.
	presenter selectEntityInTree: (entities at: 'ClassB').
	self assert: (self layersKeyOf: presenter) identicalTo: key.
	self
		assert: presenter layersPresenter layerMorph geometry
		identicalTo: geometry
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testSelectionMovesTheEmphasisOfTheLayers [

	| presenter morph |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter selectLayersTab.
	morph := presenter layersPresenter layerMorph.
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
	geometry := presenter layersPresenter layerMorph geometry.
	presenter selectFlatTab.
	presenter selectLayersTab.
	self
		assert: presenter layersPresenter layerMorph geometry
		identicalTo: geometry
]

{ #category : 'tests - tabs' }
MMCCoveragePresenterLayersTest >> testTheTextPresenterIsTheSameAfterTheTabChanges [

	| presenter text |
	presenter := self newPresenter.
	text := presenter textPresenter.
	presenter selectLayersTab.
	presenter selectFlatTab.
	self assert: presenter textPresenter identicalTo: text.
	self
		assert:
		presenter notebookPresenter pages first presenterProvider value
		identicalTo: text
]

{ #category : 'tests - behaviour' }
MMCCoveragePresenterLayersTest >> testUnreadableFileGivesNoGeometryAndNoError [

	| presenter |
	presenter := self newPresenter.
	presenter selectLayersTab.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self assert: presenter layersPresenter layerMorph geometry isNil.
	presenter selectFlatTab.
	presenter selectLayersTab.
	self assert: presenter layersPresenter layerMorph geometry isNil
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
