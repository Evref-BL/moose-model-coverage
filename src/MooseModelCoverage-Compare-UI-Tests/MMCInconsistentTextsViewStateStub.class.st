"
Test stub: a view state whose texts of the two sides are never consistent (a real fixture cannot make them differ since the two models of a comparison share their root folder).
"
Class {
	#name : 'MMCInconsistentTextsViewStateStub',
	#superclass : 'MMCComparisonViewState',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'sides' }
MMCInconsistentTextsViewStateStub >> textsAreConsistent [

	^ false
]
