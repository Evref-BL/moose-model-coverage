Class {
	#name : 'MMCLayerComparisonSummaryTest',
	#superclass : 'MMCComparisonTestCase',
	#instVars : [
		'layersCache'
	],
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCLayerComparisonSummaryTest >> layers [
	"The layer comparisons of f1, f2 and f3 of addTypedFiles, built once per test."

	^ layersCache ifNil: [ | c |
		  self addTypedFiles.
		  c := self comparison.
		  layersCache := #( 'f1.txt' 'f2.txt' 'f3.txt' ) collect: [ :name |
			                 (c fileComparisonFor: name) layerComparison ] ]
]

{ #category : 'helpers' }
MMCLayerComparisonSummaryTest >> summary [

	^ MMCLayerComparisonSummary comparisons: self layers
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testCoveredSizesAreSummed [
	"A: 21 + 6 + 4; B: 18 + 5 + 4."

	self assert: self summary coveredSizeA equals: 31.
	self assert: self summary coveredSizeB equals: 27
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testEmptySummaryHasAFineJaccardOfOne [

	self assert: MMCLayerComparisonSummary empty fineJaccard equals: 1.0.
	self
		assert: MMCLayerComparisonSummary empty fineJaccardRaw
		equals: 1.0
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testEmptySummaryHasNoFile [

	| s |
	s := MMCLayerComparisonSummary empty.
	self assert: s fileCount equals: 0.
	self assert: s size equals: 0.
	self assert: s surfaceA equals: 0.
	self assert: s surfaceDelta equals: 0.
	self assert: s maxDepthA equals: 0.
	self assert: s maxDepthB equals: 0.
	self assert: s maxDepthDelta equals: 0
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testEmptySummaryHasNoMeanDepth [

	| s |
	s := MMCLayerComparisonSummary empty.
	self assert: s meanDepthA isNil.
	self assert: s meanDepthB isNil.
	self assert: s meanCoveredDepthA isNil.
	self assert: s meanCoveredDepthB isNil
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testFileCountIsTheNumberOfComparisons [

	self assert: self summary fileCount equals: 3
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testFineJaccardIsGlobalAndSignificant [
	"9 / (9 + 9 + 11)."

	self assert: self summary fineJaccard closeTo: 9 / 29
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testFineJaccardIsNotTheMeanOfTheFileJaccards [

	| mean |
	mean := (self layers inject: 0 into: [ :a :each | a + each jaccard ])
	        / 3.
	self deny: mean closeTo: self summary fineJaccard
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testFineJaccardRawIsGlobalAndRaw [
	"9 / (9 + 11 + 18)."

	self assert: self summary fineJaccardRaw closeTo: 9 / 38
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testMaxDepthIsNotTheSum [

	self assert: self summary maxDepthA < self summary surfaceA
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testMaxDepthsAreTheGreatestOnes [
	"A: 3, 1, 2; B: 1, 1, 1."

	self assert: self summary maxDepthA equals: 3.
	self assert: self summary maxDepthB equals: 1.
	self assert: self summary maxDepthDelta equals: -2
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testMeanCoveredDepthsAreTheTotalSurfaceOverTheTotalCoveredSize [

	self assert: self summary meanCoveredDepthA closeTo: 45 / 31.
	self assert: self summary meanCoveredDepthB closeTo: 1.0
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testMeanDepthIsNotTheMeanOfTheMeans [
	"(31/36 + 6/10 + 8/4) / 3 is not 0.9."

	| means |
	means := self layers collect: [ :each | each meanDepthA ].
	self
		deny: (means inject: 0 into: [ :a :b | a + b ]) / 3
		closeTo: self summary meanDepthA
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testMeanDepthsAreTheTotalSurfaceOverTheTotalSize [

	self assert: self summary meanDepthA closeTo: 45 / 50.
	self assert: self summary meanDepthB closeTo: 27 / 50
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testPrintString [

	self
		assert: self summary printString
		equals: 'MMCLayerComparisonSummary(3 files, fine jaccard '
			, (9 / 29) asFloat printString , ')'
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testRawFineSizesAreSummed [
	"both 2 + 3 + 4, only A 8 + 3 + 0, only B 16 + 2 + 0."

	| s |
	s := self summary.
	self assert: s fineBothSize equals: 9.
	self assert: s fineOnlyASize equals: 11.
	self assert: s fineOnlyBSize equals: 18.
	self assert: s fineSizeA equals: 20.
	self assert: s fineSizeB equals: 27
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testSignificantFineSizesAreSummed [
	"both 2 + 3 + 4, only A 6 + 3 + 0, only B 9 + 2 + 0."

	| s |
	s := self summary.
	self assert: s significantFineBothSize equals: 9.
	self assert: s significantFineOnlyASize equals: 9.
	self assert: s significantFineOnlyBSize equals: 11.
	self assert: s significantFineSizeA equals: 18.
	self assert: s significantFineSizeB equals: 20
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testSizeIsTheSumOfTheSizes [
	"36 + 10 + 4."

	self assert: self summary size equals: 50
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testSummaryOfNoComparisonEqualsEmpty [

	self
		assert: (MMCLayerComparisonSummary comparisons: #(  )) fileCount
		equals: 0
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testSummaryOfOneComparisonHasItsValues [

	| l s |
	l := self layers first.
	s := MMCLayerComparisonSummary comparisons: { l }.
	self assert: s fileCount equals: 1.
	self assert: s surfaceA equals: l surfaceA.
	self assert: s fineJaccard equals: l jaccard.
	self assert: s fineJaccardRaw equals: l jaccardRaw.
	self assert: s meanDepthA equals: l meanDepthA
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testSurfaceDeltaIsBMinusA [

	self assert: self summary surfaceDelta equals: -18
]

{ #category : 'tests' }
MMCLayerComparisonSummaryTest >> testSurfacesAreSummed [
	"A: 31 + 6 + 8 (Class and Interface on 1-4); B: 18 + 5 + 4."

	self assert: self summary surfaceA equals: 45.
	self assert: self summary surfaceB equals: 27
]
