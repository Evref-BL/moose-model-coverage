"
Pure double of a FastTable data source for the sorting strategy: records unsort and sortWith: (no table, no Morph).
"
Class {
	#name : 'MMCComparisonDataSourceStub',
	#superclass : 'Object',
	#instVars : [
		'calls'
	],
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'sorting' }
MMCComparisonDataSourceStub >> calls [

	^ calls ifNil: [ calls := OrderedCollection new ]
]

{ #category : 'sorting' }
MMCComparisonDataSourceStub >> sortWith: aSortFunction [

	self calls add: #sortWith
]

{ #category : 'sorting' }
MMCComparisonDataSourceStub >> unsort [

	self calls add: #unsort
]
