Class {
	#name : 'MMCComparisonViewStateZonesTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> labelsOf: aState [

	^ aState zoneRows collect: [ :each | each label ]
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> stateSelecting: aName [

	| state |
	state := MMCComparisonViewState on: self computedTreeComparison.
	state selectFileNamed: aName.
	^ state
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testNavigatorContinuesFromZoneSelectedByIndex [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state selectZoneAt: 1.
	state navigator next.
	self assert: state zoneIndexOfCurrent equals: 2.
	state navigator previous.
	self assert: state zoneIndexOfCurrent equals: 1
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testNavigatorFollowsTypeFilter [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state typeName: 'Attribute'.
	state navigator next.
	self assert: state zoneIndexOfCurrent equals: 1.
	self assert: state selectionInterval equals: (8 to: 9)
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testNavigatorNextAndPreviousFollowZoneIndex [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state navigator next.
	self assert: state zoneIndexOfCurrent equals: 1.
	self assert: state selectionInterval equals: (4 to: 6).
	state navigator next.
	self assert: state zoneIndexOfCurrent equals: 2.
	self assert: state selectionInterval equals: (8 to: 9).
	state navigator previous.
	self assert: state zoneIndexOfCurrent equals: 1
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectZoneAtAnswersIntervalOfZone [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self assert: (state selectZoneAt: 1) equals: (4 to: 6).
	self assert: state selectionInterval equals: (4 to: 6).
	self assert: state zoneIndexOfCurrent equals: 1.
	self assert: (state selectZoneAt: 2) equals: (8 to: 9).
	self assert: state selectionInterval equals: (8 to: 9).
	self assert: state zoneIndexOfCurrent equals: 2
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectZoneAtIsOneBasedOverFilteredRows [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state typeName: 'Attribute'.
	self assert: (state selectZoneAt: 1) equals: (8 to: 9).
	self assert: (state selectZoneAt: 2) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectZoneAtOutOfRangeClearsSelection [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state selectZoneAt: 2.
	self assert: (state selectZoneAt: 3) isNil.
	self assert: state zoneIndexOfCurrent equals: 0.
	self assert: state selectionInterval isNil.
	state selectZoneAt: 1.
	self assert: (state selectZoneAt: 0) isNil.
	self assert: state zoneIndexOfCurrent equals: 0.
	state selectZoneAt: 1.
	self assert: (state selectZoneAt: -1) isNil.
	self assert: state zoneIndexOfCurrent equals: 0
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectZoneNilClears [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state selectZoneAt: 1.
	self assert: (state selectZone: nil) isNil.
	self assert: state zoneIndexOfCurrent equals: 0.
	self assert: state selectionInterval isNil
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectZoneOutsideFilteredListIsIgnored [

	| state methodZone |
	state := self stateSelecting: 'a/F1.java'.
	methodZone := state zoneRows first zone.
	state typeName: 'Attribute'.
	self assert: (state selectZone: methodZone) isNil.
	self assert: state zoneIndexOfCurrent equals: 0.
	state selectZoneAt: 1.
	self assert: (state selectZone: methodZone) equals: (8 to: 9).
	self assert: state zoneIndexOfCurrent equals: 1
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectZoneWithRowZone [

	| state row |
	state := self stateSelecting: 'a/F1.java'.
	row := state zoneRows last.
	self assert: (state selectZone: row zone) equals: (8 to: 9).
	self assert: state zoneIndexOfCurrent equals: 2
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testSelectionIsResetByFileSelection [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state selectZoneAt: 2.
	state selectFileNamed: 'G.java'.
	self assert: state zoneIndexOfCurrent equals: 0.
	self assert: state selectionInterval isNil
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testTypeFilterRestrictsZoneRows [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state typeName: 'Attribute'.
	self
		assert: (self labelsOf: state) asArray
		equals: #( 'onlyB lines 1-1 [Attribute]' ).
	self assert: state zoneRows first index equals: 1.
	state typeName: 'Method'.
	self
		assert: (self labelsOf: state) asArray
		equals: #( 'onlyA lines 1-1 [Method]' ).
	state typeName: 'Class'.
	self assert: state zoneRows isEmpty.
	state typeName: nil.
	self assert: state zoneRows size equals: 2
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testTypeFilterSurvivesFileSelection [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state typeName: 'Attribute'.
	state selectFileNamed: 'G.java'.
	self assert: state zoneRows isEmpty.
	state typeName: 'Method'.
	self
		assert: (self labelsOf: state) asArray
		equals: #( 'onlyA lines 1-1 [Method]' ).
	state selectFileNamed: 'a/F1.java'.
	self assert: state zoneRows size equals: 1
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testZoneIndexOfCurrentIsZeroInitially [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self assert: state zoneIndexOfCurrent equals: 0.
	self assert: state selectionInterval isNil
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testZoneRowsEmptyWhenFileHasNoDivergence [

	| state |
	state := self stateSelecting: 'a/b/F2.java'.
	self assert: state zoneRows isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testZoneRowsEmptyWhenSelectionCleared [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state select: nil.
	self assert: state zoneRows isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testZoneRowsEmptyWithoutSelection [

	| state |
	state := MMCComparisonViewState on: self computedTreeComparison.
	self assert: state zoneRows isEmpty.
	self assert: (state selectZoneAt: 1) isNil.
	self assert: state selectionInterval isNil.
	self assert: state zoneIndexOfCurrent equals: 0
]

{ #category : 'tests' }
MMCComparisonViewStateZonesTest >> testZoneRowsOfSelectedFile [

	| state rows |
	state := self stateSelecting: 'a/F1.java'.
	rows := state zoneRows.
	self assert: rows size equals: 2.
	self
		assert: (rows collect: [ :each | each index ]) asArray
		equals: #( 1 2 ).
	self
		assert: (self labelsOf: state) asArray
		equals:
		#( 'onlyA lines 1-1 [Method]' 'onlyB lines 1-1 [Attribute]' ).
	self
		assert: (rows collect: [ :each | each zone ]) asArray
		equals: state navigator zones asArray
]
