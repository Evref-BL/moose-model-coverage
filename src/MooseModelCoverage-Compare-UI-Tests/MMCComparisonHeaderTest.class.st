Class {
	#name : 'MMCComparisonHeaderTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonHeaderTest >> pathOf: aFolder [

	^ aFolder asFileReference path pathString
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testComparableBannerNamesBothModels [

	| header |
	modelA name: 'alpha'.
	modelB name: 'beta'.
	header := MMCComparisonHeader on: self computedTypedComparison.
	self assert: header isComparable.
	self
		assert: header bannerText
		equals: 'Comparison of alpha (A) and beta (B)'
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testComparableDetailLinesAreTheGlobalFigures [
	"Summary of the three files: coverage A 69.2 %, B 51.3 %, jaccard 42.4 %, divergence 48.7 %."

	| lines |
	lines := (MMCComparisonHeader on: self computedTypedComparison)
		         detailLines.
	self assert: lines size equals: 3.
	self assert: (lines at: 1) equals: 'Coverage A: 69.2 %, B: 51.3 %'.
	self
		assert: (lines at: 2)
		equals: 'Jaccard: 42.4 %, divergence: 48.7 %'.
	self
		assert: (lines at: 3)
		equals:
		'Files: 3 common, 0 only in A, 0 only in B, 0 excluded, 2 divergent'
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testComparableDetailLinesCountExcludedAndOneSidedFiles [

	| lines comparison |
	self addTypedFiles.
	self addGoneFile.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self cover: { (1 -> 1) } on: 'onlyB1.txt' in: modelB.
	self cover: { (1 -> 1) } on: 'onlyB2.txt' in: modelB.
	comparison := self comparison.
	comparison computeAll.
	lines := (MMCComparisonHeader on: comparison) detailLines.
	self
		assert: (lines at: 3)
		equals:
		'Files: 4 common, 1 only in A, 2 only in B, 1 excluded, 2 divergent'
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testComparableHeaderBeforeAnyComputationHasZeroFigures [

	| header |
	self addTypedFiles.
	header := MMCComparisonHeader on: self comparison.
	self assert: header isComparable.
	self assert: header detailLines size equals: 3.
	self
		assert: (header detailLines at: 3)
		equals:
		'Files: 3 common, 0 only in A, 0 only in B, 0 excluded, 0 divergent'
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testComparisonWithoutWarningHasNoWarningLine [

	| header |
	header := MMCComparisonHeader on: self computedTypedComparison.
	self deny: header hasWarnings.
	self assert: header warningLines isEmpty
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testDifferentRootFoldersBanner [

	| header comparison |
	comparison := self incomparableComparison.
	header := MMCComparisonHeader on: comparison.
	self deny: header isComparable.
	self
		assert: header bannerText
		equals: 'Comparison impossible: ' , comparison verdict message
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testDifferentRootFoldersDetailLines [

	| lines comparison |
	comparison := self incomparableComparison.
	lines := (MMCComparisonHeader on: comparison) detailLines.
	self assert: (lines at: 1) equals: 'Reason: differentRootFolders'.
	self assert: (lines at: 2) equals: 'Sides: both'.
	self
		assert: (lines at: 3)
		equals: 'Root folder A: ' , (self pathOf: comparison rootFolderA).
	self
		assert: (lines at: 4)
		equals: 'Root folder B: ' , (self pathOf: comparison rootFolderB).
	self
		assert: (lines at: 5)
		equals: 'pathA: ' , (self pathOf: comparison rootFolderA).
	self
		assert: (lines at: 6)
		equals: 'pathB: ' , (self pathOf: comparison rootFolderB).
	self assert: lines size equals: 6
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testIncomparableHeaderHasNoWarningLine [

	| header |
	header := MMCComparisonHeader on: self incomparableComparison.
	self deny: header hasWarnings.
	self assert: header warningLines isEmpty
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testMissingRootFolderOnBothSidesHasNoRootFolderLine [

	| lines |
	lines := (MMCComparisonHeader on: (MMCCoverageComparison
			           between: FamixJavaModel new
			           and: FamixJavaModel new)) detailLines.
	self assert: (lines at: 1) equals: 'Reason: missingRootFolder'.
	self assert: (lines at: 2) equals: 'Sides: both'.
	self assert:
		(lines allSatisfy: [ :each | (each beginsWith: 'Root folder') not ])
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testMissingRootFolderOnSideA [
	"Only the root folder of B is known."

	| header lines |
	header := MMCComparisonHeader on:
		          (MMCCoverageComparison
			           between: FamixJavaModel new
			           and: modelB).
	lines := header detailLines.
	self deny: header isComparable.
	self
		assert: header bannerText
		equals: 'Comparison impossible: Model A: no explicit root folder'.
	self assert: (lines at: 1) equals: 'Reason: missingRootFolder'.
	self assert: (lines at: 2) equals: 'Sides: A'.
	self
		assert: (lines at: 3)
		equals: 'Root folder B: ' , (self pathOf: folder).
	self assert: lines size equals: 3
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testNoFileInModelListsBothRootFolders [

	| lines |
	lines := (MMCComparisonHeader on: (MMCCoverageComparison
			           between: (self newModelOn: folder)
			           and: (self newModelOn: folder))) detailLines.
	self assert: (lines at: 1) equals: 'Reason: noFileInModel'.
	self assert: (lines at: 2) equals: 'Sides: both'.
	self
		assert: (lines at: 3)
		equals: 'Root folder A: ' , (self pathOf: folder).
	self
		assert: (lines at: 4)
		equals: 'Root folder B: ' , (self pathOf: folder).
	self assert: lines size equals: 4
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testNoModelIsIncomparableWithoutRootFolderLine [

	| header |
	header := MMCComparisonHeader on:
		          (MMCCoverageComparison between: nil and: nil).
	self deny: header isComparable.
	self assert:
		(header bannerText beginsWith: 'Comparison impossible: ').
	self assert: (header detailLines allSatisfy: [ :each |
			 (each beginsWith: 'Root folder') not ])
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testRootFolderGivenAsStringIsComparableAgainstAFileReference [

	| header |
	self addTypedFiles.
	modelA attributeAt: #rootFolder put: folder pathString.
	header := MMCComparisonHeader on: self comparison.
	self assert: header isComparable.
	self assert: (header bannerText beginsWith: 'Comparison of ').
	self assert: header detailLines size equals: 3
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testRootFolderGivenAsStringShowsItsPathInTheDetailLines [

	| header other |
	other := (folder / 'other') ensureCreateDirectory.
	modelA attributeAt: #rootFolder put: other pathString.
	header := MMCComparisonHeader on:
		          (MMCCoverageComparison between: modelA and: modelB).
	self deny: header isComparable.
	self
		assert: (header detailLines at: 1)
		equals: 'Reason: differentRootFolders'.
	self
		assert: (header detailLines at: 3)
		equals: 'Root folder A: ' , (self pathOf: other).
	self
		assert: (header detailLines at: 4)
		equals: 'Root folder B: ' , (self pathOf: folder)
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testWarningWithoutFileHasNoFilePart [

	| header comparison |
	comparison := MMCCoverageComparison between: modelA and: modelA.
	header := MMCComparisonHeader on: comparison.
	self assert: header hasWarnings.
	self assert:
		(header warningLines allSatisfy: [ :each | each beginsWith: 'Side ' ]).
	self assert: (header warningLines anySatisfy: [ :each |
			 each includesSubstring: ': ' ])
]

{ #category : 'tests' }
MMCComparisonHeaderTest >> testWarningsAreOneLinePerWarningWithSideAndFile [

	| header |
	header := MMCComparisonHeader on:
		          self computedTypedComparisonWithGoneFile.
	self assert: header hasWarnings.
	self
		assert: header warningLines asArray
		equals: #( 'Side A, file gone.txt: Unreadable in model A: gone.txt'
			   'Side B, file gone.txt: Unreadable in model B: gone.txt' )
]
