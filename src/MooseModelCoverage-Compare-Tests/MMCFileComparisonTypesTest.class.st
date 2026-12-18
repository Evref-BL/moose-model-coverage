Class {
	#name : 'MMCFileComparisonTypesTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCFileComparisonTypesTest >> assertNoTypeIn: aFileComparison [

	self assert: aFileComparison typeNames isEmpty.
	self assert: aFileComparison typeComparisons isEmpty.
	self assert: (aFileComparison typeComparisonFor: 'Class') isNil.
	self assert: aFileComparison layerComparison isNil
]

{ #category : 'helpers' }
MMCFileComparisonTypesTest >> fixture [
	"A new MMCFileComparison of the zone fixture (raw divergence 25, significant 14)."

	^ self zoneFileComparison
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testAttributeIsOnlyInA [
	"Attribute: A has 22-27 only; onlyA 24-27 (4, 3 significant)."

	| t |
	t := self typeNamed: 'Attribute'.
	self assert: t regionCountA equals: 1.
	self assert: t regionCountB equals: 0.
	self assert: t coveredSizeA equals: 6.
	self assert: t coveredSizeB equals: 0.
	self assert: t significantCoveredSizeA equals: 5.
	self assert: t significantCoveredSizeB equals: 0.
	self assert: t onlyASize equals: 4.
	self assert: t onlyBSize equals: 0.
	self assert: t bothSize equals: 0.
	self assert: t significantDivergenceSize equals: 3.
	self assert: t isOnlyInA.
	self deny: t isOnlyInB
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testAttributeShares [

	self assert: (self typeNamed: 'Attribute') share closeTo: 3 / 14.
	self assert: (self typeNamed: 'Attribute') shareRaw closeTo: 0.16
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testClassCountsAndSizes [
	"Class: A has Class 1-13; B has Class 1-4 and Class 33-36."

	| t |
	t := self typeNamed: 'Class'.
	self assert: t regionCountA equals: 1.
	self assert: t regionCountB equals: 2.
	self assert: t coveredSizeA equals: 13.
	self assert: t coveredSizeB equals: 8.
	self assert: t significantCoveredSizeA equals: 10.
	self assert: t significantCoveredSizeB equals: 6
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testClassDivergenceParts [
	"onlyA 5-6, 8-13 (8) and onlyB 33-36 (4); both 1-4."

	| t |
	t := self typeNamed: 'Class'.
	self assert: t onlyASize equals: 8.
	self assert: t onlyBSize equals: 4.
	self assert: t bothSize equals: 4.
	self assert: t significantOnlyASize equals: 5.
	self assert: t significantOnlyBSize equals: 2.
	self assert: t significantBothSize equals: 4.
	self assert: t divergenceSize equals: 12.
	self assert: t significantDivergenceSize equals: 7
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testClassShares [
	"7 of the 14 significant and 12 of the 25 raw divergent characters."

	| t |
	t := self typeNamed: 'Class'.
	self assert: t share closeTo: 0.5.
	self assert: t shareRaw closeTo: 0.48
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testDifferentTextsGiveNoType [

	self assertNoTypeIn: (self
			 fileComparisonOfText: 'abc'
			 ranges: { (1 -> 2) }
			 andText: 'abd'
			 ranges: { (2 -> 3) })
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testEnumIsOnlyInB [
	"Enum: B has 14-19 only; onlyB 14-19 (6, 2 significant)."

	| t |
	t := self typeNamed: 'Enum'.
	self assert: t regionCountA equals: 0.
	self assert: t regionCountB equals: 1.
	self assert: t coveredSizeA equals: 0.
	self assert: t coveredSizeB equals: 6.
	self assert: t significantCoveredSizeB equals: 2.
	self assert: t onlyASize equals: 0.
	self assert: t onlyBSize equals: 6.
	self assert: t significantDivergenceSize equals: 2.
	self assert: t isOnlyInB.
	self deny: t isOnlyInA
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testEnumShares [

	self assert: (self typeNamed: 'Enum') share closeTo: 2 / 14.
	self assert: (self typeNamed: 'Enum') shareRaw closeTo: 0.24
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testEveryShareIsAtMostOneInASingleFile [

	self typeComparisonsOfTheFixture do: [ :each |
			self assert: each share <= 1.
			self assert: each shareRaw <= 1 ]
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testIdenticalFileHasTypesWithNoDivergence [

	| c |
	c := self identicalComparison.
	self assert: c typeNames equals: #( 'Class' ).
	self
		assert: c typeComparisons first significantDivergenceSize
		equals: 0.
	self assert: c typeComparisons first share isNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testMethodCountsAndSizes [
	"Method: A has 3-8, 5-6 (nested) and 20-23; B has 7-7, 22-23 and 28-28."

	| t |
	t := self typeNamed: 'Method'.
	self assert: t regionCountA equals: 3.
	self assert: t regionCountB equals: 3.
	self assert: t coveredSizeA equals: 10.
	self assert: t coveredSizeB equals: 4.
	self assert: t significantCoveredSizeA equals: 9.
	self assert: t significantCoveredSizeB equals: 3
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testMethodDivergenceParts [
	"onlyA 5-6, 8, 20-21 (5) and onlyB 28 (1, a tab); both 7 and 22-23 (3)."

	| t |
	t := self typeNamed: 'Method'.
	self assert: t onlyASize equals: 5.
	self assert: t onlyBSize equals: 1.
	self assert: t bothSize equals: 3.
	self assert: t significantOnlyASize equals: 4.
	self assert: t significantOnlyBSize equals: 0.
	self assert: t significantBothSize equals: 3.
	self assert: t divergenceSize equals: 6.
	self assert: t significantDivergenceSize equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testMethodShares [

	self assert: (self typeNamed: 'Method') share closeTo: 4 / 14.
	self assert: (self typeNamed: 'Method') shareRaw closeTo: 0.24
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testRegionsOutsideTheTextAreNotATypeOfTheFile [
	"The out of bounds class used by the fixture to keep a file in the inventory gives no region, so no type."

	self assert: self emptyCoverageComparison typeNames isEmpty.
	self assert:
		(self emptyCoverageComparison typeComparisonFor: 'Class') isNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testShareIsNilWhenTheDivergenceIsOnlyBlank [
	"a, space, b: B covers a and b, A everything. The divergence is one blank: raw 1, significant 0."

	| c t |
	self
		addTypedFile: 'f.txt'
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
	c := self comparison fileComparisonFor: 'f.txt'.
	t := c typeComparisonFor: 'Class'.
	self assert: t share isNil.
	self assert: t shareRaw equals: 1.0.
	self assert: t significantDivergenceSize equals: 0.
	self assert: t divergenceSize equals: 1
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testShareIsNilWhenTheFileHasNoDivergence [
	"a, b, c, d covered alike by a Class of each side."

	| c t |
	self
		addTypedFile: 'f.txt'
		text: 'abcd'
		regionsA: { {
				FamixJavaClass.
				1.
				4 } }
		regionsB: { {
				FamixJavaClass.
				1.
				4 } }.
	c := self comparison fileComparisonFor: 'f.txt'.
	t := c typeComparisonFor: 'Class'.
	self assert: t share isNil.
	self assert: t shareRaw isNil.
	self assert: t divergenceSize equals: 0.
	self assert: t bothSize equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testShareIsZeroForATypeWithoutDivergenceInAFileWithSome [
	"abcd: A has a Class on 1-4. B has a Class on 1-2 and an Attribute on 1-2: the Attribute diverges nowhere."

	| c t |
	self
		addTypedFile: 'f.txt'
		text: 'abcd'
		regionsA: { {
				FamixJavaClass.
				1.
				4 } }
		regionsB: {
				{
					FamixJavaClass.
					1.
					2 }.
				{
					FamixJavaAttribute.
					1.
					2 } }.
	c := self comparison fileComparisonFor: 'f.txt'.
	t := c typeComparisonFor: 'Attribute'.
	self assert: t isOnlyInB.
	self assert: t significantDivergenceSize equals: 0.
	self assert: t share equals: 0.0.
	self assert: t shareRaw equals: 0.0.
	self assert: (c typeComparisonFor: 'Class') share equals: 1.0
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testSharesOfNestedTypesCanSumToMoreThanOne [
	"The characters 5 and 8 are covered by a Class and by a Method of A: both count them. 16 / 14 in all."

	| sum |
	sum := self typeComparisonsOfTheFixture
		       inject: 0
		       into: [ :acc :each | acc + each share ].
	self assert: sum closeTo: 16 / 14.
	self assert: sum > 1
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTotalsAreThoseOfTheFile [

	self typeComparisonsOfTheFixture do: [ :each |
			self assert: each totalDivergenceSize equals: 25.
			self assert: each totalSignificantDivergenceSize equals: 14 ]
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonForAKnownType [

	self assert: (self typeNamed: 'Class') typeName equals: 'Class'.
	self assert: (self typeNamed: 'Enum') typeName equals: 'Enum'
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonForAPrefixedNameIsNil [

	self assert: (self typeNamed: 'FamixJavaClass') isNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonForAnUnknownTypeIsNil [

	self assert: (self typeNamed: 'Interface') isNil.
	self assert: (self typeNamed: 'class') isNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonForNilIsNil [

	self assert: (self typeNamed: nil) isNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonIsTheSameObjectOnEachRequest [

	| c |
	c := self fixture.
	self
		assert: (c typeComparisonFor: 'Class')
		identicalTo: (c typeComparisonFor: 'Class')
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsAnswerAFreshCollectionEachTime [

	| c |
	c := self fixture.
	c typeComparisons at: 1 put: nil.
	self assert: c typeComparisons first isNotNil.
	self assert: c typeComparisons size equals: 4
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsAreCached [

	| c first second |
	c := self fixture.
	first := c typeComparisons.
	second := c typeComparisons.
	self assert: second size equals: first size.
	first with: second do: [ :a :b | self assert: a identicalTo: b ]
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsAreNotRecomputedAfterTheFirstRequest [
	"The cache keeps the very same dictionary."

	| c dictionary |
	c := self fixture.
	c typeNames.
	dictionary := c instVarNamed: 'typeComparisonsByName'.
	c typeComparisons.
	c typeComparisonFor: 'Class'.
	self
		assert: (c instVarNamed: 'typeComparisonsByName')
		identicalTo: dictionary
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsAreSortedByDecreasingSignificantDivergence [
	"Class 7, Method 4, Attribute 3, Enum 2."

	self
		assert:
		(self fixture typeComparisons collect: [ :each | each typeName ])
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' )
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsHaveOneComparisonByTypeName [

	self
		assert:
			(self fixture typeComparisons collect: [ :each | each typeName ])
				sorted
		equals: self fixture typeNames
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsOfAnEmptyFile [

	self assert: self emptyFileComparison typeComparisons isEmpty
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsSharesTheObjectsOfTypeComparisonFor [

	| c |
	c := self fixture.
	c typeComparisons do: [ :each |
		self assert: each identicalTo: (c typeComparisonFor: each typeName) ]
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeComparisonsSortedByNameWhenTheDivergenceIsTheSame [
	"abcdef: A has a Method on 1-2, a Class on 3-4 and an Attribute on 5; B has an Enum on 6. Divergences: Class 2, Method 2, Attribute 1, Enum 1."

	| c |
	self
		addTypedFile: 'f.txt'
		text: 'abcdef'
		regionsA: {
				{
					FamixJavaMethod.
					1.
					2 }.
				{
					FamixJavaClass.
					3.
					4 }.
				{
					FamixJavaAttribute.
					5.
					5 } }
		regionsB: { {
				FamixJavaEnum.
				6.
				6 } }.
	c := self comparison fileComparisonFor: 'f.txt'.
	self
		assert: (c typeComparisons collect: [ :each | each typeName ])
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' )
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeInBothSidesIsOnlyInNeither [

	self deny: (self typeNamed: 'Class') isOnlyInA.
	self deny: (self typeNamed: 'Class') isOnlyInB.
	self deny: (self typeNamed: 'Method') isOnlyInA.
	self deny: (self typeNamed: 'Method') isOnlyInB
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeNamesAnswerAFreshCollectionEachTime [

	| c |
	c := self fixture.
	c typeNames at: 1 put: 'Other'.
	self assert: c typeNames first equals: 'Attribute'
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeNamesAreTheUnionOfBothSidesSorted [
	"A has Attribute, Class and Method; B has Class, Enum and Method."

	self
		assert: self fixture typeNames
		equals: #( 'Attribute' 'Class' 'Enum' 'Method' )
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypeNamesAreWithoutPrefix [

	self assert: (self fixture typeNames noneSatisfy: [ :each |
			 each beginsWith: 'Famix' ])
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypesAreComputedByTheFirstRequest [

	| c |
	c := self fixture.
	c typeNames.
	self assert: (c instVarNamed: 'typeComparisonsByName') isNotNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypesAreNotComputedAtCreation [

	self assert:
		(self fixture instVarNamed: 'typeComparisonsByName') isNil
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testTypesWithAnInvalidatedComparisonAreNewObjectsWithTheSameValues [

	| comparison before after |
	self addZoneFileNamed: 'f.txt'.
	comparison := self comparison.
	before := (comparison fileComparisonFor: 'f.txt') typeComparisonFor:
		          'Method'.
	comparison invalidate.
	after := (comparison fileComparisonFor: 'f.txt') typeComparisonFor:
		         'Method'.
	self deny: before identicalTo: after.
	self
		assert: after significantDivergenceSize
		equals: before significantDivergenceSize.
	self assert: after share equals: before share
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testUnreadableBothGivesNoType [

	self assertNoTypeIn: (self
			 fileComparisonOfText: nil
			 ranges: #(  )
			 andText: nil
			 ranges: #(  ))
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> testUnreadableSideGivesNoType [

	self assertNoTypeIn: (self
			 fileComparisonOfText: 'abc'
			 ranges: { (1 -> 2) }
			 andText: nil
			 ranges: #(  ))
]

{ #category : 'tests' }
MMCFileComparisonTypesTest >> typeComparisonsOfTheFixture [

	^ self fixture typeComparisons
]

{ #category : 'helpers' }
MMCFileComparisonTypesTest >> typeNamed: aTypeName [

	^ self fixture typeComparisonFor: aTypeName
]
