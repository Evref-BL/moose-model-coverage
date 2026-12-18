"
Pure (headless) tests of MMCComparisonColumnSortingStrategy with a recording data source double: the strategy reports #ascending, #descending, #unsorted after each header click.
"
Class {
	#name : 'MMCComparisonColumnSortingStrategyTest',
	#superclass : 'TestCase',
	#instVars : [
		'log'
	],
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> strategy [
	"A strategy on a free column, recording the directions in log."

	log := OrderedCollection new.
	^ (MMCComparisonColumnSortingStrategy
		   column: (FTColumn id: 'x')
		   sortFunction: #yourself ascending)
		  onSort: [ :direction | log add: direction ];
		  yourself
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testHeaderClicksGoAscendingDescendingThenUnsorted [

	| strategy source |
	strategy := self strategy.
	source := MMCComparisonDataSourceStub new.
	3 timesRepeat: [ strategy sortDataSource: source ].
	self
		assert: log asArray
		equals: #( #ascending #descending #unsorted ).
	self assert: strategy sortDirection equals: #unsorted
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testIsAFastTableSortFunctionStrategy [

	self assert:
		(self strategy isKindOf: FTSortFunctionColumnSortingStrategy)
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testStartsUnsorted [

	self assert: self strategy sortDirection equals: #unsorted
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testTheCycleStartsAgainAfterTheDefaultOrder [

	| strategy source |
	strategy := self strategy.
	source := MMCComparisonDataSourceStub new.
	4 timesRepeat: [ strategy sortDataSource: source ].
	self
		assert: log asArray
		equals: #( #ascending #descending #unsorted #ascending ).
	self assert: strategy sortDirection equals: #ascending
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testTheDirectionTracksTheState [

	| strategy source |
	strategy := self strategy.
	source := MMCComparisonDataSourceStub new.
	strategy sortDataSource: source.
	self assert: strategy sortDirection equals: #ascending.
	strategy sortDataSource: source.
	self assert: strategy sortDirection equals: #descending.
	strategy sortDataSource: source.
	self assert: strategy sortDirection equals: #unsorted
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testTheTableStillSortsItsRootsAsUsual [
	"The strategy keeps the sorting of the superclass: one sortWith: per ascending or descending click, one unsort for the third."

	| strategy source |
	strategy := self strategy.
	source := MMCComparisonDataSourceStub new.
	3 timesRepeat: [ strategy sortDataSource: source ].
	self
		assert: source calls asArray
		equals: #( #sortWith #sortWith #unsort )
]

{ #category : 'tests' }
MMCComparisonColumnSortingStrategyTest >> testWithoutCallbackAClickDoesNotFail [

	| strategy source |
	strategy := MMCComparisonColumnSortingStrategy
		            column: (FTColumn id: 'x')
		            sortFunction: #yourself ascending.
	source := MMCComparisonDataSourceStub new.
	strategy sortDataSource: source.
	self assert: strategy sortDirection equals: #ascending
]
