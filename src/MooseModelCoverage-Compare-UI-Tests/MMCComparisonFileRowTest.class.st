Class {
	#name : 'MMCComparisonFileRowTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonFileRowTest >> rowNamed: aName in: aComparison [

	^ MMCComparisonFileRow on: (aComparison fileComparisonFor: aName)
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testComparableFileWithoutLayerComparisonHasNoDepth [

	| row |
	row := MMCComparisonFileRow on: MMCComparisonFileComparisonStub new.
	self assert: row depthA isNil.
	self assert: row depthB isNil.
	self assert: row depthAText equals: '-'.
	self assert: row depthBText equals: '-'
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testDepthZeroIsShownAsZeroNotAsADash [
	"Nothing covered on either side: the layers are empty, depth 0 (not unavailable)."

	| row |
	row := MMCComparisonFileRow on: self emptyCoverageComparison.
	self assert: row depthA equals: 0.
	self assert: row depthB equals: 0.
	self assert: row depthAText equals: '0'.
	self assert: row depthBText equals: '0'
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testDepthsAreIntegers [

	| row |
	row := MMCComparisonFileRow on:
		       (self computedTypedComparison fileComparisonFor: 'f1.txt').
	self assert: row depthA isInteger.
	self assert: row depthB isInteger
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testDepthsDifferBetweenTheSides [
	"Only A covers the single character: depth A 1, depth B 0."

	| row |
	row := MMCComparisonFileRow on: self oneCharacterComparison.
	self assert: row depthA equals: 1.
	self assert: row depthB equals: 0
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testDepthsOfTheTypedFilesByHand [
	"f1: A Class 1-13 > Method 3-8 > Method 5-6 is 3 deep, B has disjoint entities (1). f2: one Method each side (1, 1). f3: A Class + Interface on 1-4 (2), B one Class (1)."

	| comparison |
	comparison := self computedTypedComparison.
	{
		('f1.txt' -> { 3. 1 }).
		('f2.txt' -> { 1. 1 }).
		('f3.txt' -> { 2. 1 }) } do: [ :each |
			| row |
			row := self rowNamed: each key in: comparison.
			self assert: row depthA equals: each value first.
			self assert: row depthB equals: each value last.
			self assert: row depthAText equals: each value first printString.
			self assert: row depthBText equals: each value last printString ]
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testDivergentFileFlags [

	| row |
	row := MMCComparisonFileRow on: self handComparison.
	self assert: row isDivergent.
	self deny: row isIdentical.
	self deny: row isExcluded
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testDivergentFileRatiosAreFractions [

	| row |
	row := MMCComparisonFileRow on:
		       (self computedTypedComparison fileComparisonFor: 'f2.txt').
	self assert: row ratioA closeTo: 0.6.
	self assert: row ratioB closeTo: 0.5.
	self assert: row delta closeTo: -10.
	self assert: row jaccard closeTo: 0.375.
	self assert: row divergence closeTo: 0.5
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testDivergentFileTexts [

	| row |
	row := MMCComparisonFileRow on:
		       (self computedTypedComparison fileComparisonFor: 'f2.txt').
	self assert: row ratioAText equals: '60.0 %'.
	self assert: row ratioBText equals: '50.0 %'.
	self assert: row deltaText equals: '-10.0 pt'.
	self assert: row jaccardText equals: '37.5 %'.
	self assert: row divergenceText equals: '50.0 %'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testEmptyFileIsExcludedAsUnreadable [

	| row |
	row := MMCComparisonFileRow on: self emptyFileComparison.
	self assert: row isExcluded.
	self assert: row ratioAText equals: '-'.
	self
		shouldnt: [
				#( #file #ratioA #ratioB #delta #jaccard #divergence #state ) do: [
						:each |
						row textFor: each.
						row sortKeyFor: each ] ]
		raise: Error
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testExcludedDepthColumnsGiveADashAndNoSortKey [

	| row |
	row := MMCComparisonFileRow on: self unreadableAFileComparison.
	self assert: (row textFor: #depthA) equals: '-'.
	self assert: (row textFor: #depthB) equals: '-'.
	self assert: (row sortKeyFor: #depthA) isNil.
	self assert: (row sortKeyFor: #depthB) isNil
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testExcludedSortKeysAreNilExceptFileAndState [

	| row |
	row := MMCComparisonFileRow on: self unreadableAFileComparison.
	#( #ratioA #ratioB #delta #jaccard #divergence ) do: [ :each |
		self assert: (row sortKeyFor: each) isNil ].
	self assert: (row sortKeyFor: #file) equals: 'f.txt'.
	self assert: (row sortKeyFor: #state) equals: 'unreadableA'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testFileSortKeyIsLowercase [

	| comparison |
	self
		addFile: 'Upper.TXT'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (2 -> 4) }.
	comparison := self comparison.
	self
		assert:
		((self rowNamed: 'Upper.TXT' in: comparison) sortKeyFor: #file)
		equals: 'upper.txt'.
	self
		assert: (self rowNamed: 'Upper.TXT' in: comparison) relativeName
		equals: 'Upper.TXT'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testFileWithoutSignificantCharacterGivesNilValuesWithoutZeroDivide [
	"Blank only: the ratios cannot be computed (no significant character) but the file is comparable and identical."

	| row |
	row := MMCComparisonFileRow on: self blankOnlyComparison.
	self assert: row state equals: #comparable.
	self assert: row ratioA isNil.
	self assert: row ratioB isNil.
	self assert: row delta isNil.
	self assert: row divergence isNil.
	self assert: row jaccard closeTo: 1.
	self assert: row ratioAText equals: '-'.
	self assert: row deltaText equals: '-'.
	self assert: row divergenceText equals: '-'.
	self assert: row jaccardText equals: '100.0 %'.
	self assert: row isIdentical
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testGoneFileHasNoDepth [

	| row |
	row := self
		       rowNamed: 'gone.txt'
		       in: self computedTypedComparisonWithGoneFile.
	self assert: row isExcluded.
	self assert: row depthA isNil.
	self assert: row depthB isNil
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testHandComputedFileHasDepthOneOnBothSides [

	| row |
	row := MMCComparisonFileRow on: self handComparison.
	self assert: row depthA equals: 1.
	self assert: row depthB equals: 1.
	self assert: row depthAText equals: '1'.
	self assert: row depthBText equals: '1'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testHandComputedFileTexts [
	"Significant: size 12, both 3, onlyA 3, onlyB 3: A covers 6/12, B covers 6/12, jaccard 3/9."

	| row |
	row := MMCComparisonFileRow on: self handComparison.
	self assert: row ratioAText equals: '50.0 %'.
	self assert: row ratioBText equals: '50.0 %'.
	self assert: row deltaText equals: '+0.0 pt'.
	self assert: row jaccardText equals: '33.3 %'.
	self assert: row divergenceText equals: '50.0 %'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testIdenticalFileFlagsAndTexts [

	| row |
	row := MMCComparisonFileRow on: self identicalComparison.
	self assert: row isIdentical.
	self deny: row isDivergent.
	self deny: row isExcluded.
	self assert: row divergenceText equals: '0.0 %'.
	self assert: row deltaText equals: '+0.0 pt'.
	self assert: row jaccardText equals: '100.0 %'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testOnKeepsTheFileComparison [

	| file |
	file := self handComparison.
	self
		assert: (MMCComparisonFileRow on: file) fileComparison
		identicalTo: file
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testPercentTextOf [

	self
		assert: (MMCComparisonFileRow percentTextOf: 0.432)
		equals: '43.2 %'.
	self assert: (MMCComparisonFileRow percentTextOf: 0) equals: '0.0 %'.
	self
		assert: (MMCComparisonFileRow percentTextOf: 1)
		equals: '100.0 %'.
	self assert: (MMCComparisonFileRow percentTextOf: nil) equals: '-'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testPointsTextOf [

	self
		assert: (MMCComparisonFileRow pointsTextOf: 7.2)
		equals: '+7.2 pt'.
	self
		assert: (MMCComparisonFileRow pointsTextOf: -7.2)
		equals: '-7.2 pt'.
	self assert: (MMCComparisonFileRow pointsTextOf: 0) equals: '+0.0 pt'.
	self assert: (MMCComparisonFileRow pointsTextOf: nil) equals: '-'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testPositiveDeltaIsSignedWithPlus [
	"A covers 1-2 of abcdef, B covers 1-5: A 2/6, B 5/6."

	| row |
	row := MMCComparisonFileRow on: (self
			        fileComparisonOfText: 'abcdef'
			        rangesA: { (1 -> 2) }
			        rangesB: { (1 -> 5) }).
	self assert: row delta closeTo: 50.
	self assert: row deltaText equals: '+50.0 pt'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testPrintOnShowsTheRelativeName [

	self
		assert: (MMCComparisonFileRow on: self handComparison) printString
		equals: 'a MMCComparisonFileRow(f.txt)'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testRelativeNameAndStateComeFromTheFile [

	| row |
	row := MMCComparisonFileRow on: self handComparison.
	self assert: row relativeName equals: 'f.txt'.
	self assert: row state equals: #comparable.
	self assert: row stateText equals: 'comparable'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testSortKeys [

	| row |
	row := MMCComparisonFileRow on:
		       (self computedTypedComparison fileComparisonFor: 'f2.txt').
	self assert: (row sortKeyFor: #file) equals: 'f2.txt'.
	self assert: (row sortKeyFor: #ratioA) closeTo: 0.6.
	self assert: (row sortKeyFor: #ratioB) closeTo: 0.5.
	self assert: (row sortKeyFor: #delta) closeTo: -10.
	self assert: (row sortKeyFor: #jaccard) closeTo: 0.375.
	self assert: (row sortKeyFor: #divergence) closeTo: 0.5.
	self assert: (row sortKeyFor: #state) equals: 'comparable'.
	self assert: (row sortKeyFor: #unknown) isNil
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testStateTexts [

	self
		assert: (MMCComparisonFileRow stateTextFor: #comparable)
		equals: 'comparable'.
	self
		assert: (MMCComparisonFileRow stateTextFor: #textsDiffer)
		equals: 'texts differ'.
	self
		assert: (MMCComparisonFileRow stateTextFor: #unreadableA)
		equals: 'unreadable in A'.
	self
		assert: (MMCComparisonFileRow stateTextFor: #unreadableB)
		equals: 'unreadable in B'.
	self
		assert: (MMCComparisonFileRow stateTextFor: #unreadableBoth)
		equals: 'unreadable in A and B'.
	self
		assert: (MMCComparisonFileRow stateTextFor: #other)
		equals: 'other'
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testTextForAndSortKeyForTheDepthColumns [

	| row |
	row := MMCComparisonFileRow on:
		       (self computedTypedComparison fileComparisonFor: 'f1.txt').
	self assert: (row textFor: #depthA) equals: '3'.
	self assert: (row textFor: #depthB) equals: '1'.
	self assert: (row sortKeyFor: #depthA) equals: 3.
	self assert: (row sortKeyFor: #depthB) equals: 1
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testTextForEveryColumn [

	| row |
	row := MMCComparisonFileRow on:
		       (self computedTypedComparison fileComparisonFor: 'f2.txt').
	self assert: (row textFor: #file) equals: 'f2.txt'.
	self assert: (row textFor: #ratioA) equals: row ratioAText.
	self assert: (row textFor: #ratioB) equals: row ratioBText.
	self assert: (row textFor: #delta) equals: row deltaText.
	self assert: (row textFor: #jaccard) equals: row jaccardText.
	self assert: (row textFor: #divergence) equals: row divergenceText.
	self assert: (row textFor: #state) equals: 'comparable'.
	self assert: (row textFor: #unknown) equals: '-'
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testTextsDifferFileHasNoDepth [

	| row |
	row := MMCComparisonFileRow on: self textsDifferFileComparison.
	self assert: row depthA isNil.
	self assert: row depthB isNil.
	self assert: row depthAText equals: '-'.
	self assert: row depthBText equals: '-'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testTextsDifferFileIsExcludedWithoutValues [

	| row |
	row := MMCComparisonFileRow on: self textsDifferFileComparison.
	self assert: row state equals: #textsDiffer.
	self assert: row isExcluded.
	self assert: row ratioAText equals: '-'.
	self assert: row deltaText equals: '-'.
	self assert: row stateText equals: 'texts differ'
]

{ #category : 'tests - depths' }
MMCComparisonFileRowTest >> testUnreadableFileHasNoDepth [

	| row |
	row := MMCComparisonFileRow on: self unreadableAFileComparison.
	self assert: row depthA isNil.
	self assert: row depthB isNil.
	self assert: row depthAText equals: '-'.
	self assert: row depthBText equals: '-'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testUnreadableFileHasNoValuesAndNoZeroDivide [

	| row |
	row := MMCComparisonFileRow on: self unreadableAFileComparison.
	self assert: row state equals: #unreadableA.
	self assert: row isExcluded.
	self deny: row isDivergent.
	self deny: row isIdentical.
	self assert: row ratioA isNil.
	self assert: row ratioB isNil.
	self assert: row delta isNil.
	self assert: row jaccard isNil.
	self assert: row divergence isNil.
	self assert: row stateText equals: 'unreadable in A'
]

{ #category : 'tests' }
MMCComparisonFileRowTest >> testUnreadableFileTextsAreDashes [

	| row |
	row := MMCComparisonFileRow on: self unreadableAFileComparison.
	#( #ratioA #ratioB #delta #jaccard #divergence ) do: [ :each |
		self assert: (row textFor: each) equals: '-' ].
	self assert: (row textFor: #file) equals: 'f.txt'.
	self assert: (row textFor: #state) equals: 'unreadable in A'
]
