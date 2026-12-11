Class {
	#name : 'MMCCoverageComparisonLayersTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCCoverageComparisonLayersTest >> incomparableComparisons [
	"A nil model, and two models rooted in different folders."

	| other |
	other := folder / 'other'.
	other ensureCreateDirectory.
	^ {
		  (MMCCoverageComparison between: nil and: modelB).
		  (MMCCoverageComparison
			   between: modelA
			   and: (self newModelOn: other)) }
]

{ #category : 'running' }
MMCCoverageComparisonLayersTest >> setUp [

	super setUp.
	self addTypedFiles
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testFullLayerSummaryComputesEveryFile [

	| c |
	c := self comparison.
	c fullLayerSummary.
	self assert: c isComplete
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testFullLayerSummaryFineSizesAndJaccard [

	| s |
	s := self comparison fullLayerSummary.
	self assert: s fineBothSize equals: 9.
	self assert: s fineOnlyASize equals: 11.
	self assert: s fineOnlyBSize equals: 18.
	self assert: s fineJaccard closeTo: 9 / 29.
	self assert: s fineJaccardRaw closeTo: 9 / 38
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testFullLayerSummaryMeanDepths [

	| s |
	s := self comparison fullLayerSummary.
	self assert: s meanDepthA closeTo: 0.9.
	self assert: s meanDepthB closeTo: 0.54.
	self assert: s meanCoveredDepthA closeTo: 45 / 31.
	self assert: s meanCoveredDepthB closeTo: 1.0
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testFullLayerSummaryOfTheThreeFiles [
	"f1: 36 characters, f2: 10, f3: 4."

	| s |
	s := self comparison fullLayerSummary.
	self assert: s fileCount equals: 3.
	self assert: s size equals: 50.
	self assert: s coveredSizeA equals: 31.
	self assert: s coveredSizeB equals: 27.
	self assert: s surfaceA equals: 45.
	self assert: s surfaceB equals: 27.
	self assert: s surfaceDelta equals: -18.
	self assert: s maxDepthA equals: 3.
	self assert: s maxDepthB equals: 1.
	self assert: s maxDepthDelta equals: -2
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testIncomparableComparisonHasAnEmptyLayerSummary [

	self incomparableComparisons do: [ :each |
			self assert: each layerSummary fileCount equals: 0.
			self assert: each fullLayerSummary fileCount equals: 0.
			self assert: each fullLayerSummary size equals: 0 ]
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testInvalidateEmptiesTheLayerSummary [

	| c |
	c := self comparison.
	c fullLayerSummary.
	c invalidate.
	self assert: c layerSummary fileCount equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryAfterComputeAllEqualsTheFullOne [

	| c |
	c := self comparison.
	c computeAll.
	self
		assert: c layerSummary surfaceA
		equals: c fullLayerSummary surfaceA.
	self
		assert: c layerSummary fineJaccard
		equals: c fullLayerSummary fineJaccard
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryAfterInvalidateAndRecomputationHasTheSameValues [

	| c before after |
	c := self comparison.
	before := c fullLayerSummary.
	c invalidate.
	after := c fullLayerSummary.
	self deny: before identicalTo: after.
	self assert: after surfaceA equals: before surfaceA.
	self assert: after fineJaccard equals: before fineJaccard.
	self assert: after size equals: before size
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryComputesNoFile [

	| c |
	c := self comparison.
	c layerSummary.
	self assert: c computedFileComparisons isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryExcludesFilesThatAreNotComparable [
	"gone.txt is anchored in both models but is not on the disk."

	| c |
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelB.
	c := self comparison.
	self assert: c fullLayerSummary fileCount equals: 3.
	self assert: c fullLayerSummary size equals: 50
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryGrowsWithTheComputedFiles [

	| c |
	c := self comparison.
	c fileComparisonFor: 'f2.txt'.
	self assert: c layerSummary fileCount equals: 1.
	c fileComparisonFor: 'f3.txt'.
	self assert: c layerSummary fileCount equals: 2.
	self assert: c layerSummary size equals: 14
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryIsEmptyBeforeAnyComputation [

	| s |
	s := self comparison layerSummary.
	self assert: s fileCount equals: 0.
	self assert: s size equals: 0.
	self assert: s fineJaccard equals: 1.0
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryOnlyHoldsTheComputedFiles [
	"f2 only: abcdefghij, A Method 1-6, B Method 1-3 and Attribute 8-9."

	| c s |
	c := self comparison.
	c fileComparisonFor: 'f2.txt'.
	s := c layerSummary.
	self assert: s fileCount equals: 1.
	self assert: s size equals: 10.
	self assert: s surfaceA equals: 6.
	self assert: s surfaceB equals: 5.
	self assert: s fineBothSize equals: 3.
	self assert: s fineOnlyASize equals: 3.
	self assert: s fineOnlyBSize equals: 2.
	self assert: s fineJaccard closeTo: 3 / 8
]

{ #category : 'tests' }
MMCCoverageComparisonLayersTest >> testLayerSummaryUsesTheLayerComparisonsCachedInTheFiles [
	"The layer comparison of each file is computed once, whoever asks."

	| c file layer |
	c := self comparison.
	file := c fileComparisonFor: 'f1.txt'.
	c layerSummary.
	layer := file layerComparison.
	c layerSummary.
	self assert: file layerComparison identicalTo: layer
]
