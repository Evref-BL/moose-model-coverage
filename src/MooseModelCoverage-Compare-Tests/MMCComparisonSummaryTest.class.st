"
Tests of MMCComparisonSummary, with values computed by hand.
"
Class {
	#name : 'MMCComparisonSummaryTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCComparisonSummaryTest >> excludedComparison [

	^ self
		  fileComparisonOfText: 'abcdef'
		  ranges: { (1 -> 3) }
		  andText: 'abcdeg'
		  ranges: { (1 -> 3) }
]

{ #category : 'helpers' }
MMCComparisonSummaryTest >> handSummary [
	"Hand computed: the 15 characters case, an identical 4 characters file and an excluded one; 3 common files, 1 file only in A and 2 only in B."

	^ MMCComparisonSummary
		  comparisons: {
				  self handComparison.
				  self identicalSmallComparison.
				  self excludedComparison }
		  commonFileCount: 3
		  filesOnlyA: 1
		  filesOnlyB: 2
]

{ #category : 'helpers' }
MMCComparisonSummaryTest >> identicalSmallComparison [
	"abcd, both sides cover everything."
	^ self fileComparisonOfText: 'abcd' rangesA: { (1 -> 4) } rangesB: { (1 -> 4) }
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testDeltaIsBMinusAInPercentagePoints [
	"abcdef: A covers everything, B covers half of it."

	| summary |
	summary := MMCComparisonSummary
		           comparisons: { (self
				            fileComparisonOfText: 'abcdef'
				            rangesA: { (1 -> 6) }
				            rangesB: { (1 -> 3) }) }
		           commonFileCount: 1
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self assert: (summary percentageA closeTo: 100.0).
	self assert: (summary percentageB closeTo: 50.0).
	self assert: (summary delta closeTo: -50.0).
	self assert: (summary deltaRaw closeTo: -50.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testDivergenceOfHandComputedSummary [

	| summary |
	summary := self handSummary.
	self assert: (summary divergence closeTo: 0.375).
	self assert: (summary divergenceRaw closeTo: 8 / 19.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testDivergentFileCountCountsFilesWithASignificantDivergence [

	self assert: self handSummary divergentFileCount equals: 1
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testEmptySummaryHasNoFile [

	| summary |
	summary := MMCComparisonSummary empty.
	self assert: summary fileCount equals: 0.
	self assert: summary commonFileCount equals: 0.
	self assert: summary excludedFileCount equals: 0.
	self assert: summary filesOnlyA equals: 0.
	self assert: summary filesOnlyB equals: 0.
	self assert: summary divergentFileCount equals: 0
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testEmptySummaryHasNoRatio [

	| summary |
	summary := MMCComparisonSummary empty.
	self assert: summary percentageA isNil.
	self assert: summary percentageB isNil.
	self assert: summary delta isNil.
	self assert: summary jaccard isNil.
	self assert: summary divergence isNil.
	self assert: summary relativeDivergence isNil.
	self assert: summary jaccardRaw isNil.
	self assert: summary divergenceRaw isNil.
	self assert: summary percentageARaw isNil.
	self assert: summary deltaRaw isNil
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testEmptySummaryHasNoSize [

	| summary |
	summary := MMCComparisonSummary empty.
	self assert: summary size equals: 0.
	self assert: summary significantSize equals: 0.
	self assert: summary bothSize equals: 0.
	self assert: summary onlyASize equals: 0.
	self assert: summary onlyBSize equals: 0.
	self assert: summary coveredSizeA equals: 0.
	self assert: summary coveredSizeB equals: 0
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testEmptySummaryIsComplete [

	self assert: MMCComparisonSummary empty isComplete
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testExcludedFileCountIsTheNumberOfNotComparableFiles [

	self assert: self handSummary excludedFileCount equals: 1
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testExcludedFilesDoNotCountInSizes [

	| summary |
	summary := MMCComparisonSummary
		           comparisons: { self excludedComparison }
		           commonFileCount: 1
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self assert: summary fileCount equals: 0.
	self assert: summary excludedFileCount equals: 1.
	self assert: summary size equals: 0.
	self assert: summary jaccard isNil.
	self assert: summary percentageA isNil.
	self assert: summary isComplete
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testFileCountIsTheNumberOfComparableFiles [

	self assert: self handSummary fileCount equals: 2
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testJaccardOfHandComputedSummary [

	| summary |
	summary := self handSummary.
	self assert: (summary jaccard closeTo: 7 / 13.0).
	self assert: (summary jaccardRaw closeTo: 7 / 15.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testPercentagesStayBetweenZeroAndOneHundred [

	| summary |
	summary := self handSummary.
	#( percentageA percentageB percentageARaw percentageBRaw ) do: [
			:selector |
			self
				assert: ((summary perform: selector) between: 0 and: 100)
				description: selector ]
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testRatiosStayBetweenZeroAndOne [

	| summary |
	summary := self handSummary.
	#( jaccard jaccardRaw divergence divergenceRaw relativeDivergence
	   relativeDivergenceRaw ) do: [ :selector |
			self
				assert: ((summary perform: selector) between: 0 and: 1)
				description: selector ]
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testRawPercentagesOfHandComputedSummary [

	| summary |
	summary := self handSummary.
	self assert: (summary percentageARaw closeTo: 1100 / 19.0).
	self assert: (summary percentageBRaw closeTo: 1100 / 19.0).
	self assert: (summary deltaRaw closeTo: 0.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testRawSizesAreTheSumOfTheComparableFiles [

	| summary |
	summary := self handSummary.
	self assert: summary size equals: 19.
	self assert: summary bothSize equals: 7.
	self assert: summary onlyASize equals: 4.
	self assert: summary onlyBSize equals: 4.
	self assert: summary coveredSizeA equals: 11.
	self assert: summary coveredSizeB equals: 11
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testRelativeDivergenceOfHandComputedSummary [

	| summary |
	summary := self handSummary.
	self assert: (summary relativeDivergence closeTo: 6 / 13.0).
	self assert: (summary relativeDivergenceRaw closeTo: 8 / 15.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSignificantPercentagesOfHandComputedSummary [

	| summary |
	summary := self handSummary.
	self assert: (summary percentageA closeTo: 62.5).
	self assert: (summary percentageB closeTo: 62.5).
	self assert: (summary delta closeTo: 0.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSignificantSizesAreTheSumOfTheComparableFiles [

	| summary |
	summary := self handSummary.
	self assert: summary significantSize equals: 16.
	self assert: summary significantBothSize equals: 7.
	self assert: summary significantOnlyASize equals: 3.
	self assert: summary significantOnlyBSize equals: 3.
	self assert: summary significantCoveredSizeA equals: 10.
	self assert: summary significantCoveredSizeB equals: 10
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryIsCompleteWhenEveryCommonFileIsAccountedFor [

	self assert: self handSummary isComplete
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryIsNotCompleteWhenACommonFileIsMissing [

	| summary |
	summary := MMCComparisonSummary
		           comparisons: { self handComparison }
		           commonFileCount: 2
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self deny: summary isComplete
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryKeepsTheCountsGiven [

	| summary |
	summary := self handSummary.
	self assert: summary commonFileCount equals: 3.
	self assert: summary filesOnlyA equals: 1.
	self assert: summary filesOnlyB equals: 2
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryOfASingleFileMatchesTheFileComparison [

	| file summary |
	file := self handComparison.
	summary := MMCComparisonSummary
		           comparisons: { file }
		           commonFileCount: 1
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self assert: (summary jaccard closeTo: file jaccard).
	self assert: (summary jaccardRaw closeTo: file jaccardRaw).
	self assert: (summary divergence closeTo: file divergence).
	self assert: summary size equals: file size
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryOfBlankOnlyFileHasNoSignificantRatio [

	| summary |
	summary := MMCComparisonSummary
		           comparisons: { self blankOnlyComparison }
		           commonFileCount: 1
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self assert: summary significantSize equals: 0.
	self assert: summary percentageA isNil.
	self assert: summary divergence isNil.
	self assert: summary percentageARaw notNil
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryOfIdenticalFilesHasNoDivergentFile [

	| summary |
	summary := MMCComparisonSummary
		           comparisons: { self identicalSmallComparison }
		           commonFileCount: 1
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self assert: summary divergentFileCount equals: 0.
	self assert: (summary jaccard closeTo: 1.0).
	self assert: (summary divergence closeTo: 0.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryOfUncoveredFilesHasAJaccardOfOne [
	"Nothing covered anywhere: the union is empty, the Jaccard index is 1.0 and the percentages are 0."

	| summary |
	summary := MMCComparisonSummary
		           comparisons: { self emptyCoverageComparison }
		           commonFileCount: 1
		           filesOnlyA: 0
		           filesOnlyB: 0.
	self assert: summary jaccard equals: 1.0.
	self assert: summary jaccardRaw equals: 1.0.
	self assert: (summary percentageA closeTo: 0.0)
]

{ #category : 'tests' }
MMCComparisonSummaryTest >> testSummaryValuesAreFloats [

	| summary |
	summary := self handSummary.
	#( percentageA percentageB delta jaccard divergence relativeDivergence
	   jaccardRaw divergenceRaw relativeDivergenceRaw
	   percentageARaw percentageBRaw deltaRaw ) do: [ :selector |
		self
			assert: (summary perform: selector) isFloat
			description: selector ]
]
