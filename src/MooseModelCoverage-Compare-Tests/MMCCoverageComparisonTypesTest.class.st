Class {
	#name : 'MMCCoverageComparisonTypesTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> fullComparison [

	| c |
	c := self comparison.
	c computeAll.
	^ c
]

{ #category : 'helpers' }
MMCCoverageComparisonTypesTest >> incomparableComparisons [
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

{ #category : 'helpers' }
MMCCoverageComparisonTypesTest >> namesOf: aCollectionOfTypeComparisons [

	^ aCollectionOfTypeComparisons collect: [ :each | each typeName ]
]

{ #category : 'running' }
MMCCoverageComparisonTypesTest >> setUp [

	super setUp.
	self addTypedFiles
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testAttributeIsInBothModelsOverAllTheFiles [
	"A has it in f1, B has it in f2: not a type of one side only."

	| t |
	t := self
		     typeIn: self comparison fullTypeComparisons
		     named: 'Attribute'.
	self assert: t regionCountA equals: 1.
	self assert: t regionCountB equals: 1.
	self assert: t divergenceSize equals: 6.
	self assert: t significantDivergenceSize equals: 5.
	self assert: t share closeTo: 5 / 19.
	self deny: t isOnlyInA.
	self deny: t isOnlyInB
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testClassAggregate [
	"f1: A 1 region, B 2; f3: A 1, B 1; absent from f2."

	| t |
	t := self typeIn: self comparison fullTypeComparisons named: 'Class'.
	self assert: t regionCountA equals: 2.
	self assert: t regionCountB equals: 3.
	self assert: t coveredSizeA equals: 17.
	self assert: t coveredSizeB equals: 12.
	self assert: t onlyASize equals: 8.
	self assert: t onlyBSize equals: 4.
	self assert: t bothSize equals: 8.
	self assert: t divergenceSize equals: 12.
	self assert: t significantDivergenceSize equals: 7
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testClassSharesAreMeasuredAgainstTheDivergenceOfEveryFile [
	"Total divergence of f1, f2 and f3: 30 raw, 19 significant; f2 has no Class but its divergence counts."

	| t |
	t := self typeIn: self comparison fullTypeComparisons named: 'Class'.
	self assert: t totalDivergenceSize equals: 30.
	self assert: t totalSignificantDivergenceSize equals: 19.
	self assert: t share closeTo: 7 / 19.
	self assert: t shareRaw closeTo: 0.4
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingAClassDivergence [
	"Class diverges in f1 only (f3 has none)."

	| c |
	c := self comparison.
	c computeAll.
	self
		assert:
		((c comparisonsInvolvingType: 'Class') collect: #relativeName)
		equals: #( 'f1.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingATypeOnlyHoldTheComputedFiles [

	| c |
	c := self comparison.
	self assert: (c comparisonsInvolvingType: 'Method') isEmpty.
	c fileComparisonFor: 'f2.txt'.
	self
		assert:
		((c comparisonsInvolvingType: 'Method') collect: #relativeName)
		equals: #( 'f2.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingATypeUseTheRawDivergence [
	"a, space, b: B misses the space only: raw divergence 1 for the Class, significant 0. The file is still involved."

	| c |
	self
		addTypedFile: 'blank.txt'
		text: 'a b'
		regionsA: { {
				FamixJavaClass.
				1.
				3 } }
		regionsB: {
				{
					FamixJavaClass.
					1.
					1 }.
				{
					FamixJavaClass.
					3.
					3 } }.
	c := self comparison.
	c computeAll.
	self
		assert:
		((c comparisonsInvolvingType: 'Class') collect: #relativeName)
		equals: #( 'f1.txt' 'blank.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingATypeWithoutDivergenceAreEmpty [
	"Interface is in f3 which has no divergence."

	self assert:
		(self fullComparison comparisonsInvolvingType: 'Interface') isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingAnUnknownTypeAreEmpty [

	self assert:
		(self fullComparison comparisonsInvolvingType: 'Nope') isEmpty.
	self assert:
		(self fullComparison comparisonsInvolvingType: nil) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingAttributeSpanTwoFiles [

	self
		assert:
			((self fullComparison comparisonsInvolvingType: 'Attribute')
				 collect: #relativeName)
		equals: #( 'f1.txt' 'f2.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testComparisonsInvolvingMethodAreRankedByDivergence [

	self
		assert:
			((self fullComparison comparisonsInvolvingType: 'Method') collect:
				 #relativeName)
		equals: #( 'f1.txt' 'f2.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testEnumIsOnlyInB [

	| t |
	t := self typeIn: self comparison fullTypeComparisons named: 'Enum'.
	self assert: t isOnlyInB.
	self assert: t significantDivergenceSize equals: 2.
	self assert: t share closeTo: 2 / 19
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testFullTypeComparisonsAreSortedBySignificantDivergenceThenName [
	"Class 7 and Method 7 tie (name order), then Attribute 5, Enum 2, Interface 0."

	| list |
	list := self comparison fullTypeComparisons.
	self
		assert: (list collect: [ :each | each significantDivergenceSize ])
		equals: #( 7 7 5 2 0 )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testFullTypeComparisonsComputeEveryFile [

	| c |
	c := self comparison.
	c fullTypeComparisons.
	self assert: c isComplete
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testFullTypeComparisonsHaveOneEntryByTypeOfEitherModel [

	self
		assert: (self namesOf: self comparison fullTypeComparisons)
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' 'Interface' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testIncomparableComparisonHasNoType [

	self incomparableComparisons do: [ :each |
			self deny: each isComparable.
			self assert: each typeComparisons isEmpty.
			self assert: each fullTypeComparisons isEmpty.
			self assert: each typeNamesOnlyInA isEmpty.
			self assert: each typeNamesOnlyInB isEmpty.
			self assert: (each comparisonsInvolvingType: 'Class') isEmpty ]
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testInterfaceIsOnlyInAWithAZeroShare [
	"Nested in f3 under the same interval: it diverges nowhere but the total is not 0, so the share is 0.0 and not nil."

	| t |
	t := self
		     typeIn: self comparison fullTypeComparisons
		     named: 'Interface'.
	self assert: t isOnlyInA.
	self assert: t divergenceSize equals: 0.
	self assert: t share equals: 0.0
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testInvalidateEmptiesTheTypeComparisons [

	| c |
	c := self comparison.
	c fullTypeComparisons.
	c invalidate.
	self assert: c typeComparisons isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testMethodAggregateOverTwoFiles [
	"f1 and f2, absent from f3."

	| t |
	t := self typeIn: self comparison fullTypeComparisons named: 'Method'.
	self assert: t regionCountA equals: 4.
	self assert: t regionCountB equals: 4.
	self assert: t coveredSizeA equals: 16.
	self assert: t coveredSizeB equals: 7.
	self assert: t bothSize equals: 6.
	self assert: t divergenceSize equals: 9.
	self assert: t significantDivergenceSize equals: 7.
	self assert: t share closeTo: 7 / 19.
	self assert: t shareRaw closeTo: 0.3
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsAfterInvalidateAndRecomputationHaveTheSameValuesInNewObjects [

	| c before after |
	c := self comparison.
	before := c fullTypeComparisons.
	c invalidate.
	after := c fullTypeComparisons.
	self assert: (self namesOf: after) equals: (self namesOf: before).
	before with: after do: [ :a :b |
			self deny: a identicalTo: b.
			self assert: a divergenceSize equals: b divergenceSize.
			self assert: a share equals: b share ]
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsAreIdenticalAcrossRequestsOfTheFileComparisons [
	"Each request builds a new aggregate from the cached per file comparisons: same values."

	| c first second |
	c := self comparison.
	c computeAll.
	first := c typeComparisons.
	second := c typeComparisons.
	first with: second do: [ :a :b |
			self assert: a typeName equals: b typeName.
			self
				assert: a significantDivergenceSize
				equals: b significantDivergenceSize.
			self assert: a share equals: b share ]
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsAreNotTheOnesOfASingleFile [
	"The aggregate is a new object, the file comparison keeps its own."

	| c file t |
	c := self comparison.
	c computeAll.
	file := c fileComparisonFor: 'f1.txt'.
	t := self typeIn: c typeComparisons named: 'Class'.
	self deny: t identicalTo: (file typeComparisonFor: 'Class').
	self assert: (file typeComparisonFor: 'Class') regionCountA equals: 1.
	self
		assert:
		(file typeComparisonFor: 'Class') totalSignificantDivergenceSize
		equals: 14
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsComputeNothing [

	| c |
	c := self comparison.
	c typeComparisons.
	c typeNamesOnlyInA.
	self assert: c computedFileComparisons isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsExcludeFilesThatAreNotComparable [
	"gone.txt is anchored in both models but is not on the disk: excluded, its types do not count."

	| c |
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelB.
	c := self comparison.
	c computeAll.
	self
		assert: (self namesOf: c typeComparisons)
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' 'Interface' ).
	self
		assert: (self typeIn: c typeComparisons named: 'Class') regionCountA
		equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsGrowWithTheComputedFiles [

	| c |
	c := self comparison.
	c fileComparisonFor: 'f2.txt'.
	self assert: c typeComparisons size equals: 2.
	c fileComparisonFor: 'f3.txt'.
	self assert: c typeComparisons size equals: 4.
	c fileComparisonFor: 'f1.txt'.
	self assert: c typeComparisons size equals: 5
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsIsEmptyBeforeAnyComputation [

	self assert: self comparison typeComparisons isEmpty.
	self assert: self comparison typeNamesOnlyInA isEmpty.
	self assert: self comparison typeNamesOnlyInB isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsOnlyHoldTheComputedFiles [
	"Only f2 is computed: Method 3 of 5 and Attribute 2 of 5, no other type."

	| c list |
	c := self comparison.
	c fileComparisonFor: 'f2.txt'.
	list := c typeComparisons.
	self assert: (self namesOf: list) equals: #( 'Method' 'Attribute' ).
	self assert: (self typeIn: list named: 'Method') share closeTo: 3 / 5.
	self
		assert: (self typeIn: list named: 'Attribute') share
		closeTo: 2 / 5
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeComparisonsShareUsesTheDivergenceOfTheComputedFilesOnly [
	"f1 and f2 computed: totals 25 + 5 raw and 14 + 5 significant. Class is only in f1."

	| c t |
	c := self comparison.
	c fileComparisonFor: 'f1.txt'.
	c fileComparisonFor: 'f2.txt'.
	t := self typeIn: c typeComparisons named: 'Class'.
	self assert: t share closeTo: 7 / 19.
	self assert: t shareRaw closeTo: 12 / 30
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeNamesOnlyInA [

	| c |
	c := self comparison.
	c computeAll.
	self assert: c typeNamesOnlyInA equals: #( 'Interface' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeNamesOnlyInAreSorted [
	"abcdef: Method and Class in A only."

	| c |
	self
		addTypedFile: 'g.txt'
		text: 'abcdef'
		regionsA: {
				{
					FamixJavaMethod.
					1.
					2 }.
				{
					FamixJavaAnnotationType.
					3.
					4 } }
		regionsB: { {
				FamixJavaClass.
				5.
				6 } }.
	c := self comparison.
	c computeAll.
	self
		assert: c typeNamesOnlyInA
		equals: #( 'AnnotationType' 'Interface' )
]

{ #category : 'tests' }
MMCCoverageComparisonTypesTest >> testTypeNamesOnlyInB [

	| c |
	c := self comparison.
	c computeAll.
	self assert: c typeNamesOnlyInB equals: #( 'Enum' )
]

{ #category : 'helpers' }
MMCCoverageComparisonTypesTest >> typeIn: aCollection named: aName [

	^ aCollection detect: [ :each | each typeName = aName ]
]
