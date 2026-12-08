"
I am a presentation row for the divergence of one entity type: sizes only in A, only in B, in both, divergence and its share of the total divergence.
"
Class {
	#name : 'MMCComparisonTypeRow',
	#superclass : 'Object',
	#instVars : [
		'typeComparison',
		'totalDivergence'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonTypeRow class >> on: aTypeComparison totalDivergence: aNumber [
	"aNumber is the total significant divergence the share is measured against."

	^ self new
		  setTypeComparison: aTypeComparison
		  totalDivergence: aNumber
]

{ #category : 'instance creation' }
MMCComparisonTypeRow class >> rowsFrom: aCoverageComparison [
	"Answer the rows of the types of aCoverageComparison (files already computed), by descending share. Empty when it is not comparable."

	| types total |
	aCoverageComparison isComparable ifFalse: [ ^ OrderedCollection new ].
	types := aCoverageComparison typeComparisons.
	total := types isEmpty
		         ifTrue: [ 0 ]
		         ifFalse: [ types first totalSignificantDivergenceSize ].
	^ (types collect: [ :each | self on: each totalDivergence: total ])
		  asArray sorted: [ :a :b |
			  a divergence > b divergence or: [
				  a divergence = b divergence and: [ a typeName <= b typeName ] ] ]
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> both [

	^ typeComparison significantBothSize
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> divergence [
	"Significant divergence size (onlyA + onlyB)."

	^ typeComparison significantDivergenceSize
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> onlyA [
	"Significant characters covered only in A."

	^ typeComparison significantOnlyASize
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> onlyB [

	^ typeComparison significantOnlyBSize
]

{ #category : 'printing' }
MMCComparisonTypeRow >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self typeName;
		nextPut: $)
]

{ #category : 'initialization' }
MMCComparisonTypeRow >> setTypeComparison: aTypeComparison totalDivergence: aNumber [

	typeComparison := aTypeComparison.
	totalDivergence := aNumber
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> share [
	"Ratio 0..1 of the total divergence, nil when the total is 0."

	totalDivergence = 0 ifTrue: [ ^ nil ].
	^ (self divergence / totalDivergence) asFloat
]

{ #category : 'texts' }
MMCComparisonTypeRow >> shareText [
	"Share as a percent text ('-' when not available)."

	^ MMCComparisonFileRow percentTextOf: self share
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> typeComparison [

	^ typeComparison
]

{ #category : 'accessing' }
MMCComparisonTypeRow >> typeName [

	^ typeComparison typeName
]
