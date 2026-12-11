"
Tests of the verdicts (incomparable cases, reasons, sides, priority order) of MMCCoverageComparison.
"
Class {
	#name : 'MMCCoverageComparisonVerdictTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCCoverageComparisonVerdictTest >> addCommonFile [
	"A file of the fixture folder anchored in both models."

	self
		addFile: 'a.txt'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (2 -> 4) }
]

{ #category : 'helpers' }
MMCCoverageComparisonVerdictTest >> assertVerdictOf: aComparison reason: aReason sides: aSide [

	self deny: aComparison isComparable.
	self deny: aComparison verdict isComparable.
	self assert: aComparison incomparableReason equals: aReason.
	self assert: aComparison verdict reason equals: aReason.
	self assert: aComparison verdict sides equals: aSide
]

{ #category : 'helpers' }
MMCCoverageComparisonVerdictTest >> canonicalPathOf: aFileReferenceOrString [

	^ aFileReferenceOrString asFileReference canonicalize pathString
]

{ #category : 'helpers' }
MMCCoverageComparisonVerdictTest >> modelRootedInMissingFolder: aName [
	"A model whose explicit root folder does not exist on disk."

	^ self newModelOn: folder / aName
]

{ #category : 'helpers' }
MMCCoverageComparisonVerdictTest >> modelWithoutRootFolder [

	^ FamixJavaModel new
]

{ #category : 'helpers' }
MMCCoverageComparisonVerdictTest >> otherExistingFolder [

	^ (folder / 'other') ensureCreateDirectory
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testBetweenFilesWithNilOnSideAIsIncomparableOnSideA [

	self
		assertVerdictOf: (MMCCoverageComparison
				 betweenFiles: nil
				 and: (MMCModelFiles on: modelB))
		reason: #nilModel
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testBetweenFilesWithNilOnSideBIsIncomparableOnSideB [

	self
		assertVerdictOf: (MMCCoverageComparison
				 betweenFiles: (MMCModelFiles on: modelA)
				 and: nil)
		reason: #nilModel
		sides: #B
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testBetweenFilesWithTwoNilsIsIncomparableOnBothSides [

	self
		assertVerdictOf: (MMCCoverageComparison betweenFiles: nil and: nil)
		reason: #nilModel
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testBothModelsWithoutAnyFileAreIncomparableOnBothSides [

	self
		assertVerdictOf: self comparison
		reason: #noFileInModel
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testBothModelsWithoutRootFolderAreIncomparableOnBothSides [

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: self modelWithoutRootFolder
				 and: self modelWithoutRootFolder)
		reason: #missingRootFolder
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testDifferentRootFoldersAreIncomparableOnBothSides [

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: modelA
				 and: (self newModelOn: self otherExistingFolder))
		reason: #differentRootFolders
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testDifferentRootFoldersComeBeforeNoFileInModel [
	"Neither model has a file."

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: modelA
				 and: (self newModelOn: self otherExistingFolder))
		reason: #differentRootFolders
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testDifferentRootFoldersDetailsHoldBothPaths [

	| comparison |
	comparison := MMCCoverageComparison
		              between: modelA
		              and: (self newModelOn: self otherExistingFolder).
	self
		assert: (comparison verdict details at: #pathA)
		equals: (self canonicalPathOf: folder).
	self
		assert: (comparison verdict details at: #pathB)
		equals: (self canonicalPathOf: self otherExistingFolder)
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testDifferentRootFoldersMessageHoldsBothPaths [

	| message |
	message := (MMCCoverageComparison
		            between: modelA
		            and: (self newModelOn: self otherExistingFolder))
		           verdict message.
	self assert:
		(message includesSubstring: (self canonicalPathOf: folder)).
	self assert: (message includesSubstring:
			 (self canonicalPathOf: self otherExistingFolder))
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testEmptyStringRootFolderIsMissing [

	modelA attributeAt: #rootFolder put: ''.
	self
		assertVerdictOf: self comparison
		reason: #missingRootFolder
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonAnswersAnEmptyFullSummary [

	self
		assert:
		(MMCCoverageComparison between: nil and: nil) fullSummary fileCount
		equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonAnswersAnEmptySummary [

	| summary |
	summary := (MMCCoverageComparison between: nil and: nil) summary.
	self assert: summary fileCount equals: 0.
	self assert: summary size equals: 0.
	self assert: summary jaccard isNil
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonAnswersNilForAnyFile [

	self assert:
		((MMCCoverageComparison between: nil and: nil) fileComparisonFor:
			 'a.txt') isNil
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonHasNoCommonFile [

	self assert: (MMCCoverageComparison
			 between: modelA
			 and: (self newModelOn: self otherExistingFolder)) commonFileNames
			isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonHasNoComputedFileComparison [

	(MMCCoverageComparison between: nil and: nil) computeAll.
	self assert:
		(MMCCoverageComparison between: nil and: nil)
			computedFileComparisons isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonHasNoRanking [

	self assert:
		(MMCCoverageComparison between: nil and: nil) rankedByDivergence
			isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonIsComplete [

	self assert: (MMCCoverageComparison between: nil and: nil) isComplete.
	self assert: self comparison isComplete
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testIncomparableComparisonPrintsItsVerdict [

	self assert:
		((MMCCoverageComparison between: nil and: nil) printString
			 includesSubstring: 'nilModel')
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testInvalidateOfAnIncomparableComparisonDoesNotFail [

	(MMCCoverageComparison between: nil and: nil) invalidate.
	(MMCCoverageComparison between: modelA and: modelB) invalidate
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testLabelsOfNilModelsAreNil [

	| comparison |
	comparison := MMCCoverageComparison between: nil and: nil.
	self assert: comparison labelA equals: 'nil'.
	self assert: comparison labelB equals: 'nil'.
	self assert: comparison modelA isNil.
	self assert: comparison modelB isNil
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testMissingRootFolderComesBeforeRootFolderNotFound [
	"A has no root folder, B a missing one."

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: self modelWithoutRootFolder
				 and: (self modelRootedInMissingFolder: 'gone'))
		reason: #missingRootFolder
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testMissingRootFolderMessageNamesTheSide [

	self assert: ((MMCCoverageComparison
			  between: modelA
			  and: self modelWithoutRootFolder) verdict message
			 includesSubstring: 'B')
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testModelAWithoutRootFolderIsIncomparableOnSideA [

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: self modelWithoutRootFolder
				 and: modelB)
		reason: #missingRootFolder
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testModelBWithoutAnyFileIsIncomparableOnSideB [

	self cover: { (1 -> 2) } on: 'a.txt' in: modelA.
	self
		assertVerdictOf: self comparison
		reason: #noFileInModel
		sides: #B
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testModelBWithoutRootFolderIsIncomparableOnSideB [

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: modelA
				 and: self modelWithoutRootFolder)
		reason: #missingRootFolder
		sides: #B
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testModelWithoutAnyFileIsIncomparableOnItsSide [
	"Model B has a file, model A none."

	self cover: { (1 -> 2) } on: 'a.txt' in: modelB.
	self
		assertVerdictOf: self comparison
		reason: #noFileInModel
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testModelWithoutRootFolderHasNoRootFolderAccessor [

	| comparison |
	comparison := MMCCoverageComparison
		              between: self modelWithoutRootFolder
		              and: modelB.
	self assert: comparison rootFolderA isNil.
	self
		assert: comparison rootFolderB
		equals: (self canonicalPathOf: folder)
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testModelsWithoutCommonFileAreIncomparable [

	self cover: { (1 -> 2) } on: 'a.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'b.txt' in: modelB.
	self
		assertVerdictOf: self comparison
		reason: #noCommonFile
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNilModelAIsIncomparableOnSideA [

	self
		assertVerdictOf: (MMCCoverageComparison between: nil and: modelB)
		reason: #nilModel
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNilModelBIsIncomparableOnSideB [

	self
		assertVerdictOf: (MMCCoverageComparison between: modelA and: nil)
		reason: #nilModel
		sides: #B
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNilModelComesBeforeMissingRootFolder [
	"A is nil and B has no root folder: nil model, side A only."

	self
		assertVerdictOf:
		(MMCCoverageComparison between: nil and: self modelWithoutRootFolder)
		reason: #nilModel
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNilModelMessageNamesTheSide [

	self assert:
		((MMCCoverageComparison between: nil and: modelB) verdict message
			 includesSubstring: 'A')
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNoCommonFileStillListsTheFilesOfEachSide [

	| comparison |
	self cover: { (1 -> 2) } on: 'a.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'b.txt' in: modelB.
	comparison := self comparison.
	self assert: comparison fileNamesOnlyInA equals: #( 'a.txt' ).
	self assert: comparison fileNamesOnlyInB equals: #( 'b.txt' ).
	self assert: comparison commonFileNames isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNoFileInModelComesBeforeNoCommonFile [
	"A has a file and B none: no file in model B, not no common file."

	self cover: { (1 -> 2) } on: 'a.txt' in: modelA.
	self
		assertVerdictOf: self comparison
		reason: #noFileInModel
		sides: #B
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testNoFileVerdictHasModelFiles [

	| comparison |
	comparison := self comparison.
	self assert: comparison filesA notNil.
	self assert: comparison filesB notNil
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderGivenAsStringEqualsTheSameFileReference [

	self addCommonFile.
	modelA attributeAt: #rootFolder put: folder pathString.
	self assert: self comparison isComparable
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderGivenAsStringOnBothSidesIsComparable [

	self addCommonFile.
	modelA attributeAt: #rootFolder put: folder pathString.
	modelB attributeAt: #rootFolder put: folder pathString.
	self assert: self comparison isComparable
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderNotFoundComesBeforeDifferentRootFolders [
	"A is missing on disk and differs from B: not found wins."

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: (self modelRootedInMissingFolder: 'gone')
				 and: (self newModelOn: self otherExistingFolder))
		reason: #rootFolderNotFound
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderNotFoundDetailsHoldTheCanonicalPaths [

	| comparison |
	comparison := MMCCoverageComparison
		              between: (self modelRootedInMissingFolder: 'goneA')
		              and: modelB.
	self
		assert: (comparison verdict details at: #pathA)
		equals: (self canonicalPathOf: folder / 'goneA').
	self
		assert: (comparison verdict details at: #pathB)
		equals: (self canonicalPathOf: folder)
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderNotFoundMessageHoldsTheMissingPath [

	| comparison |
	comparison := MMCCoverageComparison
		              between: (self modelRootedInMissingFolder: 'goneA')
		              and: modelB.
	self assert: (comparison verdict message includesSubstring:
			 (self canonicalPathOf: folder / 'goneA'))
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderNotFoundOnBothSides [
	"The same missing folder on both sides."

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: (self modelRootedInMissingFolder: 'gone')
				 and: (self modelRootedInMissingFolder: 'gone'))
		reason: #rootFolderNotFound
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderNotFoundOnSideA [

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: (self modelRootedInMissingFolder: 'gone')
				 and: modelB)
		reason: #rootFolderNotFound
		sides: #A
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderNotFoundOnSideB [

	self
		assertVerdictOf: (MMCCoverageComparison
				 between: modelA
				 and: (self modelRootedInMissingFolder: 'gone'))
		reason: #rootFolderNotFound
		sides: #B
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderWithDotDotIsCanonicalizedAndEqualToTheOther [

	self addCommonFile.
	(folder / 'sub') ensureCreateDirectory.
	modelA attributeAt: #rootFolder put: folder pathString , '/sub/..'.
	self assert: self comparison isComparable
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFolderWithTrailingSeparatorEqualsTheOther [

	self addCommonFile.
	modelA attributeAt: #rootFolder put: folder pathString , '/'.
	self assert: self comparison isComparable
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testRootFoldersAreExposedAsCanonicalPaths [

	| comparison |
	self addCommonFile.
	(folder / 'sub') ensureCreateDirectory.
	modelA attributeAt: #rootFolder put: folder pathString , '/sub/..'.
	comparison := self comparison.
	self
		assert: comparison rootFolderA
		equals: (self canonicalPathOf: folder).
	self
		assert: comparison rootFolderB
		equals: (self canonicalPathOf: folder)
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testSameRootFolderAndACommonFileIsComparable [

	| comparison |
	self addCommonFile.
	comparison := self comparison.
	self assert: comparison isComparable.
	self assert: comparison verdict isComparable.
	self assert: comparison incomparableReason isNil
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testTwoNilModelsAreIncomparableOnBothSides [

	self
		assertVerdictOf: (MMCCoverageComparison between: nil and: nil)
		reason: #nilModel
		sides: #both
]

{ #category : 'tests' }
MMCCoverageComparisonVerdictTest >> testVerdictBeforeInventoryHasNoModelFiles [
	"The root folder verdicts are decided before the inventories are built."

	| comparison |
	comparison := MMCCoverageComparison
		              between: modelA
		              and: (self newModelOn: self otherExistingFolder).
	self assert: comparison filesA isNil.
	self assert: comparison filesB isNil
]
