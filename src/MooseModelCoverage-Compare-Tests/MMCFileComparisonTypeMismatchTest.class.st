"
Pure tests of the type mismatch category (typeMismatchSet and friends) of the comparison backend.
"
Class {
	#name : 'MMCFileComparisonTypeMismatchTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCFileComparisonTypeMismatchTest >> assertNoTypeMismatch: aFileComparison [

	self assert: aFileComparison typeMismatchSet isEmpty.
	self assert: aFileComparison significantTypeMismatchSet isEmpty.
	self assert: aFileComparison typeMismatchSize equals: 0.
	self assert: aFileComparison significantTypeMismatchSize equals: 0.
	self assert: aFileComparison typeMismatchIntervals isEmpty.
	self deny: aFileComparison hasTypeMismatch
]

{ #category : 'helpers' }
MMCFileComparisonTypeMismatchTest >> assertTypeMismatchOfNotComparable: aFileComparison [

	self deny: aFileComparison isComparable.
	self assertNoTypeMismatch: aFileComparison.
	self assert: aFileComparison typeMismatchRatio isNil
]

{ #category : 'helpers' }
MMCFileComparisonTypeMismatchTest >> fileOfText: aTextA specs: specsA andText: aTextB specs: specsB [

	| folderA folderB |
	folderA := folder / 'a'.
	folderB := folder / 'b'.
	folderA ensureCreateDirectory.
	folderB ensureCreateDirectory.
	^ MMCFileComparison
		  relativeName: 'f.txt'
		  coverageA:
		  (self typedCoverageOfText: aTextA specs: specsA inFolder: folderA)
		  coverageB:
		  (self typedCoverageOfText: aTextB specs: specsB inFolder: folderB)
]

{ #category : 'helpers' }
MMCFileComparisonTypeMismatchTest >> fileOfText: aText specsA: specsA specsB: specsB [

	^ self
		  fileOfText: aText
		  specs: specsA
		  andText: aText
		  specs: specsB
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testATypePresentOnOneSideOnlyContributesNothing [

	| c |
	"Method only in A: Class is common everywhere."
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaClass.
					     1.
					     30 }.
				     {
					     FamixJavaMethod.
					     1.
					     30 } }
		     specsB: { {
				     FamixJavaClass.
				     1.
				     30 } }.
	self assert: c bothSize equals: 30.
	self assertNoTypeMismatch: c.
	"Attribute only in B: Method and Class never meet."
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     30 } }
		     specsB: {
				     {
					     FamixJavaClass.
					     1.
					     30 }.
				     {
					     FamixJavaAttribute.
					     1.
					     30 } }.
	self assert: c typeMismatchSize equals: 30
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testBlanksInsideAMismatchAreOnlyInTheRawSet [
	"aaaa, 4 spaces, bbbb: both 1-12 and mismatch 1-12 (12), significant 8."

	| c |
	c := self
		     fileOfText: 'aaaa    bbbb'
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     12 } }
		     specsB: { {
				     FamixJavaClass.
				     1.
				     12 } }.
	self assert: c typeMismatchSize equals: 12.
	self assert: c significantTypeMismatchSize equals: 8.
	self assert: c typeMismatchIntervals equals: { (1 to: 12) }.
	self
		assert: c significantTypeMismatchSet intervals asArray
		equals: {
				(1 to: 4).
				(9 to: 12) }.
	self assert: c hasTypeMismatch.
	self assert: c typeMismatchRatio closeTo: 1.0
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testDifferentTextsAreNotComparable [

	| c |
	c := self
		     fileOfText: 'abcdef'
		     specs: { {
				     FamixJavaMethod.
				     1.
				     3 } }
		     andText: 'abcdeg'
		     specs: { {
				     FamixJavaClass.
				     1.
				     3 } }.
	self assert: c state equals: #textsDiffer.
	self assertTypeMismatchOfNotComparable: c
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testExistingValuesAreUnchanged [
	"bothSet, onlyASet, onlyBSet, neitherSet and the derived values are those of the plain coverage sets, mismatch or not."

	| c coveredA coveredB whole |
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaClass.
					     1.
					     30 }.
				     {
					     FamixJavaMethod.
					     20.
					     40 } }
		     specsB: {
				     {
					     FamixJavaClass.
					     10.
					     32 }.
				     {
					     FamixJavaMethod.
					     38.
					     50 } }.
	coveredA := c coverageA coveredSet.
	coveredB := c coverageB coveredSet.
	whole := MMCIntervalSet withAll: { (1 to: 60) }.
	"Query the mismatch first, then check the other values."
	self assert: c typeMismatchSize equals: 2.
	self assert: c bothSet equals: (coveredA intersection: coveredB).
	self assert: c onlyASet equals: (coveredA difference: coveredB).
	self assert: c onlyBSet equals: (coveredB difference: coveredA).
	self
		assert: c neitherSet
		equals: (whole difference: (coveredA union: coveredB)).
	self assert: c bothSize equals: 26.
	self assert: c onlyASize equals: 14.
	self assert: c onlyBSize equals: 10.
	self assert: c neitherSize equals: 10.
	self assert: c divergenceSize equals: 24.
	self assert: c jaccard closeTo: 26 / 50
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testMethodAgainstClassIsFullMismatch [

	| c |
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     50 } }
		     specsB: { {
				     FamixJavaClass.
				     1.
				     50 } }.
	self assert: c state equals: #comparable.
	self assert: c bothSize equals: 50.
	self assert: c typeMismatchSize equals: 50.
	self assert: c significantTypeMismatchSize equals: 50.
	self assert: c typeMismatchIntervals equals: { (1 to: 50) }.
	self assert: c hasTypeMismatch.
	self assert: c typeMismatchRatio closeTo: 1.0.
	self assert: c jaccard closeTo: 1.0.
	self assert: c divergenceSize equals: 0
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testMismatchInSeveralIntervals [
	"A Method 1-10, Method 21-30, Class 41-50; B Class 1-10, 21-30, 41-50: only 41-50 shares a type."

	| c |
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaMethod.
					     1.
					     10 }.
				     {
					     FamixJavaMethod.
					     21.
					     30 }.
				     {
					     FamixJavaClass.
					     41.
					     50 } }
		     specsB: {
				     {
					     FamixJavaClass.
					     1.
					     10 }.
				     {
					     FamixJavaClass.
					     21.
					     30 }.
				     {
					     FamixJavaClass.
					     41.
					     50 } }.
	self assert: c bothSize equals: 30.
	self assert: c typeMismatchIntervals equals: {
			(1 to: 10).
			(21 to: 30) }.
	self assert: c typeMismatchSize equals: 20.
	self assert: c typeMismatchRatio closeTo: 20 / 30
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testMismatchIsIncludedInBothAndSignificantMismatchInMismatch [

	| c |
	c := self
		     fileOfText: 'aaaa    bbbb    cccc'
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     16 } }
		     specsB: { {
				     FamixJavaClass.
				     3.
				     20 } }.
	self assert: (c typeMismatchSet difference: c bothSet) isEmpty.
	self assert:
		(c significantTypeMismatchSet difference: c typeMismatchSet) isEmpty.
	self assert:
		(c significantTypeMismatchSet difference: c significantBothSet)
			isEmpty.
	self assert: c typeMismatchSize equals: c bothSize.
	self assert: c bothSize equals: 14
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testMismatchMadeOfBlanksOnlyIsNotSignificant [
	"Both covered characters 3-6 are blank: raw mismatch 4, no significant both, ratio nil."

	| c |
	c := self
		     fileOfText: 'ab    cd'
		     specsA: { {
				     FamixJavaMethod.
				     3.
				     6 } }
		     specsB: { {
				     FamixJavaClass.
				     3.
				     6 } }.
	self assert: c bothSize equals: 4.
	self assert: c significantBothSize equals: 0.
	self assert: c typeMismatchSize equals: 4.
	self assert: c significantTypeMismatchSize equals: 0.
	self deny: c hasTypeMismatch.
	self assert: c typeMismatchRatio isNil
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testMismatchPartlyBlankHasAFractionalRatio [
	"A Method 1-12, B Class 1-8 on aaaa, 4 spaces, bbbb: both 1-8 (4 significant), all mismatch."

	| c |
	c := self
		     fileOfText: 'aaaa    bbbb'
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     12 } }
		     specsB: { {
				     FamixJavaClass.
				     1.
				     8 } }.
	self assert: c bothSize equals: 8.
	self assert: c significantBothSize equals: 4.
	self assert: c typeMismatchSize equals: 8.
	self assert: c significantTypeMismatchSize equals: 4.
	self assert: c typeMismatchRatio closeTo: 1.0
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testNestingIsNotMismatch [
	"A Class 1-50 containing Method 10-20 against B Class 1-50: every both character is in Class on both sides."

	| c |
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaClass.
					     1.
					     50 }.
				     {
					     FamixJavaMethod.
					     10.
					     20 } }
		     specsB: { {
				     FamixJavaClass.
				     1.
				     50 } }.
	self assert: c bothSize equals: 50.
	self assertNoTypeMismatch: c.
	self assert: c typeMismatchRatio closeTo: 0.0
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testNoBothCharacterMeansNilRatio [

	| c |
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     10 } }
		     specsB: { {
				     FamixJavaClass.
				     20.
				     30 } }.
	self assert: c bothSize equals: 0.
	self assertNoTypeMismatch: c.
	self assert: c typeMismatchRatio isNil
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testNothingCoveredMeansNoMismatch [

	| c |
	c := self fileOfText: self xText specsA: #(  ) specsB: #(  ).
	self assert: c state equals: #comparable.
	self assertNoTypeMismatch: c.
	self assert: c typeMismatchRatio isNil
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testPartialOverlapOfDifferentTypes [
	"A Method 1-30, B Class 20-50: both 20-30 (11), no common type. Hand values: onlyA 1-19 (19), onlyB 31-50 (20), divergence 39, jaccard 11/50."

	| c |
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     30 } }
		     specsB: { {
				     FamixJavaClass.
				     20.
				     50 } }.
	self assert: c bothSize equals: 11.
	self assert: c typeMismatchIntervals equals: { (20 to: 30) }.
	self assert: c typeMismatchSize equals: 11.
	self assert: c significantTypeMismatchSize equals: 11.
	self assert: c divergenceSize equals: 39.
	self assert: c jaccard closeTo: 11 / 50.
	self assert: (c jaccard - 0.22) abs < 0.005.
	self assert: c typeMismatchRatio closeTo: 1.0
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testPartialOverlapWithTwoTypesOnBothSides [
	"A Class 1-30 + Method 20-40, B Class 10-32 + Method 38-50. Both 10-32 and 38-40 (26). Class common 10-30, Method common 38-40: mismatch 31-32."

	| c |
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaClass.
					     1.
					     30 }.
				     {
					     FamixJavaMethod.
					     20.
					     40 } }
		     specsB: {
				     {
					     FamixJavaClass.
					     10.
					     32 }.
				     {
					     FamixJavaMethod.
					     38.
					     50 } }.
	self assert: c bothSize equals: 26.
	self assert: c typeMismatchIntervals equals: { (31 to: 32) }.
	self assert: c typeMismatchSize equals: 2.
	self assert: c typeMismatchRatio closeTo: 2 / 26
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testRegionsBeyondTheFileAreIgnoredByTheCoverage [
	"The coverage ignores anchors ending after the text (60 characters): they cover nothing, hence no mismatch; the valid regions still count."

	| c |
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaMethod.
					     1.
					     80 }.
				     {
					     FamixJavaMethod.
					     1.
					     10 } }
		     specsB: {
				     {
					     FamixJavaClass.
					     1.
					     80 }.
				     {
					     FamixJavaClass.
					     1.
					     10 } }.
	self assert: c bothSize equals: 10.
	self assert: c typeMismatchSize equals: 10.
	self assert: c typeMismatchIntervals equals: { (1 to: 10) }
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testRepeatedQueriesAnswerTheSameValues [

	| c first |
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     30 } }
		     specsB: { {
				     FamixJavaClass.
				     20.
				     50 } }.
	first := c typeMismatchSet.
	self assert: c typeMismatchSet equals: first.
	self assert: c typeMismatchSize equals: 11.
	self assert: c typeMismatchSize equals: 11
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testReturnedSetsAreCopies [

	| c set significantSet |
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     30 } }
		     specsB: { {
				     FamixJavaClass.
				     20.
				     50 } }.
	set := c typeMismatchSet.
	significantSet := c significantTypeMismatchSet.
	self deny: set == c typeMismatchSet.
	self deny: significantSet == c significantTypeMismatchSet.
	set addFrom: 40 to: 60.
	significantSet addFrom: 40 to: 60.
	self assert: c typeMismatchSize equals: 11.
	self assert: c significantTypeMismatchSize equals: 11.
	self assert: c typeMismatchIntervals equals: { (20 to: 30) }.
	self
		assert: c significantTypeMismatchSet intervals asArray
		equals: { (20 to: 30) }
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testSameTypeOnBothSidesIsNoMismatch [

	| c |
	c := self
		     fileOfText: self xText
		     specsA: { {
				     FamixJavaMethod.
				     1.
				     50 } }
		     specsB: { {
				     FamixJavaMethod.
				     1.
				     50 } }.
	self assert: c bothSize equals: 50.
	self assertNoTypeMismatch: c.
	self assert: c typeMismatchRatio closeTo: 0.0
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testSeveralTypesOnEachSide [
	"A Class 1-20 + Method 10-30, B Class 1-10 + Attribute 25-40. Both 1-10 and 25-30; Class common 1-10; Method only in A, Attribute only in B: mismatch 25-30."

	| c |
	c := self
		     fileOfText: self xText
		     specsA: {
				     {
					     FamixJavaClass.
					     1.
					     20 }.
				     {
					     FamixJavaMethod.
					     10.
					     30 } }
		     specsB: {
				     {
					     FamixJavaClass.
					     1.
					     10 }.
				     {
					     FamixJavaAttribute.
					     25.
					     40 } }.
	self assert: c bothSize equals: 16.
	self assert: c typeMismatchIntervals equals: { (25 to: 30) }.
	self assert: c typeMismatchSize equals: 6.
	self assert: c typeMismatchRatio closeTo: 6 / 16
]

{ #category : 'tests' }
MMCFileComparisonTypeMismatchTest >> testUnreadableSidesAreNotComparable [

	| c |
	c := self
		     fileOfText: nil
		     specs: { {
				     FamixJavaMethod.
				     1.
				     3 } }
		     andText: 'abcdef'
		     specs: { {
				     FamixJavaClass.
				     1.
				     3 } }.
	self assert: c state equals: #unreadableA.
	self assertTypeMismatchOfNotComparable: c.
	c := self
		     fileOfText: 'abcdef'
		     specs: { {
				     FamixJavaMethod.
				     1.
				     3 } }
		     andText: nil
		     specs: { {
				     FamixJavaClass.
				     1.
				     3 } }.
	self assert: c state equals: #unreadableB.
	self assertTypeMismatchOfNotComparable: c.
	c := self
		     fileOfText: nil
		     specs: { {
				     FamixJavaMethod.
				     1.
				     3 } }
		     andText: nil
		     specs: { {
				     FamixJavaClass.
				     1.
				     3 } }.
	self assert: c state equals: #unreadableBoth.
	self assertTypeMismatchOfNotComparable: c
]

{ #category : 'helpers' }
MMCFileComparisonTypeMismatchTest >> typedCoverageOfText: aText specs: aCollectionOfSpecifications inFolder: aFolder [
	"The MMCFileCoverage of f.txt (typed regions { class. start. end }) in a fresh model rooted in aFolder. A nil text leaves no file (unreadable); no specification anchors an out of bounds class so that the file is still in the inventory."

	| model files |
	aText
		ifNil: [ (aFolder / 'f.txt') ensureDelete ]
		ifNotNil: [ self writeText: aText to: 'f.txt' in: aFolder ].
	model := self newModelOn: aFolder.
	aCollectionOfSpecifications ifEmpty: [
			self
				classOn: 'f.txt'
				from: 1000
				to: 1001
				in: model ].
	self coverTyped: aCollectionOfSpecifications on: 'f.txt' in: model.
	files := MMCModelFiles on: model.
	^ files coverageFor: files files first
]

{ #category : 'helpers' }
MMCFileComparisonTypeMismatchTest >> xText [
	"60 non blank characters."

	^ String new: 60 withAll: $x
]
