Class {
	#name : 'MMCComparisonLayerRowsTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> labelsOf: aCollectionOfAssociations [

	^ aCollectionOfAssociations collect: [ :each | each key ]
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testHandComputedSurfacesAndDepths [
	"A: Class 1-4 and Method 1-2 (surface 4 + 2, depth 2); B: Class 1-4 (surface 4, depth 1)."

	| rows comparison |
	self
		addTypedFile: 'same.txt'
		text: 'abcd'
		regionsA: {
				{
					FamixJavaClass.
					1.
					4 }.
				{
					FamixJavaMethod.
					1.
					2 } }
		regionsB: { {
				FamixJavaClass.
				1.
				4 } }.
	comparison := self comparison.
	comparison computeAll.
	rows := (MMCComparisonLayerRows from: comparison) rows.
	self assert: (rows at: 1) value equals: '6'.
	self assert: (rows at: 2) value equals: '4'.
	self assert: (rows at: 3) value equals: '2'.
	self assert: (rows at: 4) value equals: '1'
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testIdenticalLayersHaveAFullFineJaccard [

	| rows comparison |
	self
		addTypedFile: 'same.txt'
		text: 'abcd'
		regionsA: { {
				FamixJavaClass.
				1.
				4 } }
		regionsB: { {
				FamixJavaClass.
				1.
				4 } }.
	comparison := self comparison.
	comparison computeAll.
	rows := (MMCComparisonLayerRows from: comparison) rows.
	self assert: (rows at: 5) value equals: '0'.
	self assert: (rows at: 6) value equals: '0'.
	self assert: (rows at: 7) value equals: '4'.
	self assert: (rows at: 8) value equals: '100.0 %'
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testIncomparableComparisonGivesNoRow [

	self assert:
		(MMCComparisonLayerRows from: self incomparableComparison) rows
			isEmpty
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testNilSummaryGivesNoRow [

	self assert: (MMCComparisonLayerRows new
			 setSummary: nil;
			 rows) isEmpty
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testNothingComputedGivesNoRow [

	self addTypedFiles.
	self assert:
		(MMCComparisonLayerRows from: self comparison) rows isEmpty
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testOnlyExcludedFilesGiveNoRow [

	| comparison |
	self addGoneFile.
	comparison := self comparison.
	comparison computeAll.
	self assert: (MMCComparisonLayerRows from: comparison) rows isEmpty
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testRowLabelsAreInDisplayOrder [

	self
		assert: (self labelsOf:
				 (MMCComparisonLayerRows from: self computedTypedComparison) rows)
				asArray
		equals:
			#( 'Surface A' 'Surface B' 'Max depth A' 'Max depth B'
			   'Fine only A' 'Fine only B' 'Fine both' 'Fine Jaccard' )
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testRowValuesFollowTheLayerSummary [

	| comparison rows summary |
	comparison := self computedTypedComparison.
	summary := comparison layerSummary.
	rows := (MMCComparisonLayerRows from: comparison) rows.
	self assert: (rows at: 1) value equals: summary surfaceA printString.
	self assert: (rows at: 2) value equals: summary surfaceB printString.
	self assert: (rows at: 3) value equals: summary maxDepthA printString.
	self assert: (rows at: 4) value equals: summary maxDepthB printString.
	self
		assert: (rows at: 5) value
		equals: summary significantFineOnlyASize printString.
	self
		assert: (rows at: 6) value
		equals: summary significantFineOnlyBSize printString.
	self
		assert: (rows at: 7) value
		equals: summary significantFineBothSize printString.
	self
		assert: (rows at: 8) value
		equals: (MMCComparisonFileRow percentTextOf: summary fineJaccard)
]

{ #category : 'tests' }
MMCComparisonLayerRowsTest >> testRowsAreLabelValueAssociations [

	| rows |
	rows := (MMCComparisonLayerRows from: self computedTypedComparison)
		        rows.
	self assert: rows size equals: 8.
	self assert:
		(rows allSatisfy: [ :each | each isKindOf: Association ]).
	self assert: (rows allSatisfy: [ :each | each value isString ])
]
