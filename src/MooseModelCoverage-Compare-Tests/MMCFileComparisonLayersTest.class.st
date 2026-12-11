Class {
	#name : 'MMCFileComparisonLayersTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testDifferentTextsGiveNoLayerComparison [

	self assert: (self
			 fileComparisonOfText: 'abc'
			 ranges: { (1 -> 2) }
			 andText: 'abd'
			 ranges: { (2 -> 3) }) layerComparison isNil
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testEverySampleComparisonHasConsistentFineSizes [

	self allSampleComparisons do: [ :each |
			| l |
			l := each layerComparison.
			self assert: l size equals: each size.
			self assert: l significantFineBothSize <= l fineBothSize.
			self assert: l jaccard >= 0.0.
			self assert: l jaccard <= 1.0 ]
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testIdenticalFileHasAFineJaccardOfOne [

	self
		assert: self identicalComparison layerComparison jaccard
		equals: 1.0
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testLayerComparisonAfterInvalidateIsANewObjectWithTheSameValues [

	| comparison before after |
	self addZoneFileNamed: 'f.txt'.
	comparison := self comparison.
	before := (comparison fileComparisonFor: 'f.txt') layerComparison.
	comparison invalidate.
	after := (comparison fileComparisonFor: 'f.txt') layerComparison.
	self deny: before == after.
	self assert: after surfaceA equals: before surfaceA.
	self assert: after jaccard equals: before jaccard
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testLayerComparisonIsComputedByTheFirstRequest [

	| c |
	c := self zoneFileComparison.
	c layerComparison.
	self assert: (c instVarNamed: 'layerComparison') isNotNil
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testLayerComparisonIsNotComputedAtCreation [

	self assert:
		(self zoneFileComparison instVarNamed: 'layerComparison') isNil
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testLayerComparisonIsTheSameObjectOnEachRequest [

	| c |
	c := self zoneFileComparison.
	self assert: c layerComparison identicalTo: c layerComparison
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testLayerComparisonOfTheZoneFixture [

	| l |
	l := self zoneFileComparison layerComparison.
	self assert: l size equals: 36.
	self assert: l fineBothSize equals: 2.
	self assert: l fineOnlyASize equals: 8.
	self assert: l fineOnlyBSize equals: 16.
	self assert: l jaccard closeTo: 2 / 17.
	self assert: l jaccardRaw closeTo: 2 / 26.
	self assert: l surfaceA equals: 31.
	self assert: l surfaceB equals: 18.
	self assert: l surfaceDelta equals: -13.
	self assert: l maxDepthA equals: 3.
	self assert: l maxDepthB equals: 1
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testLayerComparisonUsesTheLayerProfilesOfTheCoverages [

	| c |
	c := self zoneFileComparison.
	self
		assert: c layerComparison surfaceA
		equals: c coverageA layerProfile totalSurface.
	self
		assert: c layerComparison surfaceB
		equals: c coverageB layerProfile totalSurface.
	self
		assert: c layerComparison coveredSizeA
		equals: c coverageA layerProfile coveredSize
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testUnreadableBothGivesNoLayerComparison [

	self assert: (self
			 fileComparisonOfText: nil
			 ranges: #(  )
			 andText: nil
			 ranges: #(  )) layerComparison isNil
]

{ #category : 'tests' }
MMCFileComparisonLayersTest >> testUnreadableSideGivesNoLayerComparison [

	self assert: (self
			 fileComparisonOfText: 'abc'
			 ranges: { (1 -> 2) }
			 andText: nil
			 ranges: #(  )) layerComparison isNil
]
