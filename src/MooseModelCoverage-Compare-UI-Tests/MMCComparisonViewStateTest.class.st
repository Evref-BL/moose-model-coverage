Class {
	#name : 'MMCComparisonViewStateTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonViewStateTest >> stateOfComputedFiles [

	^ MMCComparisonViewState on: self computedTypedComparisonWithGoneFile
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testAggregatesAreEmptyUntilTheCallerComputesTheFiles [
	"The state never calls computeAll."

	| state |
	self addTypedFiles.
	state := MMCComparisonViewState on: self comparison.
	self assert: state rows isEmpty.
	self assert: state typeRows isEmpty.
	self assert: state layerRows isEmpty.
	self deny: state comparison isComplete
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testColorPlanOfAnExcludedFileIsEmpty [

	| state |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'gone.txt'.
	self assert: (state colorPlanFor: #light) decoratorSpecs isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testColorPlanOfTheSelectedFile [

	| state plan |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'f1.txt'.
	plan := state colorPlanFor: #dark.
	self assert: plan theme equals: #dark.
	self assert: plan decoratorSpecs size equals: 10.
	self assert: plan legendEntries size equals: 3
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testColorPlanWithoutSelectionIsEmpty [

	| plan |
	plan := self stateOfComputedFiles colorPlanFor: #light.
	self assert: plan decoratorSpecs isEmpty.
	self assert: plan legendEntries isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testEmptyComparisonOfModelsWithoutFile [

	| state |
	state := MMCComparisonViewState on: (MMCCoverageComparison
			          between: (self newModelOn: folder)
			          and: (self newModelOn: folder)).
	self assert: state rows isEmpty.
	self assert: state typeRows isEmpty.
	self assert: state layerRows isEmpty.
	self deny: state header isComparable
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testHeaderIsTheHeaderOfTheComparison [

	| state |
	state := self stateOfComputedFiles.
	self assert: state header isComparable.
	self
		assert: (state header detailLines at: 3)
		equals:
		'Files: 4 common, 0 only in A, 0 only in B, 1 excluded, 2 divergent'.
	self assert: state header hasWarnings
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testIncomparableComparisonGivesEmptyView [

	| state |
	state := MMCComparisonViewState on: self incomparableComparison.
	self assert: state rows isEmpty.
	self assert: state typeRows isEmpty.
	self assert: state layerRows isEmpty.
	self deny: state header isComparable.
	self assert:
		(state header bannerText beginsWith: 'Comparison impossible: ').
	self assert: state header warningLines isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testIncomparableComparisonSelectsNothing [

	| state |
	state := MMCComparisonViewState on: self incomparableComparison.
	state selectFileNamed: 'f1.txt'.
	self assert: state selectedFile isNil.
	self assert: state navigator zones isEmpty.
	self assert: (state colorPlanFor: #light) decoratorSpecs isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testLayerRowsComeFromTheComputedFiles [

	self assert: self stateOfComputedFiles layerRows size equals: 8
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testOnKeepsTheComparison [

	| comparison |
	comparison := self computedTypedComparison.
	self
		assert: (MMCComparisonViewState on: comparison) comparison
		identicalTo: comparison
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testRowsAreTheFilteredAndSortedFileRows [

	| state |
	state := self stateOfComputedFiles.
	self
		assert: (self namesOf: state rows) asArray
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	state filter mode: #divergent.
	self
		assert: (self namesOf: state rows) asArray
		equals: #( 'f1.txt' 'f2.txt' ).
	state filter sortBy: #file ascending: false.
	self
		assert: (self namesOf: state rows) asArray
		equals: #( 'f2.txt' 'f1.txt' )
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectANewFileResetsTheNavigator [

	| state |
	state := self stateOfComputedFiles.
	state select: state rows first.
	state navigator next.
	self assert: state navigator positionText equals: 'zone 1 / 6'.
	state select: (state rows at: 2).
	self assert: state navigator currentZone isNil.
	self assert: state navigator zones size equals: 2
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectARowSelectsItsFile [

	| state row |
	state := self stateOfComputedFiles.
	row := state rows first.
	state select: row.
	self assert: state selectedFile identicalTo: row fileComparison.
	self
		assert: state navigator fileComparison
		identicalTo: row fileComparison.
	self assert: state navigator zones size equals: 6
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectAnExcludedFileGivesAnEmptyNavigator [

	| state |
	state := self stateOfComputedFiles.
	state select: state rows last.
	self assert: state selectedFile relativeName equals: 'gone.txt'.
	self assert: state navigator zones isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectFileNamed [

	| state |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'f1.txt'.
	self assert: state selectedFile relativeName equals: 'f1.txt'.
	self assert: state navigator zones size equals: 6
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectFileNamedComputesTheFileOnDemand [

	| state |
	self addTypedFiles.
	state := MMCComparisonViewState on: self comparison.
	state selectFileNamed: 'f2.txt'.
	self assert: state selectedFile relativeName equals: 'f2.txt'.
	self assert: state navigator zones size equals: 2.
	self assert: (self namesOf: state rows) asArray equals: #( 'f2.txt' )
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectFileNamedUnknownClearsTheSelection [

	| state |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'f1.txt'.
	state selectFileNamed: 'unknown.txt'.
	self assert: state selectedFile isNil.
	self assert: state navigator zones isEmpty
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testSelectNilClearsTheSelection [

	| state |
	state := self stateOfComputedFiles.
	state select: state rows first.
	state select: nil.
	self assert: state selectedFile isNil.
	self assert: state navigator zones isEmpty.
	self assert: state navigator currentZone isNil
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testStartsWithoutSelectionAndWithDefaultFilter [

	| state |
	state := self stateOfComputedFiles.
	self assert: state selectedFile isNil.
	self assert: state filter mode equals: #all.
	self assert: state filter typeName isNil.
	self assert: state navigator zones isEmpty.
	self assert: state navigator positionText equals: 'no zone'
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testTypeNameFiltersTheRowsAndTheZones [

	| state |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'f1.txt'.
	state typeName: 'Method'.
	self
		assert: (self namesOf: state rows) asArray
		equals: #( 'f1.txt' 'f2.txt' ).
	self assert: state navigator zones size equals: 3.
	self assert: state filter typeName equals: 'Method'.
	self assert: state navigator typeName equals: 'Method'
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testTypeNameIsKeptWhenSelectingAnotherFile [

	| state |
	state := self stateOfComputedFiles.
	state typeName: 'Enum'.
	state selectFileNamed: 'f1.txt'.
	self assert: state navigator zones size equals: 1.
	state selectFileNamed: 'f2.txt'.
	self assert: state navigator zones isEmpty.
	self assert: state navigator typeName equals: 'Enum'
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testTypeNameMissGivesNoRowAndNoZone [

	| state |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'f1.txt'.
	state typeName: 'NoSuchType'.
	self assert: state rows isEmpty.
	self assert: state navigator zones isEmpty.
	state typeName: nil.
	self assert: state rows size equals: 4.
	self assert: state navigator zones size equals: 6
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testTypeNameResetsTheCurrentZone [

	| state |
	state := self stateOfComputedFiles.
	state selectFileNamed: 'f1.txt'.
	state navigator next.
	state typeName: 'Class'.
	self assert: state navigator currentZone isNil.
	self assert: state navigator positionText equals: 'no zone'
]

{ #category : 'tests' }
MMCComparisonViewStateTest >> testTypeRowsComeFromTheComputedFiles [

	| state |
	state := self stateOfComputedFiles.
	self
		assert: (state typeRows collect: [ :each | each typeName ]) asArray
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' 'Interface' )
]
