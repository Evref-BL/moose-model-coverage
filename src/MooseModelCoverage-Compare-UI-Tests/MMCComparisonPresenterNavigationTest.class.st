"
Actions of MMCComparisonPresenter (filters, file and zone selection, next/previous, type filter, theme) on a presenter that is built but never opened, so the Spec adapters are not created. UI-only: not run on the CI.
"
Class {
	#name : 'MMCComparisonPresenterNavigationTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'helpers' }
MMCComparisonPresenterNavigationTest >> rowNamed: aName in: aPresenter [
	"The node of the file named aName in the tree of the presenter."

	^ aPresenter fileNodeNamed: aName
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> selectFileNamed: aName in: aPresenter [

	aPresenter fileSelectionChangedTo:
		(self rowNamed: aName in: aPresenter)
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testApplyThemeDarkThenLightThenDark [

	| presenter |
	presenter := self typedPresenter.
	presenter applyTheme: #dark.
	self assert: presenter theme equals: #dark.
	presenter applyTheme: #light.
	presenter applyTheme: #dark.
	self assert: presenter theme equals: #dark.
	self assert: presenter decorators size equals: 10
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testApplyThemeKeepsTheSelectionAndTheZone [

	| presenter |
	presenter := self typedPresenter.
	presenter compactZonesPresenter selectIndex: 1.
	self assert: presenter state zoneIndexOfCurrent equals: 1.
	presenter applyTheme: #light.
	self assert: (self selectedNameOf: presenter) equals: 'f1.txt'.
	self assert: presenter state zoneIndexOfCurrent equals: 1.
	self
		assert: presenter compactZonesPresenter selection selectedIndex
		equals: 1
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testApplyThemeLightRebuildsTheHighlights [

	| presenter |
	presenter := self typedPresenter.
	presenter applyTheme: #light.
	self assert: presenter theme equals: #light.
	self assert: presenter decorators size equals: 10.
	self assert: presenter legendDecorators size equals: 3.
	self
		assert: presenter textPresenter text asString
		equals: self zoneText
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testApplyUnknownThemeRaisesAndChangesNothing [

	| presenter before |
	presenter := self typedPresenter.
	presenter applyTheme: #light.
	before := presenter decorators size.
	self should: [ presenter applyTheme: #sepia ] raise: Error.
	self assert: presenter theme equals: #light.
	self assert: presenter decorators size equals: before
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testBackToAllTypesRestoresFilesAndZones [

	| presenter |
	presenter := self typedPresenter.
	presenter typePresenter selectItem: 'Class'.
	presenter typePresenter selectIndex: 1.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' ).
	self assert: presenter compactZonesPresenter items size equals: 6
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testClearingTheNameFilterListsEveryFileAgain [

	| presenter |
	presenter := self typedPresenter.
	presenter namePresenter text: 'f3'.
	presenter filterChanged.
	presenter namePresenter text: ''.
	presenter filterChanged.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' )
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testModeDivergentListsTheTwoDivergentFiles [

	| presenter |
	presenter := self typedPresenter.
	presenter modePresenter selectItem: #divergent.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f1.txt' 'f2.txt' ).
	self assert: (self selectedNameOf: presenter) equals: 'f1.txt'
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testModeIdenticalListsOnlyF3AndDropsTheSelection [

	| presenter |
	presenter := self typedPresenter.
	presenter modePresenter selectItem: #identical.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f3.txt' ).
	self assert: (self selectedNameOf: presenter) isNil.
	self assert: presenter textPresenter text asString equals: ''.
	self assert: presenter compactZonesPresenter items isEmpty.
	self assert: presenter state navigator positionText equals: 'no zone'.
	self assert:
		presenter navigationAPresenter treePresenter roots isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testNameFilterExcludingTheSelectedFileDropsTheSelection [

	| presenter |
	presenter := self typedPresenter.
	presenter namePresenter text: 'f2'.
	presenter filterChanged.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f2.txt' ).
	self assert: (self selectedNameOf: presenter) isNil.
	self assert: presenter textPresenter text asString equals: ''.
	self assert: presenter decorators isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testNameFilterKeepingTheSelectedFileKeepsTheSelection [

	| presenter |
	presenter := self typedPresenter.
	presenter namePresenter text: 'f1'.
	presenter filterChanged.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f1.txt' ).
	self assert: (self selectedNameOf: presenter) equals: 'f1.txt'.
	self
		assert: presenter textPresenter text asString
		equals: self zoneText
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testNextAndPreviousWalkTheZonesOfTheSecondFile [
	"The walk (next / previous) stays in the pure navigator of the state; the presenter shows the current zone in the compact list and the text."

	| presenter list |
	presenter := self typedPresenter.
	self selectFileNamed: 'f2.txt' in: presenter.
	list := presenter compactZonesPresenter.
	self assert: presenter state navigator positionText equals: 'no zone'.
	self assert: list selection isEmpty.
	presenter state navigator next.
	presenter refreshZoneSelection.
	self
		assert: presenter state navigator positionText
		equals: 'zone 1 / 2'.
	self assert: list selection selectedIndex equals: 1.
	self
		assert: presenter textPresenter selectionInterval
		equals: (4 to: 6).
	presenter state navigator next.
	presenter refreshZoneSelection.
	self
		assert: presenter state navigator positionText
		equals: 'zone 2 / 2'.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9).
	self assert: list selection selectedItem == list items last.
	presenter state navigator next.
	self
		assert: presenter state navigator positionText
		equals: 'zone 2 / 2'.
	presenter state navigator previous.
	presenter refreshZoneSelection.
	self
		assert: presenter state navigator positionText
		equals: 'zone 1 / 2'.
	self assert: list selection selectedItem == list items first
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testRefreshRowsKeepsTheSelectedFile [

	| presenter |
	presenter := self typedPresenter.
	self selectFileNamed: 'f2.txt' in: presenter.
	presenter refreshRows.
	self assert: (self selectedNameOf: presenter) equals: 'f2.txt'.
	self
		assert: presenter filesPresenter selectedItem relativeName
		equals: 'f2.txt'
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testSelectingNoFileEmptiesTheView [

	| presenter |
	presenter := self typedPresenter.
	presenter fileSelectionChangedTo: nil.
	self assert: (self selectedNameOf: presenter) isNil.
	self assert: presenter textPresenter text asString equals: ''.
	self assert: presenter compactZonesPresenter items isEmpty.
	self assert:
		presenter navigationAPresenter treePresenter roots isEmpty.
	self assert:
		presenter navigationBPresenter treePresenter roots isEmpty.
	self assert: presenter decorators isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testSelectingTheIdenticalFileShowsNoZoneAndOneHighlight [
	"f3.txt abcd: both cover 1-4 as a Class (A has also an Interface 1-4: two roots in its navigation), no divergence."

	| presenter |
	presenter := self typedPresenter.
	self selectFileNamed: 'f3.txt' in: presenter.
	self assert: presenter textPresenter text asString equals: 'abcd'.
	self assert: presenter compactZonesPresenter items isEmpty.
	self assert: presenter decorators size equals: 1.
	self deny: presenter state navigator canGoNext.
	self
		assert: presenter navigationAPresenter treePresenter roots size
		equals: 2.
	self
		assert: presenter navigationBPresenter treePresenter roots size
		equals: 1
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testSelectingTheSecondFileShowsItsTextZonesAndHighlights [
	"f2.txt is abcdefghij, A Method 1-6, B Method 1-3 and Attribute 8-9: zones only A 4-6 and only B 8-9; segments both 1-3, only A 4-6, only B 8-9."

	| presenter zones |
	presenter := self typedPresenter.
	self selectFileNamed: 'f2.txt' in: presenter.
	self assert: (self selectedNameOf: presenter) equals: 'f2.txt'.
	self
		assert: presenter textPresenter text asString
		equals: 'abcdefghij'.
	zones := presenter compactZonesPresenter items collect: [ :each |
		         each zone ].
	self
		assert: (zones collect: [ :each | each interval first ]) asArray
		equals: #( 4 8 ).
	self
		assert: (zones collect: [ :each | each interval last ]) asArray
		equals: #( 6 9 ).
	self assert: presenter decorators size equals: 3.
	self assert: presenter state navigator positionText equals: 'no zone'
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testTypeClassRestrictsFilesAndZones [
	"Class involved: A 1-13, B 1-4 and 33-36 in f1 only (f3 has the same Class on both sides): zones A 5-5, A 8-13, B 34-35."

	| presenter |
	presenter := self typedPresenter.
	presenter typePresenter selectItem: 'Class'.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'f1.txt' ).
	self
		assert: (presenter compactZonesPresenter items collect: [ :each |
				 each zone interval first ]) asArray
		equals: #( 5 8 34 ).
	self
		assert: presenter compactZonesPresenter items size
		equals: presenter infosPresenter zonesPresenter items size.
	presenter zoneSelectionChangedTo:
		presenter compactZonesPresenter items first.
	self
		assert: presenter state navigator positionText
		equals: 'zone 1 / 3'
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testZoneSelectionChangedToNilChangesNothing [

	| presenter |
	presenter := self typedPresenter.
	presenter zoneSelectionChangedTo:
		presenter compactZonesPresenter items first.
	presenter zoneSelectionChangedTo: nil.
	self
		assert: presenter state navigator positionText
		equals: 'zone 1 / 6'
]

{ #category : 'tests' }
MMCComparisonPresenterNavigationTest >> testZoneSelectionMovesTheNavigationAndTheTextSelection [

	| presenter zone |
	presenter := self typedPresenter.
	zone := presenter compactZonesPresenter items last.
	self assert: zone index equals: 6.
	presenter zoneSelectionChangedTo: zone.
	self
		assert: presenter state navigator positionText
		equals: 'zone 6 / 6'.
	self assert: presenter state zoneIndexOfCurrent equals: 6.
	self
		assert: presenter textPresenter selectionInterval
		equals: (34 to: 35).
	self deny: presenter state navigator canGoNext.
	self assert: presenter state navigator canGoPrevious
]
