"
Pure tests of the type mismatch category (typeMismatchSet and friends) of the comparison backend.
"
Class {
	#name : 'MMCCoverageComparisonTypeMismatchTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCCoverageComparisonTypeMismatchTest >> addCountingMismatchFile [
	"a.txt, abcdef: A Method 1-3 against B Class 1-3 (mismatch 3), anchors counting the reads of the text."

	| anchorA anchorB entityA entityB |
	self writeText: 'abcdef' to: 'a.txt'.
	entityA := FamixJavaMethod new
		           name: 'MA';
		           yourself.
	modelA add: entityA.
	anchorA := MMCCountingIndexedFileAnchorStub new.
	anchorA fileName: 'a.txt'.
	anchorA startPos: 1.
	anchorA endPos: 3.
	modelA add: anchorA.
	entityA sourceAnchor: anchorA.
	entityB := FamixJavaClass new
		           name: 'CB';
		           yourself.
	modelB add: entityB.
	anchorB := MMCCountingIndexedFileAnchorStub new.
	anchorB fileName: 'a.txt'.
	anchorB startPos: 1.
	anchorB endPos: 3.
	modelB add: anchorB.
	entityB sourceAnchor: anchorB.
	MMCCountingIndexedFileAnchorStub resetCompleteTextCalls
]

{ #category : 'helpers' }
MMCCoverageComparisonTypeMismatchTest >> addMismatchFiles [
	"Raw / significant type mismatch by file: big.txt 50 / 50 (Method vs Class 1-50), mid.txt 11 / 11 (Method 1-30 vs Class 20-50), alpha.txt, beta.txt and Zeta.txt 10 / 10 each (Method vs Class 1-10), blank.txt 12 / 8 (aaaa, 4 spaces, bbbb), ok.txt 0 (Class on both sides). Raw total 103, significant total 99."

	self
		addTypedFile: 'big.txt'
		text: self xText
		regionsA: { {
				FamixJavaMethod.
				1.
				50 } }
		regionsB: { {
				FamixJavaClass.
				1.
				50 } }.
	self
		addTypedFile: 'mid.txt'
		text: self xText
		regionsA: { {
				FamixJavaMethod.
				1.
				30 } }
		regionsB: { {
				FamixJavaClass.
				20.
				50 } }.
	#( 'alpha.txt' 'beta.txt' 'Zeta.txt' ) do: [ :name |
			self
				addTypedFile: name
				text: self xText
				regionsA: { {
						FamixJavaMethod.
						1.
						10 } }
				regionsB: { {
						FamixJavaClass.
						1.
						10 } } ].
	self
		addTypedFile: 'blank.txt'
		text: 'aaaa    bbbb'
		regionsA: { {
				FamixJavaMethod.
				1.
				12 } }
		regionsB: { {
				FamixJavaClass.
				1.
				12 } }.
	self
		addTypedFile: 'ok.txt'
		text: self xText
		regionsA: { {
				FamixJavaClass.
				1.
				40 } }
		regionsB: { {
				FamixJavaClass.
				1.
				40 } }
]

{ #category : 'helpers' }
MMCCoverageComparisonTypeMismatchTest >> namesOf: aCollectionOfFileComparisons [

	^ aCollectionOfFileComparisons collect: [ :each | each relativeName ]
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testComparisonsWithTypeMismatchAreSortedBySignificantSizeThenLowercaseName [
	"big 50, mid 11, then alpha, beta and Zeta (10 each, lowercase order), blank (8 significant although 12 raw). ok.txt has no mismatch."

	| comparison |
	self addMismatchFiles.
	comparison := self comparison.
	comparison computeAll.
	self
		assert: (self namesOf: comparison comparisonsWithTypeMismatch)
		equals:
		#( 'big.txt' 'mid.txt' 'alpha.txt' 'beta.txt' 'Zeta.txt' 'blank.txt' ).
	self
		assert: (comparison comparisonsWithTypeMismatch collect: [ :each |
				 each significantTypeMismatchSize ])
		equals: #( 50 11 10 10 10 8 )
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testEmptyComparisonHasNoMismatch [

	| comparison |
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison comparisonsWithTypeMismatch isEmpty.
	self assert: comparison typeMismatchSize equals: 0.
	self assert: comparison significantTypeMismatchSize equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testFilesWithoutMismatchAreNotListed [

	| comparison |
	self addTypedFiles.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison comparableFileComparisons size equals: 3.
	self assert: comparison comparisonsWithTypeMismatch isEmpty.
	self assert: comparison typeMismatchSize equals: 0.
	self assert: comparison significantTypeMismatchSize equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testIncomparableComparisonHasNoMismatch [

	| other comparison |
	other := self newModelOn: (folder / 'other') ensureCreateDirectory.
	[
		self writeText: self xText to: 'f.txt'.
		self
			coverTyped: { {
					FamixJavaMethod.
					1.
					30 } }
			on: 'f.txt'
			in: modelA.
		self
			coverTyped: { {
					FamixJavaClass.
					1.
					30 } }
			on: 'f.txt'
			in: other.
		comparison := MMCCoverageComparison between: modelA and: other.
		comparison computeAll.
		self
			assert: comparison incomparableReason
			equals: #differentRootFolders.
		self assert: comparison comparisonsWithTypeMismatch isEmpty.
		self assert: comparison typeMismatchSize equals: 0.
		self assert: comparison significantTypeMismatchSize equals: 0 ]
		ensure: [ MMCColorSchemeRegistry removeFor: other ]
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testInvalidateClearsTheMismatch [

	| comparison |
	self addMismatchFiles.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison comparisonsWithTypeMismatch size equals: 6.
	comparison invalidate.
	self assert: comparison comparisonsWithTypeMismatch isEmpty.
	self assert: comparison typeMismatchSize equals: 0.
	self assert: comparison significantTypeMismatchSize equals: 0.
	comparison computeAll.
	self assert: comparison comparisonsWithTypeMismatch size equals: 6.
	self assert: comparison typeMismatchSize equals: 103
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testMismatchDoesNotChangeTheOtherTotals [
	"Zone fixture: the existing divergence totals stay 25 raw / 14 significant, no mismatch."

	| comparison |
	self addZoneFileNamed: 'f.txt'.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison typeMismatchSize equals: 0.
	self
		assert: (comparison fileComparisonFor: 'f.txt') divergenceSize
		equals: 25.
	self
		assert:
		(comparison fileComparisonFor: 'f.txt') significantDivergenceSize
		equals: 14
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testNothingComputedMeansNoMismatch [

	| comparison |
	self addMismatchFiles.
	comparison := self comparison.
	self assert: comparison comparisonsWithTypeMismatch isEmpty.
	self assert: comparison typeMismatchSize equals: 0.
	self assert: comparison significantTypeMismatchSize equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testOnlyComputedFilesCount [

	| comparison |
	self addMismatchFiles.
	comparison := self comparison.
	comparison fileComparisonFor: 'big.txt'.
	comparison fileComparisonFor: 'ok.txt'.
	self
		assert: (self namesOf: comparison comparisonsWithTypeMismatch)
		equals: #( 'big.txt' ).
	self assert: comparison typeMismatchSize equals: 50.
	self assert: comparison significantTypeMismatchSize equals: 50.
	comparison fileComparisonFor: 'blank.txt'.
	self assert: comparison typeMismatchSize equals: 62.
	self assert: comparison significantTypeMismatchSize equals: 58
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testRepeatedMismatchQueriesDoNotReadTheTextAgain [

	| comparison file calls |
	self addCountingMismatchFile.
	comparison := self comparison.
	file := comparison fileComparisonFor: 'a.txt'.
	self assert: file typeMismatchSize equals: 3.
	calls := MMCCountingIndexedFileAnchorStub completeTextCalls.
	self assert: file typeMismatchSize equals: 3.
	self assert: file significantTypeMismatchSize equals: 3.
	self assert: file typeMismatchSet size equals: 3.
	self assert: file significantTypeMismatchSet size equals: 3.
	self assert: file typeMismatchIntervals size equals: 1.
	self assert: file hasTypeMismatch.
	self assert: file typeMismatchRatio closeTo: 1.0.
	self assert: comparison comparisonsWithTypeMismatch size equals: 1.
	self assert: comparison typeMismatchSize equals: 3.
	self assert: comparison significantTypeMismatchSize equals: 3.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: calls.
	self assert: calls equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonTypeMismatchTest >> testTotalsSumTheComputedComparableFiles [

	| comparison |
	self addMismatchFiles.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison typeMismatchSize equals: 103.
	self assert: comparison significantTypeMismatchSize equals: 99
]

{ #category : 'helpers' }
MMCCoverageComparisonTypeMismatchTest >> xText [
	"60 non blank characters."

	^ String new: 60 withAll: $x
]
