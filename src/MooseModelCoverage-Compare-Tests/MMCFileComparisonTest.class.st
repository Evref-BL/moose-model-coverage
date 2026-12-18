"
Tests of MMCFileComparison: partitions, hand computed Jaccard values, segments, states and copies.
"
Class {
	#name : 'MMCFileComparisonTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCFileComparisonTest >> assertNotComparableValuesOf: aFileComparison [
	"Every size is 0, every set empty, every ratio nil."

	self deny: aFileComparison isComparable.
	self assert: aFileComparison size equals: 0.
	self assert: aFileComparison significantSize equals: 0.
	self assert: aFileComparison bothSize equals: 0.
	self assert: aFileComparison onlyASize equals: 0.
	self assert: aFileComparison onlyBSize equals: 0.
	self assert: aFileComparison neitherSize equals: 0.
	self assert: aFileComparison divergenceSize equals: 0.
	self assert: aFileComparison significantBothSize equals: 0.
	self assert: aFileComparison significantDivergenceSize equals: 0.
	self assert: aFileComparison bothSet isEmpty.
	self assert: aFileComparison onlyASet isEmpty.
	self assert: aFileComparison onlyBSet isEmpty.
	self assert: aFileComparison neitherSet isEmpty.
	self assert: aFileComparison jaccard isNil.
	self assert: aFileComparison jaccardRaw isNil.
	self assert: aFileComparison divergence isNil.
	self assert: aFileComparison divergenceRaw isNil.
	self assert: aFileComparison relativeDivergence isNil.
	self assert: aFileComparison relativeDivergenceRaw isNil.
	self assert: aFileComparison ratioA isNil.
	self assert: aFileComparison ratioB isNil.
	self assert: aFileComparison ratioARaw isNil.
	self assert: aFileComparison ratioBRaw isNil.
	self assert: aFileComparison ratioDelta isNil.
	self assert: aFileComparison ratioDeltaRaw isNil.
	self assert: aFileComparison divergenceZoneCount equals: 0.
	self assert: aFileComparison segments isEmpty
]

{ #category : 'tests' }
MMCFileComparisonTest >> testCoverageIncludedInTheOtherOneIsOnlyInTheLargerSide [

	| c |
	c := self includedComparison.
	self assert: c bothSize equals: 2.
	self assert: c onlyASize equals: 0.
	self assert: c onlyBSize equals: 3.
	self assert: c neitherSize equals: 1.
	self assert: (c jaccard closeTo: 2 / 5.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testCoveragesAreKept [

	| a b comparison |
	a := self
		     coverageOfText: 'abc'
		     ranges: { (1 -> 1) }
		     inFolder: (folder / 'a') ensureCreateDirectory.
	b := self
		     coverageOfText: 'abc'
		     ranges: { (2 -> 2) }
		     inFolder: (folder / 'b') ensureCreateDirectory.
	comparison := MMCFileComparison
		              relativeName: 'f.txt'
		              coverageA: a
		              coverageB: b.
	self assert: comparison coverageA identicalTo: a.
	self assert: comparison coverageB identicalTo: b
]

{ #category : 'tests' }
MMCFileComparisonTest >> testDifferentTextsOfTheSameSizeAreNotComparable [

	| c |
	c := self
		     fileComparisonOfText: 'abcdef'
		     ranges: { (1 -> 3) }
		     andText: 'abcdeg'
		     ranges: { (1 -> 3) }.
	self assert: c state equals: #textsDiffer.
	self assertNotComparableValuesOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testDisjointCoveragesHaveNoCommonCharacter [

	| c |
	c := self disjointComparison.
	self assert: c bothSize equals: 0.
	self assert: c onlyASize equals: 2.
	self assert: c onlyBSize equals: 2.
	self assert: c neitherSize equals: 2.
	self assert: (c jaccard closeTo: 0.0).
	self assert: (c relativeDivergence closeTo: 1.0).
	self assert: (c divergence closeTo: 4 / 6.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testDivergenceZoneCountOfHandComputedCase [
	"Raw intervals: onlyA 1-4 and onlyB 8-11, so 2. The zones are those two intervals, neither has a blank at its borders (ab c, g hi), so the significant count is 2 as well."

	self assert: self handComparison divergenceZoneCount equals: 2.
	self
		assert: self handComparison significantDivergenceZoneCount
		equals: 2
]

{ #category : 'tests' }
MMCFileComparisonTest >> testDivergenceZoneCountSumsTheRawIntervalsOfBothOnlySets [
	"abcdefgh: onlyA has 1-2 and 5-6, onlyB has 3-4."

	| c |
	c := self
		     fileComparisonOfText: 'abcdefgh'
		     rangesA: {
				     (1 -> 2).
				     (5 -> 6) }
		     rangesB: { (3 -> 4) }.
	self assert: c divergenceZoneCount equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testDivisionOfIntegersIsNotAFloatSoTheHandValuesAreComparedWithCloseTo [
	"Documents the Pharo trap: 13 / 20 is a Fraction, 0.65 is not equal to it."

	self deny: 13 / 20 = 0.65.
	self assert: (13 / 20) asFloat equals: 0.65
]

{ #category : 'tests' }
MMCFileComparisonTest >> testEmptyCoveragesAreIdenticalWithAJaccardOfOne [
	"The union is empty: the Jaccard index is defined as 1.0."

	| c |
	c := self emptyCoverageComparison.
	self assert: c state equals: #comparable.
	self assert: c size equals: 6.
	self assert: c neitherSize equals: 6.
	self assert: c jaccard equals: 1.0.
	self assert: c jaccardRaw equals: 1.0.
	self assert: (c divergence closeTo: 0.0).
	self assert: (c ratioA closeTo: 0.0).
	self assert: (c ratioDelta closeTo: 0.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testEmptyFileIsUnreadableOnBothSides [
	"MMCFileCoverage considers an empty text as unreadable: the comparison is not comparable."

	self assert: self emptyFileComparison state equals: #unreadableBoth
]

{ #category : 'tests' }
MMCFileComparisonTest >> testFullCoveragesLeaveNothingUncovered [

	| c |
	c := self fullCoverageComparison.
	self assert: c bothSize equals: 6.
	self assert: c neitherSize equals: 0.
	self assert: (c ratioA closeTo: 1.0).
	self assert: (c jaccard closeTo: 1.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testIdenticalCoveragesHaveNoDivergence [

	| c |
	c := self identicalComparison.
	self assert: c bothSize equals: 4.
	self assert: c divergenceSize equals: 0.
	self assert: c neitherSize equals: 2.
	self assert: (c jaccard closeTo: 1.0).
	self assert: (c divergence closeTo: 0.0).
	self assert: (c relativeDivergence closeTo: 0.0).
	self assert: c divergenceZoneCount equals: 0
]

{ #category : 'tests' }
MMCFileComparisonTest >> testJaccardRawIsAboutZeroPointTwentySeven [

	self assert: (self handComparison jaccardRaw - 0.27) abs < 0.005
]

{ #category : 'tests' }
MMCFileComparisonTest >> testOneCharacterFileCoveredByOneSideOnly [

	| c |
	c := self oneCharacterComparison.
	self assert: c size equals: 1.
	self assert: c onlyASize equals: 1.
	self assert: c bothSize + c onlyBSize + c neitherSize equals: 0.
	self assert: (c jaccard closeTo: 0.0).
	self assert: (c ratioDelta closeTo: -100.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testPrintStringMentionsNameAndState [

	| string |
	string := self handComparison printString.
	self assert: (string includesSubstring: 'f.txt').
	self assert: (string includesSubstring: 'comparable')
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatioDeltaIsBMinusAInPercentagePoints [
	"abcdef: A covers 4 of 6, B covers 6 of 6."

	| c |
	c := self
		     fileComparisonOfText: 'abcdef'
		     rangesA: { (1 -> 4) }
		     rangesB: { (1 -> 6) }.
	self assert: (c ratioDelta closeTo: 100.0 / 3.0).
	self assert: (c ratioDeltaRaw closeTo: 100.0 / 3.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatioDeltaIsNegativeWhenACoversMore [

	| c |
	c := self
		     fileComparisonOfText: 'abcdef'
		     rangesA: { (1 -> 6) }
		     rangesB: { (1 -> 3) }.
	self assert: (c ratioDelta closeTo: -50.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatioDeltaIsZeroWhenBothSidesCoverTheSame [

	self assert: (self handComparison ratioDelta closeTo: 0.0).
	self assert: (self handComparison ratioDeltaRaw closeTo: 0.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatioDeltaStaysBetweenMinusAndPlusOneHundred [

	self allSampleComparisons do: [ :c |
			#( ratioDelta ratioDeltaRaw ) do: [ :selector |
					(c perform: selector) ifNotNil: [ :value |
							self
								assert: (value between: -100 and: 100)
								description: value printString ] ] ]
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatioValuesAreFloats [

	| c |
	c := self handComparison.
	#( jaccard jaccardRaw divergence divergenceRaw relativeDivergence
	   relativeDivergenceRaw ratioA ratioB ratioARaw ratioBRaw ratioDelta
	   ratioDeltaRaw ) do: [ :selector |
		self assert: (c perform: selector) isFloat description: selector ]
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatiosAndDivergenceStayBetweenZeroAndOne [

	self allSampleComparisons do: [ :c |
			#( jaccard jaccardRaw divergence divergenceRaw relativeDivergence
			   relativeDivergenceRaw ratioA ratioB ratioARaw ratioBRaw ) do: [
					:selector |
					(c perform: selector) ifNotNil: [ :value |
							self
								assert: (value between: 0 and: 1)
								description: selector printString , ' = ' , value printString ] ] ]
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRatiosOfHandComputedCase [

	| c |
	c := self handComparison.
	self assert: (c ratioA closeTo: 0.5).
	self assert: (c ratioB closeTo: 0.5).
	self assert: (c ratioARaw closeTo: 7 / 15.0).
	self assert: (c ratioBRaw closeTo: 7 / 15.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawBothSizeOfHandComputedCase [

	self assert: self handComparison bothSize equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawDivergenceOfHandComputedCase [

	self assert: (self handComparison divergenceRaw closeTo: 8 / 15.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawDivergenceSizeOfHandComputedCase [

	self assert: self handComparison divergenceSize equals: 8
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawJaccardOfHandComputedCase [

	self assert: (self handComparison jaccardRaw closeTo: 3 / 11.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawNeitherSizeOfHandComputedCase [

	self assert: self handComparison neitherSize equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawOnlyASizeOfHandComputedCase [

	self assert: self handComparison onlyASize equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawOnlyBSizeOfHandComputedCase [

	self assert: self handComparison onlyBSize equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawPartitionOfAllSamples [

	self allSampleComparisons do: [ :c | self assertPartitionOf: c ]
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawSetsAnsweredAreNotTheSameObjectTwice [

	| c |
	c := self handComparison.
	self deny: c bothSet == c bothSet
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawSetsAreCopies [
	"Modifying a set answered does not change the comparison."

	| c |
	c := self handComparison.
	c bothSet addFrom: 1 to: 15.
	c onlyASet addFrom: 1 to: 15.
	c onlyBSet addFrom: 1 to: 15.
	c neitherSet addFrom: 1 to: 15.
	self assert: c bothSize equals: 3.
	self assert: c onlyASize equals: 4.
	self assert: c onlyBSize equals: 4.
	self assert: c neitherSize equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawSetsAreDisjointInAllSamples [

	self allSampleComparisons do: [ :c | self assertDisjointPartsOf: c ]
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawSetsOfHandComputedCase [

	| c |
	c := self handComparison.
	self assert: (self intervalsOf: c bothSet) equals: { (5 to: 7) }.
	self assert: (self intervalsOf: c onlyASet) equals: { (1 to: 4) }.
	self assert: (self intervalsOf: c onlyBSet) equals: { (8 to: 11) }.
	self assert: (self intervalsOf: c neitherSet) equals: { (12 to: 15) }
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRawSizeIsTheCharacterCountOfTheFile [

	self assert: self handComparison size equals: 15
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRelativeDivergenceIsOneMinusJaccard [

	self assert:
		(self handComparison relativeDivergence closeTo: 2 / 3.0).
	self assert:
		(self handComparison relativeDivergenceRaw closeTo: 8 / 11.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testRelativeNameIsKept [

	self assert: self handComparison relativeName equals: 'f.txt'
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSameTextIsComparable [

	self assert: self handComparison state equals: #comparable.
	self assert: self handComparison isComparable
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSegmentLabelsAreTheFourPartNames [

	self
		assert: (self handComparison segments collect: #label) asSet
		equals: #( both onlyA onlyB neither ) asSet
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSegmentsAreDerivedAtEachCall [

	| c |
	c := self handComparison.
	self deny: c segments == c segments.
	self assert: c segments size equals: c segments size
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSegmentsCoverTheFileWithoutGapNorOverlap [

	self allSampleComparisons do: [ :c |
			| segments next |
			segments := c segments.
			next := 1.
			segments do: [ :each |
					self assert: each interval first equals: next.
					self assert: each interval last >= each interval first.
					next := each interval last + 1 ].
			self assert: next - 1 equals: c size.
			self
				assert:
				(segments inject: 0 into: [ :sum :each | sum + each size ])
				equals: c size ]
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSegmentsOfHandComputedCaseAreOrderedWithTheirLabels [

	| segments |
	segments := self handComparison segments.
	self
		assert: (segments collect: [ :each | each interval -> each label ])
		equals: {
				((1 to: 4) -> #onlyA).
				((5 to: 7) -> #both).
				((8 to: 11) -> #onlyB).
				((12 to: 15) -> #neither) }
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSegmentsOfIdenticalCoveragesHaveNoDivergenceLabel [

	| labels |
	labels := self identicalComparison segments collect: #label.
	self deny: (labels includes: #onlyA).
	self deny: (labels includes: #onlyB)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantBothSizeOfHandComputedCase [

	self assert: self handComparison significantBothSize equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantDivergenceOfHandComputedCase [

	self assert: (self handComparison divergence closeTo: 0.5)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantDivergenceSizeOfHandComputedCase [

	self assert: self handComparison significantDivergenceSize equals: 6
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantJaccardOfHandComputedCase [

	self assert: (self handComparison jaccard closeTo: 1 / 3.0)
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantNeitherSizeOfHandComputedCase [

	self assert: self handComparison significantNeitherSize equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantOnlyASizeOfHandComputedCase [

	self assert: self handComparison significantOnlyASize equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantOnlyBSizeOfHandComputedCase [

	self assert: self handComparison significantOnlyBSize equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantSetsAreCopies [

	| c set |
	c := self handComparison.
	set := c significantBothSet.
	set addFrom: 1 to: 15.
	c significantOnlyASet addFrom: 1 to: 15.
	c significantOnlyBSet addFrom: 1 to: 15.
	c significantNeitherSet addFrom: 1 to: 15.
	self assert: c significantBothSize equals: 3.
	self assert: c significantOnlyASize equals: 3.
	self assert: c significantOnlyBSize equals: 3.
	self assert: c significantNeitherSize equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantSetsOfHandComputedCase [
	"Blanks are at 3, 9 and 13."

	| c |
	c := self handComparison.
	self
		assert: (self intervalsOf: c significantBothSet)
		equals: { (5 to: 7) }.
	self assert: (self intervalsOf: c significantOnlyASet) equals: {
			(1 to: 2).
			(4 to: 4) }.
	self assert: (self intervalsOf: c significantOnlyBSet) equals: {
			(8 to: 8).
			(10 to: 11) }.
	self assert: (self intervalsOf: c significantNeitherSet) equals: {
			(12 to: 12).
			(14 to: 15) }
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantSetsOfHandComputedCaseKeepFourIntervals [
	"What the significant divergence zone count counted in phase A: the blank inside each raw interval splits the significant sets (onlyA 1-2 and 4, onlyB 8 and 10-11). The sets themselves are unchanged."

	| c |
	c := self handComparison.
	self
		assert: c significantOnlyASet intervalCount
			+ c significantOnlyBSet intervalCount
		equals: 4.
	self assert: c significantDivergenceSize equals: 6
]

{ #category : 'tests' }
MMCFileComparisonTest >> testSignificantSizeExcludesBlanks [

	self assert: self handComparison significantSize equals: 12
]

{ #category : 'tests' }
MMCFileComparisonTest >> testTextOutsideTheBasicMultilingualPlaneIsMeasuredInCharacters [
	"Five characters (7 UTF-16 units). A covers the units 1-3 (a and the first emoji), B the units 2-4 (the first emoji and b)."

	| c |
	c := self
		     fileComparisonOfText: self emojiText
		     rangesA: { (1 -> 3) }
		     rangesB: { (2 -> 4) }.
	self assert: c size equals: 5.
	self assert: c bothSize equals: 1.
	self assert: c onlyASize equals: 1.
	self assert: c onlyBSize equals: 1.
	self assert: c neitherSize equals: 2.
	self assertPartitionOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testTextOutsideTheBasicMultilingualPlaneSegments [

	| c |
	c := self
		     fileComparisonOfText: self emojiText
		     rangesA: { (1 -> 3) }
		     rangesB: { (2 -> 4) }.
	self
		assert:
		(c segments collect: [ :each | each interval -> each label ])
		equals: {
				((1 to: 1) -> #onlyA).
				((2 to: 2) -> #both).
				((3 to: 3) -> #onlyB).
				((4 to: 5) -> #neither) }
]

{ #category : 'tests' }
MMCFileComparisonTest >> testTextWithoutAnySignificantCharacter [
	"Blank only: significant size 0 so ratios are nil, the union is empty so the Jaccard index is 1.0."

	| c |
	c := self blankOnlyComparison.
	self assert: c state equals: #comparable.
	self assert: c size equals: 4.
	self assert: c significantSize equals: 0.
	self assert: c ratioA isNil.
	self assert: c ratioB isNil.
	self assert: c ratioDelta isNil.
	self assert: c divergence isNil.
	self assert: c jaccard equals: 1.0.
	self assert: c ratioARaw notNil.
	self assertPartitionOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testTextsOfDifferentSizesAreNotComparable [

	| c |
	c := self
		     fileComparisonOfText: 'abc'
		     ranges: { (1 -> 3) }
		     andText: 'abcd'
		     ranges: { (1 -> 3) }.
	self assert: c state equals: #textsDiffer.
	self assertNotComparableValuesOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testUnreadableBothSidesIsNotComparable [

	| c |
	c := self unreadableComparisonA: true B: true.
	self assert: c state equals: #unreadableBoth.
	self assertNotComparableValuesOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testUnreadableSideAIsNotComparable [

	| c |
	c := self unreadableComparisonA: true B: false.
	self assert: c state equals: #unreadableA.
	self assertNotComparableValuesOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testUnreadableSideBIsNotComparable [

	| c |
	c := self unreadableComparisonA: false B: true.
	self assert: c state equals: #unreadableB.
	self assertNotComparableValuesOf: c
]

{ #category : 'tests' }
MMCFileComparisonTest >> testWhitespaceTextPartitions [

	self assertPartitionOf: self whitespaceComparison
]

{ #category : 'tests' }
MMCFileComparisonTest >> testWhitespaceTextSeparatesRawAndSignificantUnits [
	"Nine characters, 4 significant ones: A covers all, B covers a, space, b."

	| c |
	c := self whitespaceComparison.
	self assert: c size equals: 9.
	self assert: c significantSize equals: 4.
	self assert: c bothSize equals: 3.
	self assert: c onlyASize equals: 6.
	self assert: c significantBothSize equals: 2.
	self assert: c significantOnlyASize equals: 2.
	self assert: c significantOnlyBSize equals: 0.
	self assert: (c jaccard closeTo: 0.5).
	self assert: (c jaccardRaw closeTo: 1 / 3.0)
]

{ #category : 'helpers' }
MMCFileComparisonTest >> unreadableComparisonA: isUnreadableA B: isUnreadableB [

	^ self
		  fileComparisonOfText: (isUnreadableA ifFalse: [ 'abcdef' ])
		  ranges: { (1 -> 3) }
		  andText: (isUnreadableB ifFalse: [ 'abcdef' ])
		  ranges: { (1 -> 3) }
]
