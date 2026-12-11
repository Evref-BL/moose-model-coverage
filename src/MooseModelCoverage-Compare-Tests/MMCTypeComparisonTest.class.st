Class {
	#name : 'MMCTypeComparisonTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCTypeComparisonTest >> assertValuesOf: aTypeComparison equal: anotherTypeComparison [

	#( typeName regionCountA regionCountB coveredSizeA coveredSizeB
	   significantCoveredSizeA significantCoveredSizeB
	   onlyASize onlyBSize bothSize significantOnlyASize
	   significantOnlyBSize significantBothSize totalDivergenceSize
	   totalSignificantDivergenceSize divergenceSize significantDivergenceSize
	   share shareRaw ) do: [ :selector |
			self
				assert: (aTypeComparison perform: selector)
				equals: (anotherTypeComparison perform: selector) ]
]

{ #category : 'running' }
MMCTypeComparisonTest >> setUp [

	super setUp.
	self addTypedFiles
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingAnswersANewObject [

	| a b sum |
	a := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method'.
	b := (self typedFileNamed: 'f2.txt') typeComparisonFor: 'Method'.
	sum := a + b.
	self deny: sum identicalTo: a.
	self deny: sum identicalTo: b
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingDoesNotModifyTheOperands [

	| a b |
	a := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method'.
	b := (self typedFileNamed: 'f2.txt') typeComparisonFor: 'Method'.
	a + b.
	self assert: a regionCountA equals: 3.
	self assert: a divergenceSize equals: 6.
	self assert: b regionCountA equals: 1.
	self assert: b divergenceSize equals: 3
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingEmptyKeepsTheValues [

	| t |
	t := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Class'.
	self assertValuesOf: t + (MMCTypeComparison empty: 'Class') equal: t.
	self assertValuesOf: (MMCTypeComparison empty: 'Class') + t equal: t
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingIsCommutative [

	| a b |
	a := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method'.
	b := (self typedFileNamed: 'f2.txt') typeComparisonFor: 'Method'.
	self assertValuesOf: a + b equal: b + a
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingKeepsTheTypeName [

	| sum |
	sum := ((self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method')
	       +
	       ((self typedFileNamed: 'f2.txt') typeComparisonFor: 'Method').
	self assert: sum typeName equals: 'Method'
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingSumsTheCountsAndTheSizes [
	"Method in f1 (A 3 regions, B 3) and in f2 (A 1, B 1)."

	| sum |
	sum := ((self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method')
	       +
	       ((self typedFileNamed: 'f2.txt') typeComparisonFor: 'Method').
	self assert: sum regionCountA equals: 4.
	self assert: sum regionCountB equals: 4.
	self assert: sum coveredSizeA equals: 16.
	self assert: sum coveredSizeB equals: 7.
	self assert: sum significantCoveredSizeA equals: 15.
	self assert: sum significantCoveredSizeB equals: 6.
	self assert: sum onlyASize equals: 8.
	self assert: sum onlyBSize equals: 1.
	self assert: sum bothSize equals: 6.
	self assert: sum significantOnlyASize equals: 7.
	self assert: sum significantOnlyBSize equals: 0.
	self assert: sum significantBothSize equals: 6.
	self assert: sum divergenceSize equals: 9.
	self assert: sum significantDivergenceSize equals: 7
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingSumsTheTotalsOfTheFiles [
	"25 + 5 raw and 14 + 5 significant."

	| sum |
	sum := ((self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method')
	       +
	       ((self typedFileNamed: 'f2.txt') typeComparisonFor: 'Method').
	self assert: sum totalDivergenceSize equals: 30.
	self assert: sum totalSignificantDivergenceSize equals: 19.
	self assert: sum share closeTo: 7 / 19.
	self assert: sum shareRaw closeTo: 0.3
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingTypeNamesDifferingByCaseIsAnError [

	self
		should: [
				(MMCTypeComparison empty: 'Class')
				+ (MMCTypeComparison empty: 'class') ]
		raise: Error
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingTypesWithDifferentNamesDoesNotModifyTheReceiver [

	| a |
	a := MMCTypeComparison empty: 'Class'.
	[ a + (MMCTypeComparison empty: 'Method') ]
		on: Error
		do: [ :e | e return: nil ].
	self assert: a typeName equals: 'Class'.
	self assert: a regionCountA equals: 0
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testAddingTypesWithDifferentNamesIsAnError [

	self
		should: [
				(MMCTypeComparison empty: 'Class')
				+ (MMCTypeComparison empty: 'Method') ]
		raise: Error
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testCoveredSizesAreTheSizesOfTheUnions [
	"A: 1-3 and 5-6 (5 characters, 4 significant: 6 is a blank); B: 2 (1)."

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: {
				     (1 to: 3).
				     (5 to: 6) }
		     intervalsB: { (2 to: 2) }.
	self assert: t coveredSizeA equals: 5.
	self assert: t coveredSizeB equals: 1.
	self assert: t significantCoveredSizeA equals: 4.
	self assert: t significantCoveredSizeB equals: 1
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testDivergenceAndBothSizes [
	"A: 1-3 and 5-6, B: 2. onlyA of the file is 5-6, 8-13, 20-21, 24-27, so 5-6 (1 significant); both is 2."

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: {
				     (1 to: 3).
				     (5 to: 6) }
		     intervalsB: { (2 to: 2) }.
	self assert: t onlyASize equals: 2.
	self assert: t onlyBSize equals: 0.
	self assert: t bothSize equals: 1.
	self assert: t significantOnlyASize equals: 1.
	self assert: t significantOnlyBSize equals: 0.
	self assert: t significantBothSize equals: 1.
	self assert: t divergenceSize equals: 2.
	self assert: t significantDivergenceSize equals: 1
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testEmptyComparisonHasNoShare [

	self assert: (MMCTypeComparison empty: 'X') share isNil.
	self assert: (MMCTypeComparison empty: 'X') shareRaw isNil
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testEmptyComparisonIsNeutral [

	| t |
	t := MMCTypeComparison empty: 'X'.
	self assert: t typeName equals: 'X'.
	self assert: t regionCountA equals: 0.
	self assert: t regionCountB equals: 0.
	self assert: t coveredSizeA equals: 0.
	self assert: t significantCoveredSizeB equals: 0.
	self assert: t onlyASize equals: 0.
	self assert: t onlyBSize equals: 0.
	self assert: t bothSize equals: 0.
	self assert: t significantBothSize equals: 0.
	self assert: t divergenceSize equals: 0.
	self assert: t significantDivergenceSize equals: 0.
	self assert: t totalDivergenceSize equals: 0.
	self assert: t totalSignificantDivergenceSize equals: 0
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testEmptyComparisonIsOnlyInNeither [

	self deny: (MMCTypeComparison empty: 'X') isOnlyInA.
	self deny: (MMCTypeComparison empty: 'X') isOnlyInB
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testIdenticalIntervalsAreCountedOnceInTheCoveredSize [

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: {
				     (1 to: 4).
				     (1 to: 4) }
		     intervalsB: #(  ).
	self assert: t regionCountA equals: 2.
	self assert: t coveredSizeA equals: 4
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testIntervalsAreClampedToTheText [
	"The text has 36 characters: 30-50 gives 30-36 (7 characters, 5 significant: 33 and 36 are blanks). 40-50 gives nothing but counts as a region."

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: {
				     (30 to: 50).
				     (40 to: 50) }
		     intervalsB: { (0 to: 2) }.
	self assert: t regionCountA equals: 2.
	self assert: t coveredSizeA equals: 7.
	self assert: t significantCoveredSizeA equals: 5.
	self assert: t coveredSizeB equals: 2
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testIsOnlyInAWhenOnlyASideHasRegions [

	| t |
	t := self typeOf: 'X' intervalsA: { (1 to: 2) } intervalsB: #(  ).
	self assert: t isOnlyInA.
	self deny: t isOnlyInB
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testIsOnlyInBWhenOnlyBSideHasRegions [

	| t |
	t := self typeOf: 'X' intervalsA: #(  ) intervalsB: { (1 to: 2) }.
	self assert: t isOnlyInB.
	self deny: t isOnlyInA
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testIsOnlyInNeitherWhenBothSidesHaveRegions [

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: { (1 to: 2) }
		     intervalsB: { (3 to: 4) }.
	self deny: t isOnlyInA.
	self deny: t isOnlyInB
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testIsOnlyInNeitherWhenThereIsNoRegion [

	| t |
	t := self typeOf: 'X' intervalsA: #(  ) intervalsB: #(  ).
	self deny: t isOnlyInA.
	self deny: t isOnlyInB
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testOverlappingIntervalsAreCountedOnceInTheCoveredSize [
	"Two regions of 4 characters sharing 2: 6 characters (1-6, blank 6: 5 significant)."

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: {
				     (1 to: 4).
				     (3 to: 6) }
		     intervalsB: #(  ).
	self assert: t regionCountA equals: 2.
	self assert: t coveredSizeA equals: 6.
	self assert: t significantCoveredSizeA equals: 5
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testPrintString [

	self
		assert:
			((self typedFileNamed: 'f1.txt') typeComparisonFor: 'Class')
				printString
		equals: 'MMCTypeComparison(Class 1/2 div 7)'.
	self
		assert: ((self typedFileNamed: 'f1.txt') typeComparisonFor: 'Enum')
				printString
		equals: 'MMCTypeComparison(Enum 0/1 div 2)'
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testPrintStringOfAnEmptyComparison [

	self
		assert: (MMCTypeComparison empty: 'X') printString
		equals: 'MMCTypeComparison(X 0/0 div 0)'
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testRegionCountsAreTheNumberOfIntervalsGiven [

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: {
				     (1 to: 3).
				     (5 to: 6) }
		     intervalsB: { (2 to: 2) }.
	self assert: t regionCountA equals: 2.
	self assert: t regionCountB equals: 1
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testRegionOutsideTheTextCoversNothing [

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: { (1000 to: 1001) }
		     intervalsB: #(  ).
	self assert: t regionCountA equals: 1.
	self assert: t coveredSizeA equals: 0.
	self assert: t divergenceSize equals: 0
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testShareIsAFloat [

	| t |
	t := self typeOf: 'X' intervalsA: { (1 to: 36) } intervalsB: #(  ).
	self assert: t share isFloat.
	self assert: t shareRaw isFloat
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testShareOfATypeWithoutDivergenceIsZero [
	"Both is not a divergence."

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: { (1 to: 4) }
		     intervalsB: { (1 to: 4) }.
	self assert: t divergenceSize equals: 0.
	self assert: t share equals: 0.0.
	self assert: t shareRaw equals: 0.0
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSharesOfATypeCoveringEveryCharacterOfBothSidesIsOne [
	"The whole text in A and in B: the type takes the whole divergence of both."

	| t |
	t := self
		     typeOf: 'X'
		     intervalsA: { (1 to: 36) }
		     intervalsB: { (1 to: 36) }.
	self assert: t divergenceSize equals: 25.
	self assert: t share equals: 1.0.
	self assert: t shareRaw equals: 1.0
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSharesOfATypeCoveringEveryDivergentCharacterOfA [
	"onlyA of the file is 14 characters, 10 significant; the whole text is a type of A: its divergence is the one of A only."

	| t |
	t := self typeOf: 'X' intervalsA: { (1 to: 36) } intervalsB: #(  ).
	self assert: t divergenceSize equals: 14.
	self assert: t significantDivergenceSize equals: 10.
	self assert: t share closeTo: 10 / 14.
	self assert: t shareRaw closeTo: 14 / 25
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSortsBeforeAComparisonWithASmallerDivergence [

	| class method |
	class := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Class'.
	method := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method'.
	self assert: (class sortsBefore: method).
	self deny: (method sortsBefore: class)
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSortsBeforeByNameWhenTheDivergenceIsTheSame [

	| a b |
	a := MMCTypeComparison empty: 'A'.
	b := MMCTypeComparison empty: 'B'.
	self assert: (a sortsBefore: b).
	self deny: (b sortsBefore: a)
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSortsBeforeIgnoresTheNameWhenTheDivergenceDiffers [
	"Attribute (3) sorts before Enum (2) although... and Method (4) before Attribute (3): name order would say the opposite for Method."

	| method attribute |
	method := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Method'.
	attribute := (self typedFileNamed: 'f1.txt') typeComparisonFor:
		             'Attribute'.
	self assert: (method sortsBefore: attribute)
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSortsBeforeItself [

	| a |
	a := MMCTypeComparison empty: 'A'.
	self assert: (a sortsBefore: a)
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSumOfComparisonsOfDifferentTypesIsAnError [

	self
		should: [
				MMCTypeComparison sum: {
						(MMCTypeComparison empty: 'Class').
						(MMCTypeComparison empty: 'Method') } ]
		raise: Error
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSumOfEmptyComparisonsIsEmpty [

	| sum |
	sum := MMCTypeComparison sum: {
			       (MMCTypeComparison empty: 'X').
			       (MMCTypeComparison empty: 'X') }.
	self assert: sum typeName equals: 'X'.
	self assert: sum divergenceSize equals: 0.
	self assert: sum share isNil
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSumOfNoComparisonIsNil [

	self assert: (MMCTypeComparison sum: #(  )) isNil.
	self assert: (MMCTypeComparison sum: OrderedCollection new) isNil
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSumOfOneComparisonHasItsValues [

	| t |
	t := (self typedFileNamed: 'f1.txt') typeComparisonFor: 'Class'.
	self assertValuesOf: (MMCTypeComparison sum: { t }) equal: t
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testSumOfSeveralComparisonsOfTheSameType [
	"Class in f1 (A 1 region of 13, B 2 of 8) and in f3 (A 1 of 4, B 1 of 4)."

	| sum |
	sum := MMCTypeComparison sum: {
			       ((self typedFileNamed: 'f1.txt') typeComparisonFor: 'Class').
			       ((self typedFileNamed: 'f3.txt') typeComparisonFor: 'Class') }.
	self assert: sum typeName equals: 'Class'.
	self assert: sum regionCountA equals: 2.
	self assert: sum regionCountB equals: 3.
	self assert: sum coveredSizeA equals: 17.
	self assert: sum coveredSizeB equals: 12.
	self assert: sum bothSize equals: 8.
	self assert: sum divergenceSize equals: 12.
	self assert: sum significantDivergenceSize equals: 7.
	self assert: sum totalDivergenceSize equals: 25.
	self assert: sum totalSignificantDivergenceSize equals: 14
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testTotalsAreTheDivergenceOfTheFile [

	| t |
	t := self typeOf: 'X' intervalsA: #(  ) intervalsB: #(  ).
	self assert: t totalDivergenceSize equals: 25.
	self assert: t totalSignificantDivergenceSize equals: 14
]

{ #category : 'tests' }
MMCTypeComparisonTest >> testTypeNameIsKept [

	self
		assert:
		(self typeOf: 'X' intervalsA: #(  ) intervalsB: #(  )) typeName
		equals: 'X'
]

{ #category : 'helpers' }
MMCTypeComparisonTest >> typeOf: aTypeName intervalsA: intervalsA intervalsB: intervalsB [

	^ MMCTypeComparison
		  typeName: aTypeName
		  intervalsA: intervalsA
		  intervalsB: intervalsB
		  in: self zoneFile
]

{ #category : 'helpers' }
MMCTypeComparisonTest >> typedFileNamed: aFileName [
	"The file comparison of one of the three files of addTypedFiles, in a fresh comparison."

	^ self comparison fileComparisonFor: aFileName
]

{ #category : 'helpers' }
MMCTypeComparisonTest >> zoneFile [
	"A new MMCFileComparison of the zone fixture (36 characters, raw divergence 25, significant 14; blanks at 6, 9, 10, 15, 16, 18, 19, 24, 28, 33, 36)."

	^ self zoneFileComparison
]
