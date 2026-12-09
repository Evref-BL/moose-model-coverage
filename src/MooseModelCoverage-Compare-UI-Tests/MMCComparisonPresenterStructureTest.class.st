"
Structure of MMCComparisonPresenter built with #forComparison: and never opened (widgets, rows, highlights, legend, zones, types, layers, labels, buttons). UI-only: instantiating a SpPresenter needs a Spec application and is not run on the CI.
"
Class {
	#name : 'MMCComparisonPresenterStructureTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testBannerPointsToTheWarningsOfTheInfos [
	"gone.txt (excluded) gives two warnings: the slim banner only points to the Warnings tab of the infos."

	| presenter |
	presenter := self presenterOn:
		             self computedTypedComparisonWithGoneFile.
	self
		assert: presenter bannerLines last
		equals: '2 warning(s): see Infos (Warnings tab)'.
	self assert: presenter bannerLines size equals: 2
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testBannerSummarizesTheComparison [
	"The slim banner of a comparable comparison is the verdict only; the summary (verdict, details, files) is the one of the infos presenter."

	| presenter lines |
	presenter := self typedPresenter.
	self
		assert: presenter bannerLines asArray
		equals: #( 'Comparison of noname (A) and noname (B)' ).
	lines := presenter infosPresenter summaryLines.
	self assert: lines size equals: 4.
	self
		assert: lines last
		equals:
		'Files: 3 common, 0 only in A, 0 only in B, 0 excluded, 2 divergent'
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testCompactZonesStartWithoutSelection [
	"No zone is current at the start: nothing is selected in the compact list (zone index 0)."

	| presenter |
	presenter := self typedPresenter.
	self assert: presenter state zoneIndexOfCurrent equals: 0.
	self assert: presenter compactZonesPresenter selection isEmpty.
	self assert: presenter compactZonesPresenter items size equals: 6
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testEveryWidgetAccessorAnswersItsWidget [

	| presenter |
	presenter := self typedPresenter.
	self assert: presenter bannerPresenter class equals: SpTextPresenter.
	self
		assert: presenter modePresenter class
		equals: SpDropListPresenter.
	self
		assert: presenter typePresenter class
		equals: SpDropListPresenter.
	self
		assert: presenter namePresenter class
		equals: SpTextInputFieldPresenter.
	self
		assert: presenter filesPresenter class
		equals: SpTreeTablePresenter.
	self assert: presenter infosButton class equals: SpButtonPresenter.
	self
		assert: presenter navigationAPresenter class
		equals: MMCModelNavigationPresenter.
	self
		assert: presenter navigationBPresenter class
		equals: MMCModelNavigationPresenter.
	self assert: presenter textPresenter class equals: SpTextPresenter.
	self assert: presenter legendPresenter class equals: SpTextPresenter.
	self
		assert: presenter compactZonesPresenter class
		equals: SpListPresenter.
	self assert: presenter flameRulerA isNil.
	self assert: presenter flameRulerB isNil.
	self assert: presenter infosWindow isNil
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testExcludedFileIsListedUnderTheExcludedModeOnly [

	| presenter |
	presenter := self presenterOn:
		             self computedTypedComparisonWithGoneFile.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	presenter modePresenter selectItem: #excluded.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'gone.txt' ).
	self assert: (self selectedNameOf: presenter) isNil.
	self assert: presenter textPresenter text asString equals: ''.
	self
		assert: presenter infosPresenter warningsPresenter items size
		equals: 2
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testFilesAreRankedByDecreasingDivergence [
	"f1 divergence 14, f2 5, f3 0: the three files are at the root, listed in that order."

	self
		assert: (self rowNamesOf: self typedPresenter) asArray
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' )
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testFirstRankedFileIsSelected [

	| presenter |
	presenter := self typedPresenter.
	self assert: (self selectedNameOf: presenter) equals: 'f1.txt'.
	self
		assert: presenter filesPresenter selectedItem relativeName
		equals: 'f1.txt'
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testIncomparableComparisonDisablesFiltersTablesAndButtons [

	| presenter infos |
	presenter := self incomparablePresenter.
	{
		presenter modePresenter.
		presenter typePresenter.
		presenter namePresenter.
		presenter filesPresenter.
		presenter infosButton.
		presenter compactZonesPresenter.
		presenter navigationAPresenter treePresenter.
		presenter navigationBPresenter treePresenter } do: [ :each |
		self deny: each isEnabled ].
	infos := presenter infosPresenter.
	{
		infos zonesPresenter.
		infos typesPresenter.
		infos layersPresenter } do: [ :each | self deny: each isEnabled ]
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testIncomparableComparisonGivesTheRootFoldersInTheBanner [

	| lines |
	lines := self incomparablePresenter bannerLines.
	self assert:
		(lines anySatisfy: [ :each | each beginsWith: 'Root folder A: ' ]).
	self assert:
		(lines anySatisfy: [ :each | each beginsWith: 'Root folder B: ' ])
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testIncomparableComparisonIgnoresActionsWithoutError [

	| presenter |
	presenter := self incomparablePresenter.
	presenter
		filterChanged;
		typeChanged;
		refreshRows;
		refreshHighlights;
		refreshZones;
		refreshNavigations;
		refreshFlames;
		refreshInfos;
		closeInfos.
	presenter fileSelectionChangedTo: nil.
	presenter zoneSelectionChangedTo: nil.
	presenter entitySelected: nil side: #A.
	presenter entitySelected: nil side: #B.
	presenter flameSelected: nil side: #A.
	self assert: presenter fileRoots isEmpty.
	self assert: presenter filesPresenter roots isEmpty.
	self assert: presenter compactZonesPresenter items isEmpty.
	self assert: presenter compactZonesPresenter selection isEmpty.
	self assert: presenter navigationAPresenter selectedEntity isNil.
	self assert: presenter navigationBPresenter selectedEntity isNil
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testIncomparableComparisonShowsTheBannerOnly [

	| presenter infos |
	presenter := self incomparablePresenter.
	self deny: presenter comparison isComparable.
	self assert:
		(presenter bannerLines first beginsWith: 'Comparison impossible: ').
	self assert: presenter fileRoots isEmpty.
	self assert: presenter filesPresenter roots isEmpty.
	self assert: presenter compactZonesPresenter items isEmpty.
	self assert:
		presenter navigationAPresenter treePresenter roots isEmpty.
	self assert:
		presenter navigationBPresenter treePresenter roots isEmpty.
	self assert: presenter textPresenter text asString equals: ''.
	self assert: presenter decorators isEmpty.
	self assert: presenter legendDecorators isEmpty.
	self assert: presenter flamesNote isNil.
	infos := presenter infosPresenter.
	self assert: infos typesPresenter items isEmpty.
	self assert: infos layersPresenter items isEmpty.
	self assert: infos zonesPresenter items isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testInfosPresenterAnswersItsWidgetsWithoutOpeningAWindow [

	| presenter infos before |
	presenter := self typedPresenter.
	before := World ifNotNil: [ self windowCount ].
	infos := presenter infosPresenter.
	self assert: infos class equals: MMCComparisonInfosPresenter.
	self assert: presenter infosPresenter == infos.
	self assert: infos state == presenter state.
	self assert: presenter infosWindow isNil.
	before ifNotNil: [ self assert: self windowCount equals: before ]
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testLayersTabHasTheEightMetrics [

	| rows |
	rows := self typedPresenter infosPresenter layersPresenter items.
	self assert: rows size equals: 8.
	self assert: rows first key equals: 'Surface A'.
	self assert: rows first value equals: '45'.
	self assert: rows last key equals: 'Fine Jaccard'
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testLegendHasThreeEntries [

	| presenter |
	presenter := self typedPresenter.
	self assert: presenter legendDecorators size equals: 3.
	self
		assert: presenter legendPresenter text asString
		equals: 'Covered in A and B   Covered only in A   Covered only in B'
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testModeIsAllAndTypeIsAllTypesAtStart [

	| presenter |
	presenter := self typedPresenter.
	self
		assert: presenter modePresenter items asArray
		equals: #( #all #divergent #identical #excluded ).
	self assert: presenter modePresenter selectedItem equals: #all.
	self assert: presenter typePresenter selectedItem isNil
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testNoWindowIsOpenedByForComparison [

	| before |
	World ifNil: [ self skip: 'no world' ].
	before := self windowCount.
	self typedPresenter.
	self assert: self windowCount equals: before
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testNotebookHasFourPagesZonesTypesLayersWarnings [

	self
		assert:
			(self typedPresenter infosPresenter notebookPresenter pages
				 collect: [ :each | each title ]) asArray
		equals: #( 'Zones' 'Types' 'Layers' 'Warnings' )
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testRankingIsAppliedInsideEachFolderOfTheTree [
	"Divergence: a/F1.java 5, G.java 3, a/b/F2.java 0, gone.txt excluded. Top level: folder a, then the files G (3) and gone.txt (excluded, last). Inside a: folder b, then F1. The flat order of the files is the tree order."

	| presenter |
	presenter := self treePresenter.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self
		assert:
			((presenter folderNodeNamed: 'a') children collect: [ :each |
				 each name ]) asArray
		equals: #( 'b' 'F1.java' ).
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'a/b/F2.java' 'a/F1.java' 'G.java' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testStateAndComparisonAreTheOnesOfTheFixture [

	| presenter |
	presenter := self typedPresenter.
	self assert: presenter comparison isComparable.
	self assert: presenter state comparison == presenter comparison.
	self assert: presenter decorators isCollection.
	self assert: presenter legendDecorators isCollection
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testTextDecoratorsFollowTheColorPlanOfTheFile [
	"One highlight per colored segment of the plan; ten for the zone file (only the neither characters are not colored)."

	| presenter |
	presenter := self typedPresenter.
	self
		assert: presenter decorators size
		equals:
		(presenter state colorPlanFor: presenter theme) decoratorSpecs size.
	self assert: presenter decorators size equals: 10
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testTextShowsTheSelectedFile [

	self
		assert: self typedPresenter textPresenter text asString
		equals: self zoneText
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testThemeIsDarkOrLight [

	self assert: (#( #dark #light ) includes: self typedPresenter theme)
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testTypesTabListsTheFiveTypesOfTheTypedFiles [

	| presenter |
	presenter := self typedPresenter.
	self
		assert:
			(presenter infosPresenter typesPresenter items collect: [ :each |
				 each typeName ]) asArray
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' 'Interface' ).
	self
		assert: presenter typePresenter items asArray
		equals: #( nil 'Class' 'Method' 'Attribute' 'Enum' 'Interface' )
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testWindowTitleNamesBothModels [

	self
		assert: self typedPresenter windowTitle
		equals: 'Coverage comparison: noname vs noname'
]

{ #category : 'tests' }
MMCComparisonPresenterStructureTest >> testZonesTabListsTheSixSignificantZonesOfTheFirstFile [
	"Raw only A 5-6, 8-13, 20-21, 24-27 and only B 14-19, 28, 33-36; trimmed of their blanks: A 5-5, 8-13, 20-21, 25-27, B 14-17, 34-35 (28 is blank). The compact list of the main window shows the same six zones."

	| presenter zones |
	presenter := self typedPresenter.
	zones := presenter infosPresenter zonesPresenter items.
	self assert: zones size equals: 6.
	self
		assert: (zones collect: [ :each | each interval first ]) asArray
		equals: #( 5 8 14 20 25 34 ).
	self
		assert: (zones collect: [ :each | each interval last ]) asArray
		equals: #( 5 13 17 21 27 35 ).
	self
		assert: (presenter compactZonesPresenter items collect: [ :each |
				 each zone interval first ]) asArray
		equals: #( 5 8 14 20 25 34 )
]
