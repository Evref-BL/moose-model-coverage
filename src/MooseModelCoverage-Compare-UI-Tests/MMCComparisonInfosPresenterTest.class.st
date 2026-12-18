"
UI-only (not in the CI list): MMCComparisonInfosPresenter built on a view state, without any window: summary, the four pages and their content, refresh, disabled pages.
"
Class {
	#name : 'MMCComparisonInfosPresenterTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> infosOf: aPresenter [

	^ aPresenter infosPresenter
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testBuildsOnTheStateWithoutWindow [

	| presenter infos |
	presenter := self typedPresenter.
	infos := MMCComparisonInfosPresenter on: presenter state.
	self assert: infos state == presenter state.
	self assert: infos summaryPresenter class equals: SpTextPresenter.
	self
		assert: infos notebookPresenter class
		equals: SpNotebookPresenter.
	self assert: infos zonesPresenter class equals: SpListPresenter.
	self assert: infos typesPresenter class equals: SpTablePresenter.
	self assert: infos layersPresenter class equals: SpTablePresenter.
	self assert: infos warningsPresenter class equals: SpListPresenter
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testInitialExtentIsScaled900By600 [

	self
		assert: (self infosOf: self typedPresenter) initialExtent
		equals: (MMCFontMetrics scaledExtent: 900 @ 600)
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testLayersPageHasTheRowsOfTheState [

	| presenter infos |
	presenter := self typedPresenter.
	infos := self infosOf: presenter.
	self
		assert: infos layersPresenter items asArray
		equals: presenter state layerRows asArray.
	self assert: infos layersPresenter items size equals: 8.
	self
		assert: infos layersPresenter items first key
		equals: 'Surface A'.
	self assert: infos layersPresenter columns size equals: 2
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testNoWarningsGivesAnEmptyWarningsPage [

	self assert:
		(self infosOf: self typedPresenter) warningsPresenter items isEmpty
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testNotebookHasTheFourPagesInOrder [

	self
		assert:
			((self infosOf: self typedPresenter) notebookPresenter pages
				 collect: [ :each | each title ]) asArray
		equals: #( 'Zones' 'Types' 'Layers' 'Warnings' )
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testRefreshFollowsTheStateWhenCalledDirectly [

	| presenter infos |
	presenter := self typedPresenter.
	infos := self infosOf: presenter.
	presenter state select:
		(presenter state rows detect: [ :each |
			 each relativeName = 'f2.txt' ]).
	self assert: infos zonesPresenter items size equals: 6.
	infos refresh.
	self assert: infos zonesPresenter items size equals: 2
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testSummaryLinesAreTheVerdictTheDetailsAndNoWarningPointer [

	| lines header |
	lines := (self infosOf: self typedPresenter) summaryLines.
	header := self typedPresenter state header.
	self
		assert: lines first
		equals: 'Comparison of noname (A) and noname (B)'.
	self assert: lines size equals: 1 + header detailLines size.
	self assert: lines last equals: header detailLines last.
	self assert:
		(lines noneSatisfy: [ :each | each includesSubstring: 'warning(s)' ])
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testSummaryPointsToTheWarningsTabWhenThereAreWarnings [

	| infos |
	infos := self infosOf:
		         (self presenterOn: self computedTypedComparisonWithGoneFile).
	self
		assert: infos summaryLines last
		equals: '2 warning(s): see the Warnings tab'
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testSummaryTextIsTheLinesJoined [

	| infos |
	infos := self infosOf: self typedPresenter.
	self
		assert: infos summaryPresenter text asString
		equals: (String cr join: infos summaryLines)
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testTypesPageHasTheRowsOfTheState [

	| presenter infos |
	presenter := self typedPresenter.
	infos := self infosOf: presenter.
	self
		assert:
			(infos typesPresenter items collect: [ :each | each typeName ])
				asArray
		equals:
		(presenter state typeRows collect: [ :each | each typeName ])
			asArray.
	self
		assert:
			(infos typesPresenter items collect: [ :each | each typeName ])
				asArray
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' 'Interface' ).
	self assert: infos typesPresenter columns size equals: 6
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testWarningsPageHasTheWarningLinesOfTheHeader [

	| presenter infos |
	presenter := self presenterOn:
		             self computedTypedComparisonWithGoneFile.
	infos := self infosOf: presenter.
	self
		assert: infos warningsPresenter items asArray
		equals: presenter state header warningLines asArray.
	self assert: infos warningsPresenter items size equals: 2
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testZonesFollowTheSelectedFileOnRefresh [
	"The presenter refreshes its infos when the file changes: f2.txt has two zones, f3.txt none."

	| presenter infos |
	presenter := self typedPresenter.
	infos := self infosOf: presenter.
	presenter fileSelectionChangedTo: (presenter fileNodeNamed: 'f2.txt').
	self assert: infos zonesPresenter items size equals: 2.
	presenter fileSelectionChangedTo: (presenter fileNodeNamed: 'f3.txt').
	self assert: infos zonesPresenter items isEmpty.
	presenter fileSelectionChangedTo: nil.
	self assert: infos zonesPresenter items isEmpty
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testZonesFollowTheTypeFilter [

	| presenter infos |
	presenter := self typedPresenter.
	infos := self infosOf: presenter.
	presenter typePresenter selectItem: 'Class'.
	self assert: infos zonesPresenter items size equals: 3
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testZonesPageListsTheZonesOfTheSelectedFileLikeTheCompactList [

	| presenter infos |
	presenter := self typedPresenter.
	infos := self infosOf: presenter.
	self assert: infos zonesPresenter items size equals: 6.
	self
		assert: infos zonesPresenter items asArray
		equals: presenter state navigator zones asArray.
	self
		assert:
			(presenter compactZonesPresenter items collect: [ :each |
				 each zone ]) asArray
		equals: infos zonesPresenter items asArray
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testZonesTypesAndLayersAreDisabledWhenIncomparableButWarningsStayEnabled [

	| infos |
	infos := self infosOf: self incomparablePresenter.
	{
		infos zonesPresenter.
		infos typesPresenter.
		infos layersPresenter } do: [ :each | self deny: each isEnabled ].
	self assert: infos warningsPresenter isEnabled.
	self assert:
		(infos summaryLines first beginsWith: 'Comparison impossible: ').
	self assert: infos zonesPresenter items isEmpty.
	self assert: infos typesPresenter items isEmpty.
	self assert: infos layersPresenter items isEmpty
]

{ #category : 'tests' }
MMCComparisonInfosPresenterTest >> testZonesTypesAndLayersAreEnabledWhenComparable [

	| infos |
	infos := self infosOf: self typedPresenter.
	{
		infos zonesPresenter.
		infos typesPresenter.
		infos layersPresenter.
		infos warningsPresenter } do: [ :each | self assert: each isEnabled ]
]
