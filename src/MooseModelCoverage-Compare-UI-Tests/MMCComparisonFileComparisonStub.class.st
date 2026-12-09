"
Pure double of an MMCFileComparison answering only isComparable and layerComparison (nil), to test a comparable file without layer comparison.
"
Class {
	#name : 'MMCComparisonFileComparisonStub',
	#superclass : 'Object',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'accessing' }
MMCComparisonFileComparisonStub >> isComparable [

	^ true
]

{ #category : 'accessing' }
MMCComparisonFileComparisonStub >> layerComparison [

	^ nil
]

{ #category : 'accessing' }
MMCComparisonFileComparisonStub >> relativeName [

	^ 'stub.txt'
]
