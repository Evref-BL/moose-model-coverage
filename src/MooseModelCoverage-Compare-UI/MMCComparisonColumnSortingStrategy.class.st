"
Sorting strategy of a column of the files tree: the table only sorts the roots of a tree, so after a header click it tells (onSort) the new sort state, #ascending, #descending or #unsorted, to the presenter which rebuilds the whole tree sorted.
"
Class {
	#name : 'MMCComparisonColumnSortingStrategy',
	#superclass : 'FTSortFunctionColumnSortingStrategy',
	#instVars : [
		'onSort'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'sorting' }
MMCComparisonColumnSortingStrategy >> onSort: aOneArgumentBlock [
	"Evaluated with #ascending, #descending or #unsorted after each header click."

	onSort := aOneArgumentBlock
]

{ #category : 'sorting' }
MMCComparisonColumnSortingStrategy >> sortDataSource: aDataSource [
	"Sort the roots as usual, then let the presenter rebuild the tree. A tree data source cannot #unsort (it loses its root children): going back to unsorted only resets the state, and the presenter restores the default order."

	(self sortDirection = #descending and: [
		 aDataSource isKindOf: FTTreeDataSource ])
		ifTrue: [ self reset ]
		ifFalse: [ super sortDataSource: aDataSource ].
	onSort ifNotNil: [ onSort value: self sortDirection ]
]

{ #category : 'sorting' }
MMCComparisonColumnSortingStrategy >> sortDirection [
	"#ascending, #descending or #unsorted according to the current state."

	self state isSorted ifFalse: [ ^ #unsorted ].
	^ (self state isKindOf: FTAscendingSortingState)
		  ifTrue: [ #ascending ]
		  ifFalse: [ #descending ]
]
