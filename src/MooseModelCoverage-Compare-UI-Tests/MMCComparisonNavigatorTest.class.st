Class {
	#name : 'MMCComparisonNavigatorTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonNavigatorTest >> navigator [

	^ MMCComparisonNavigator on: self zoneFileComparison
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testCanGoNextAndPreviousFollowThePosition [

	| navigator |
	navigator := self navigator.
	self assert: navigator canGoNext.
	self deny: navigator canGoPrevious.
	navigator next.
	self assert: navigator canGoNext.
	self deny: navigator canGoPrevious.
	navigator next.
	self assert: navigator canGoNext.
	self assert: navigator canGoPrevious
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testFileWithoutZone [

	| navigator |
	navigator := MMCComparisonNavigator on: self identicalComparison.
	self assert: navigator zones isEmpty.
	self deny: navigator canGoNext.
	self deny: navigator canGoPrevious.
	self assert: navigator next isNil.
	self assert: navigator previous isNil.
	self assert: navigator positionText equals: 'no zone'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testNavigatorKeepsItsFileAndStartsWithoutSelection [

	| navigator |
	navigator := self navigator.
	self
		assert: navigator fileComparison
		identicalTo: self zoneFileComparison.
	self assert: navigator currentZone isNil.
	self assert: navigator selectionInterval isNil.
	self assert: navigator typeName isNil.
	self assert: navigator positionText equals: 'no zone'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testNextAtStartSelectsTheFirstZone [

	| navigator |
	navigator := self navigator.
	self assert: navigator next identicalTo: navigator zones first.
	self assert: navigator currentZone identicalTo: navigator zones first.
	self assert: navigator positionText equals: 'zone 1 / 6'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testNextWalksEveryZoneThenStaysOnTheLastOneWithoutWrapping [

	| navigator |
	navigator := self navigator.
	navigator zones do: [ :each |
		self assert: navigator next identicalTo: each ].
	self assert: navigator positionText equals: 'zone 6 / 6'.
	self deny: navigator canGoNext.
	self assert: navigator next identicalTo: navigator zones last.
	self assert: navigator positionText equals: 'zone 6 / 6'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testNilFileGivesANavigatorWithoutZone [

	| navigator |
	navigator := MMCComparisonNavigator on: nil.
	self assert: navigator zones isEmpty.
	self deny: navigator canGoNext.
	self deny: navigator canGoPrevious.
	self assert: navigator next isNil.
	self assert: navigator positionText equals: 'no zone'.
	self assert: navigator selectionInterval isNil.
	self assert:
		(MMCComparisonNavigator on: nil typeName: 'Method') zones isEmpty
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testNotComparableFileGivesNoZone [

	| navigator |
	navigator := MMCComparisonNavigator on:
		             self unreadableAFileComparison.
	self assert: navigator zones isEmpty.
	self deny: navigator canGoNext
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testPreviousAtStartDoesNothing [

	| navigator |
	navigator := self navigator.
	self assert: navigator previous isNil.
	self assert: navigator currentZone isNil.
	self deny: navigator canGoPrevious
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testPreviousWalksBackAndStaysOnTheFirstZone [

	| navigator |
	navigator := self navigator.
	navigator selectZone: navigator zones last.
	self assert: navigator previous identicalTo: (navigator zones at: 5).
	self assert: navigator positionText equals: 'zone 5 / 6'.
	navigator selectZone: navigator zones first.
	self deny: navigator canGoPrevious.
	self assert: navigator previous identicalTo: navigator zones first.
	self assert: navigator positionText equals: 'zone 1 / 6'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testSelectZoneNilClearsTheSelection [

	| navigator |
	navigator := self navigator.
	navigator next.
	navigator selectZone: nil.
	self assert: navigator currentZone isNil.
	self assert: navigator positionText equals: 'no zone'.
	self assert: navigator selectionInterval isNil
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testSelectZoneOfAnotherFileIsIgnored [

	| navigator |
	navigator := MMCComparisonNavigator on: self handComparison.
	navigator selectZone: self zoneFileComparison divergenceZones first.
	self assert: navigator currentZone isNil
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testSelectZoneOutsideTheFilteredZonesIsIgnored [
	"Zone 3 (Enum) is not a Method zone."

	| navigator enumZone |
	navigator := MMCComparisonNavigator
		             on: self zoneFileComparison
		             typeName: 'Method'.
	enumZone := self zoneFileComparison divergenceZones at: 3.
	navigator selectZone: enumZone.
	self assert: navigator currentZone isNil.
	navigator next.
	navigator selectZone: enumZone.
	self assert: navigator currentZone identicalTo: navigator zones first
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testSelectZoneSelectsAZoneOfTheFile [

	| navigator |
	navigator := self navigator.
	navigator selectZone: (navigator zones at: 3).
	self
		assert: navigator currentZone
		identicalTo: (navigator zones at: 3).
	self assert: navigator positionText equals: 'zone 3 / 6'.
	self assert: navigator next identicalTo: (navigator zones at: 4)
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testSelectionIntervalIsTheIntervalOfTheCurrentZone [

	| navigator |
	navigator := self navigator.
	navigator next.
	self assert: navigator selectionInterval equals: (5 to: 5).
	navigator next.
	self assert: navigator selectionInterval equals: (8 to: 13)
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testSingleZoneFile [
	"abc... a single character covered only in A: one zone."

	| navigator |
	navigator := MMCComparisonNavigator on: self oneCharacterComparison.
	self assert: navigator zones size equals: 1.
	self assert: navigator canGoNext.
	navigator next.
	self assert: navigator positionText equals: 'zone 1 / 1'.
	self deny: navigator canGoNext.
	self deny: navigator canGoPrevious.
	self assert: navigator selectionInterval equals: (1 to: 1).
	navigator next.
	navigator previous.
	self assert: navigator positionText equals: 'zone 1 / 1'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testTypeFilterKeepsTheZonesInvolvingTheType [
	"Method: zones 1, 2 and 4."

	| navigator |
	navigator := MMCComparisonNavigator
		             on: self zoneFileComparison
		             typeName: 'Method'.
	self assert: navigator typeName equals: 'Method'.
	self assert: navigator zones size equals: 3.
	self assert: (navigator zones allSatisfy: [ :each |
			 each typeNames includes: 'Method' ]).
	self assert: navigator zones asArray equals: {
			self zoneFileComparison divergenceZones first.
			(self zoneFileComparison divergenceZones at: 2).
			(self zoneFileComparison divergenceZones at: 4) }
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testTypeFilterMissGivesNoZone [

	| navigator |
	navigator := MMCComparisonNavigator
		             on: self zoneFileComparison
		             typeName: 'NoSuchType'.
	self assert: navigator zones isEmpty.
	self deny: navigator canGoNext.
	self deny: navigator canGoPrevious.
	self assert: navigator next isNil.
	self assert: navigator positionText equals: 'no zone'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testTypeFilterPositionTextCountsTheFilteredZones [

	| navigator |
	navigator := MMCComparisonNavigator
		             on: self zoneFileComparison
		             typeName: 'Class'.
	self assert: navigator zones size equals: 3.
	navigator
		next;
		next;
		next.
	self assert: navigator positionText equals: 'zone 3 / 3'.
	self
		assert: navigator currentZone
		identicalTo: self zoneFileComparison divergenceZones last.
	self deny: navigator canGoNext
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testTypeNameResetsTheCurrentZone [

	| navigator |
	navigator := self navigator.
	navigator
		next;
		next.
	navigator typeName: 'Method'.
	self assert: navigator currentZone isNil.
	self assert: navigator positionText equals: 'no zone'.
	navigator next.
	self assert: navigator positionText equals: 'zone 1 / 3'.
	navigator typeName: nil.
	self assert: navigator currentZone isNil.
	self assert: navigator zones size equals: 6
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testZoneLabels [

	| navigator |
	navigator := self navigator.
	self
		assert: (navigator zoneLabelFor: navigator zones first)
		equals: 'onlyA lines 1-1 [Class, Method]'.
	self
		assert: (navigator zoneLabelFor: (navigator zones at: 2))
		equals: 'onlyA lines 1-2 [Class, Method]'.
	self
		assert: (navigator zoneLabelFor: (navigator zones at: 3))
		equals: 'onlyB lines 2-2 [Enum]'.
	self
		assert: (navigator zoneLabelFor: navigator zones last)
		equals: 'onlyB lines 3-3 [Class]'
]

{ #category : 'tests' }
MMCComparisonNavigatorTest >> testZonesAreTheZonesOfTheFileInOrder [

	self assert: self navigator zones size equals: 6.
	self
		assert: self navigator zones asArray
		equals: self zoneFileComparison divergenceZones asArray
]
