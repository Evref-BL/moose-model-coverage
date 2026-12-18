"
UI-only (not in the CI list): the structure of the redesigned MMCComparisonPresenter without any window: the widgets of the five panes, the navigations fed per file, the compact zones list and their reactions, the flames note, the disabled state.
"
Class {
	#name : 'MMCComparisonPresenterLayoutTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> rootsOf: aNavigationPresenter [

	^ aNavigationPresenter treePresenter roots
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> selectFileNamed: aName in: aPresenter [

	aPresenter fileSelectionChangedTo: (aPresenter fileNodeNamed: aName)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testColumnWidthsAreNarrowAndFitTheirHeaderAndContent [
	"The metric columns are as narrow as their header (with the sort arrow) and their widest content allow, the State column fits its words, the File column stays expandable. No window is opened."

	| presenter padding arrow columns metricTitles |
	presenter := self treePresenter.
	padding := MMCFontMetrics scaled: 12.
	arrow := MMCFontMetrics scaled: 24.
	metricTitles := #( 'Ratio A/B' 'Delta' 'Jaccard' 'Divergence'
	                   'Depth A/B' ).
	metricTitles do: [ :title |
			| width content |
			width := presenter metricColumnWidthTitled: title.
			content := (#( '+100.0 pt' '-100.0 pt' '100.0 %' '1000' ) collect: [
				            :each | MMCFontMetrics textWidth: each ]) max.
			self assert:
				width >= ((MMCFontMetrics textWidth: title) + arrow + padding).
			self assert: width >= (content + padding).
			self assert: width < (MMCFontMetrics scaled: 130) ].
	#( 'State' 'comparable' 'unreadable A' 'unreadable B' 'textsDiffer' )
		do: [ :each |
				self assert: presenter stateColumnWidth
					>= ((MMCFontMetrics textWidth: each) + arrow + padding) ].
	columns := presenter filesPresenter columns.
	self assert: columns first isExpandable.
	columns allButFirst do: [ :each |
			self deny: each isExpandable.
			self assert: each width > 0 ].
	columns detect: [ :each | each title = 'State' ] ifFound: [ :state |
		self assert: state width equals: presenter stateColumnWidth ].
	columns detect: [ :each | each title = 'Delta' ] ifFound: [ :delta |
			self
				assert: delta width
				equals: (presenter metricColumnWidthTitled: 'Delta') ]
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testCompactZonesListTheZonesOfTheFirstFile [
	"a/F1.java abcdefghij: only A 4-6 (Method) and only B 8-9 (Attribute), both on line 1; no zone is selected at start."

	| presenter rows |
	presenter := self treePresenter.
	rows := presenter compactZonesPresenter items.
	self assert: rows size equals: 2.
	self
		assert: (rows collect: [ :each | each label ]) asArray
		equals:
		#( 'onlyA lines 1-1 [Method]' 'onlyB lines 1-1 [Attribute]' ).
	self
		assert: (rows collect: [ :each | each index ]) asArray
		equals: #( 1 2 ).
	self assert: presenter compactZonesPresenter selection isEmpty.
	self
		assert: (rows collect: [ :each | each label ]) asArray
		equals:
			(presenter infosPresenter zonesPresenter items collect: [ :each |
				 presenter state navigator zoneLabelFor: each ]) asArray
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testComparableComparisonEnablesTheNavigationsTheCompactZonesAndTheInfosButton [

	| presenter |
	presenter := self treePresenter.
	self assert: presenter infosButton isEnabled.
	self assert: presenter compactZonesPresenter isEnabled.
	self assert: presenter navigationAPresenter treePresenter isEnabled.
	self assert: presenter navigationBPresenter treePresenter isEnabled
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testEmptyMessageTellsWhySideIsEmpty [

	| presenter |
	presenter := self treePresenter.
	self
		assert: (presenter emptyMessageForSide: #A)
		equals: 'Model A unavailable for this file'.
	self
		assert: (presenter emptyMessageForSide: #B)
		equals: 'Model B unavailable for this file'.
	presenter fileSelectionChangedTo: nil.
	self
		assert: (presenter emptyMessageForSide: #A)
		equals: 'No file selected'.
	self assert: (self rootsOf: presenter navigationAPresenter) isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testEntitySelectedSideDirectlySelectsTheFirstIntervalOfTheEntity [

	| presenter |
	presenter := self treePresenter.
	presenter
		entitySelected: (self rootsOf: presenter navigationBPresenter) last
		side: #B.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9).
	presenter
		entitySelected: (self rootsOf: presenter navigationAPresenter) first
		side: #A.
	self
		assert: presenter textPresenter selectionInterval
		equals: (1 to: 6)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testFiltersRowHeightIsOneLinePlusPaddingAndCompact [
	"The filters row height is one line plus scaled padding, and stays smaller than two lines. No window is opened."

	| height |
	height := self treePresenter filtersRowHeight.
	self
		assert: height
		equals: MMCFontMetrics lineHeight + (MMCFontMetrics scaled: 8).
	self assert: height < (MMCFontMetrics lineHeight * 2)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testFlameSelectedSelectsTheEntityInTheNavigationOfThatSideThenItsInterval [
	"What a click on a frame of the flame does, simulated by its callback (the real click is not reachable without a window)."

	| presenter entity |
	presenter := self treePresenter.
	entity := (self rootsOf: presenter navigationBPresenter) last.
	presenter flameSelected: entity side: #B.
	self
		assert: presenter navigationBPresenter selectedEntity
		equals: entity.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9).
	entity := (self rootsOf: presenter navigationAPresenter) first.
	presenter flameSelected: entity side: #A.
	self
		assert: presenter navigationAPresenter selectedEntity
		equals: entity.
	self
		assert: presenter textPresenter selectionInterval
		equals: (1 to: 6)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testFlameSelectedWithoutEntityChangesNothing [

	| presenter |
	presenter := self treePresenter.
	presenter compactZonesPresenter selectIndex: 2.
	presenter flameSelected: nil side: #A.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testFlamesAreNotRefreshedWithoutRulers [
	"Without window nothing installs the rulers: refreshFlames and entity actions are safe."

	| presenter |
	presenter := self treePresenter.
	presenter refreshFlames.
	presenter refreshNavigations.
	self assert: presenter flameRulerA isNil
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testFlamesNoteWhenOneSideIsUnreadableIsAppendedToTheLegend [

	| presenter file |
	presenter := self typedPresenter.
	file := self unreadableAFileComparison.
	file instVarNamed: 'state' put: #comparable.
	presenter state instVarNamed: 'selectedFile' put: file.
	self
		assert: presenter flamesNote
		equals: 'One side unreadable: flames unavailable'.
	presenter buildLegend.
	self assert: (presenter legendPresenter text asString endsWith:
			 'One side unreadable: flames unavailable')
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testFlamesNoteWhenTheTextsDifferIsAppendedToTheLegend [
	"A file comparable on paper but with differing texts cannot be built from the models (comparable means same texts): injected into the state to exercise the legend."

	| presenter file |
	presenter := self typedPresenter.
	file := self textsDifferFileComparison.
	file instVarNamed: 'state' put: #comparable.
	presenter state instVarNamed: 'selectedFile' put: file.
	self
		assert: presenter flamesNote
		equals: 'Texts differ: flames unavailable'.
	presenter buildLegend.
	self assert: (presenter legendPresenter text asString endsWith:
			 'Texts differ: flames unavailable')
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testGonefileTextsAreNotConsistent [

	| presenter |
	presenter := self treePresenter.
	self selectFileNamed: 'gone.txt' in: presenter.
	self deny: presenter state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testHeatColorAndPaletteAreAvailable [

	| presenter |
	presenter := self treePresenter.
	self assert: (presenter heatColorForDepth: 0) isColor.
	self assert: (presenter heatColorForDepth: 3) isColor.
	self assert: presenter flamePalette notNil
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testIncomparableComparisonDisablesTheNavigationsTheCompactZonesAndTheInfosButton [

	| presenter |
	presenter := self incomparablePresenter.
	self deny: presenter infosButton isEnabled.
	self deny: presenter compactZonesPresenter isEnabled.
	self deny: presenter navigationAPresenter treePresenter isEnabled.
	self deny: presenter navigationBPresenter treePresenter isEnabled.
	self assert: (self rootsOf: presenter navigationAPresenter) isEmpty.
	self assert: (self rootsOf: presenter navigationBPresenter) isEmpty.
	self assert: presenter compactZonesPresenter items isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testInitialExtentIsScaled1500By900 [

	self
		assert: self treePresenter initialExtent
		equals: (MMCFontMetrics scaledExtent: 1500 @ 900)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testNoFlamesNoteWhenTheTextsAreConsistent [

	self assert: self treePresenter flamesNote isNil.
	self assert: self treePresenter state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testRefreshZoneSelectionShowsTheCurrentZoneOfTheState [

	| presenter |
	presenter := self treePresenter.
	presenter state navigator next.
	presenter refreshZoneSelection.
	self
		assert: presenter compactZonesPresenter selection selectedIndex
		equals: 1.
	self
		assert: presenter textPresenter selectionInterval
		equals: (4 to: 6)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testSelectingAZoneRowSelectsItsIntervalInTheText [

	| presenter |
	presenter := self treePresenter.
	presenter compactZonesPresenter selectIndex: 1.
	self
		assert: presenter textPresenter selectionInterval
		equals: (4 to: 6).
	presenter compactZonesPresenter selectIndex: 2.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9).
	self assert: presenter state zoneIndexOfCurrent equals: 2
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testSelectingAnEntityInTheNavigationOfAMovesTheTextSelection [

	| presenter tree |
	presenter := self treePresenter.
	tree := presenter navigationAPresenter treePresenter.
	tree selectItem: tree roots first.
	self
		assert: presenter textPresenter selectionInterval
		equals: (1 to: 6).
	self
		assert: presenter navigationAPresenter selectedEntity
		equals: tree roots first
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testSelectingAnEntityInTheNavigationOfBMovesTheTextSelection [
	"B has Method 1-3 and Attribute 8-9 as roots."

	| presenter tree |
	presenter := self treePresenter.
	tree := presenter navigationBPresenter treePresenter.
	tree selectItem: tree roots last.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9).
	tree selectItem: tree roots first.
	self
		assert: presenter textPresenter selectionInterval
		equals: (1 to: 3)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheBannerIsTheVerdictAndThePointerToTheWarnings [
	"The tree fixture has two warnings (gone.txt): details are not repeated in the banner of a comparable comparison."

	self
		assert: self treePresenter bannerLines asArray
		equals: #( 'Comparison of noname (A) and noname (B)'
			   '2 warning(s): see Infos (Warnings tab)' )
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterLayoutTest >> testTheCodePanelShowsLineNumbersAndStartsAt100 [

	| presenter |
	presenter := self treePresenter.
	self assert: presenter codePanel showsLineNumbers.
	self assert: presenter codePanel zoomPercent equals: 100
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterLayoutTest >> testTheComparisonHasOneZoomControlSharingTheZoomOfTheCodePanel [

	| presenter controls |
	presenter := self treePresenter.
	self
		assert: presenter zoomControls class
		equals: MMCZoomControlsPresenter.
	self assert:
		presenter zoomControls zoomModel == presenter codePanel zoom.
	controls := presenter codePanelLayout children first children
		            select: [ :each |
		            each isKindOf: MMCZoomControlsPresenter ].
	self assert: controls size equals: 1.
	self assert: controls first == presenter zoomControls
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheFlameRulersAndTheInfosDoNotExistWithoutWindow [

	| presenter |
	presenter := self treePresenter.
	self assert: presenter flameRulerA isNil.
	self assert: presenter flameRulerB isNil.
	self assert: presenter infosWindow isNil
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheInfosButtonOpensNoWindowWhenOnlyTheInfosPresenterIsRequested [

	| presenter before |
	World ifNil: [ self skip: 'no world' ].
	before := self windowCount.
	presenter := self treePresenter.
	presenter infosPresenter.
	self assert: self windowCount equals: before.
	self assert: presenter infosWindow isNil
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheNavigationsAreFedByTheFirstRankedFile [
	"a/F1.java: A Method 1-6 (one root), B Method 1-3 and Attribute 8-9 (two roots)."

	| presenter |
	presenter := self treePresenter.
	self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
	self
		assert: (self rootsOf: presenter navigationAPresenter) size
		equals: 1.
	self
		assert: (self rootsOf: presenter navigationBPresenter) size
		equals: 2.
	self
		assert: presenter navigationAPresenter navigator
		equals: (presenter state navigatorFor: #A).
	self
		assert: presenter navigationBPresenter navigator
		equals: (presenter state navigatorFor: #B)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheNavigationsFollowTheSelectedFile [
	"a/b/F2.java: A Class 1-4 and Interface 1-4 (two roots), B Class 1-4 (one root). G.java: one root on each side."

	| presenter |
	presenter := self treePresenter.
	self selectFileNamed: 'a/b/F2.java' in: presenter.
	self
		assert: (self rootsOf: presenter navigationAPresenter) size
		equals: 2.
	self
		assert: (self rootsOf: presenter navigationBPresenter) size
		equals: 1.
	self selectFileNamed: 'G.java' in: presenter.
	self
		assert: (self rootsOf: presenter navigationAPresenter) size
		equals: 1.
	self
		assert: (self rootsOf: presenter navigationBPresenter) size
		equals: 1
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheNavigationsOfAnUnreadableFileAreEmpty [
	"gone.txt is on no disk: no zone, no navigation, no flames note, an empty legend."

	| presenter |
	presenter := self treePresenter.
	self selectFileNamed: 'gone.txt' in: presenter.
	self assert: presenter navigationAPresenter navigator isNil.
	self assert: presenter navigationBPresenter navigator isNil.
	self assert: (self rootsOf: presenter navigationAPresenter) isEmpty.
	self assert: (self rootsOf: presenter navigationBPresenter) isEmpty.
	self assert: presenter compactZonesPresenter items isEmpty.
	self assert: presenter legendPresenter text asString equals: ''.
	self assert: presenter flamesNote isNil
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testTheWidgetsOfTheFivePanesExistWithTheirClasses [

	| presenter |
	presenter := self treePresenter.
	self
		assert: presenter filesPresenter class
		equals: SpTreeTablePresenter.
	self
		assert: presenter navigationAPresenter class
		equals: MMCModelNavigationPresenter.
	self assert: presenter textPresenter class equals: SpTextPresenter.
	self
		assert: presenter navigationBPresenter class
		equals: MMCModelNavigationPresenter.
	self
		assert: presenter compactZonesPresenter class
		equals: SpListPresenter.
	self assert: presenter infosButton class equals: SpButtonPresenter.
	self assert: presenter legendPresenter class equals: SpTextPresenter.
	self assert: presenter bannerPresenter class equals: SpTextPresenter.
	self deny:
		presenter navigationAPresenter == presenter navigationBPresenter
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterLayoutTest >> testTheZoomControlsOpenNoWindowWhenOnlyThePresenterIsRequested [

	| windows |
	windows := self windowCount.
	self treePresenter zoomControls.
	self assert: self windowCount equals: windows
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterLayoutTest >> testTheZoomRowIsOneLineHighAboveTheCodePanel [

	| presenter layout row |
	presenter := self treePresenter.
	layout := presenter codePanelLayout.
	row := layout children first.
	self assert: layout children second == presenter codePanel.
	self
		assert: (layout constraintsFor: row) height
		equals: presenter zoomControls preferredHeight.
	self assert: presenter zoomControls preferredHeight
		< (MMCFontMetrics lineHeight * 2).
	self
		assert: presenter zoomControls preferredHeight
		equals: MMCFontMetrics lineHeight + (MMCFontMetrics scaled: 8)
]

{ #category : 'tests' }
MMCComparisonPresenterLayoutTest >> testZonesFollowTheFileAndTheTypeFilter [

	| presenter |
	presenter := self treePresenter.
	self selectFileNamed: 'G.java' in: presenter.
	self assert: presenter compactZonesPresenter items size equals: 1.
	self selectFileNamed: 'a/b/F2.java' in: presenter.
	self assert: presenter compactZonesPresenter items isEmpty.
	self selectFileNamed: 'a/F1.java' in: presenter.
	presenter typePresenter selectItem: 'Method'.
	self assert: presenter compactZonesPresenter items size equals: 1.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'a/F1.java' 'G.java' )
]
