"
Tests of the warnings of MMCCoverageComparison, static and derived.
"
Class {
	#name : 'MMCCoverageComparisonWarningsTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> addCommonFile [

	self
		addFile: 'a.txt'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (2 -> 4) }
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> addExternalFileInBothModels [

	self useRootSubfolder.
	self writeText: 'abcdef' to: 'outside/ext.txt'.
	self cover: { (1 -> 3) } on: self externalFilePath in: modelA.
	self cover: { (1 -> 3) } on: self externalFilePath in: modelB
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> comparisonWhoseFileVanishedAfterTheReadingOfA [

	| filesA |
	self addCommonFile.
	filesA := self preloadedFilesOf: modelA.
	(folder / 'a.txt') ensureDelete.
	^ MMCCoverageComparison
		  betweenFiles: filesA
		  and: (MMCModelFiles on: modelB)
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> comparisonWhoseFileVanishedAfterTheReadingOfB [
	"a.txt is read on side B, then deleted before side A reads it: unreadable in A only."

	| filesB |
	self addCommonFile.
	filesB := self preloadedFilesOf: modelB.
	(folder / 'a.txt') ensureDelete.
	^ MMCCoverageComparison
		  betweenFiles: (MMCModelFiles on: modelA)
		  and: filesB
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> comparisonWhoseTextChangedAfterTheReadingOfA [
	"a.txt is read on side A, then rewritten with another text of the same size before side B reads it."

	| filesA |
	self addCommonFile.
	filesA := self preloadedFilesOf: modelA.
	self writeText: 'abcdeg' to: 'a.txt'.
	^ MMCCoverageComparison
		  betweenFiles: filesA
		  and: (MMCModelFiles on: modelB)
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> externalFilePath [

	^ (folder / 'outside' / 'ext.txt') pathString
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> preloadedFilesOf: aModel [
	"MMCModelFiles with the coverage of every file already computed (and cached)."

	| files |
	files := MMCModelFiles on: aModel.
	files computeAll.
	^ files
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testBothUnreadableSidesGiveTwoWarnings [

	| comparison |
	self addCommonFile.
	(folder / 'a.txt') ensureDelete.
	comparison := self comparison.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert: (comparison fileComparisonFor: 'a.txt') state
		equals: #unreadableBoth.
	self
		assert: (self warningsOf: comparison kind: #unreadableInA) size
		equals: 1.
	self
		assert: (self warningsOf: comparison kind: #unreadableInB) size
		equals: 1
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testComparingAModelWithItselfWarnsSameModel [

	| warnings |
	self addCommonFile.
	warnings := self
		            warningsOf:
		            (MMCCoverageComparison between: modelA and: modelA)
		            kind: #sameModel.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #both.
	self assert: warnings first file isNil
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testComparisonOfTheSameFilesHasNoWarning [

	self addCommonFile.
	self assert: self comparison warnings isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testCreationWarningsComeBeforeTheFileWarnings [

	| kinds comparison |
	self addCommonFile.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelB.
	comparison := self comparison.
	comparison computeAll.
	kinds := comparison warnings collect: #kind.
	self
		assert: kinds asArray
		equals: #( fileOnlyInA outOfBoundsAnchors )
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testEachFileOnlyInOneModelHasItsOwnWarning [

	self addCommonFile.
	self cover: { (1 -> 1) } on: 'x1.txt' in: modelA.
	self cover: { (1 -> 1) } on: 'x2.txt' in: modelA.
	self
		assert: (self warningsOf: self comparison kind: #fileOnlyInA) size
		equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileInsideTheRootFolderIsNotReportedAsExternal [

	self addCommonFile.
	self assert:
		(self warningsOf: self comparison kind: #externalFile) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileOnlyInAIsNotReportedOnSideB [

	self addCommonFile.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self assert:
		(self warningsOf: self comparison kind: #fileOnlyInB) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileOnlyInAIsReported [

	| warnings |
	self addCommonFile.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	warnings := self warningsOf: self comparison kind: #fileOnlyInA.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #A.
	self assert: warnings first file equals: 'onlyA.txt'.
	self assert: warnings first message notEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileOnlyInBIsReported [

	| warnings |
	self addCommonFile.
	self cover: { (1 -> 1) } on: 'onlyB.txt' in: modelB.
	warnings := self warningsOf: self comparison kind: #fileOnlyInB.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #B.
	self assert: warnings first file equals: 'onlyB.txt'
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileOutsideTheRootFolderIsAbsoluteAndCommon [

	| comparison |
	self addExternalFileInBothModels.
	comparison := self comparison.
	self assert: comparison commonFileNames size equals: 1.
	self assert:
		comparison commonFileNames first asFileReference isAbsolute.
	self assert:
		(comparison fileComparisonFor: comparison commonFileNames first)
			isComparable
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileOutsideTheRootFolderIsReportedOnBothSides [

	| warnings |
	self addExternalFileInBothModels.
	warnings := self warningsOf: self comparison kind: #externalFile.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #both.
	self
		assert: warnings first file
		equals:
		self externalFilePath asFileReference canonicalize pathString
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testFileWhoseTextsDifferHasTheStateTextsDiffer [

	| comparison |
	comparison := self comparisonWhoseTextChangedAfterTheReadingOfA.
	self
		assert: (comparison fileComparisonFor: 'a.txt') state
		equals: #textsDiffer
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testInvalidateDropsTheFileWarningsButKeepsTheCreationOnes [

	| comparison |
	self addCommonFile.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelB.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison warnings size equals: 2.
	comparison invalidate.
	self assert: comparison warnings size equals: 1.
	self assert: comparison warnings first kind equals: #fileOnlyInA
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testNilModelsHaveNoWarning [

	self assert:
		(MMCCoverageComparison between: nil and: nil) warnings isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testOutOfBoundsAnchorsOfSideAAreReportedWithTheirCount [

	| comparison warnings |
	self addCommonFile.
	self
		cover: {
				(100 -> 101).
				(200 -> 201) }
		on: 'a.txt'
		in: modelA.
	comparison := self comparison.
	comparison fileComparisonFor: 'a.txt'.
	warnings := self warningsOf: comparison kind: #outOfBoundsAnchors.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #A.
	self assert: warnings first file equals: 'a.txt'.
	self assert: (warnings first message includesSubstring: '2')
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testOutOfBoundsAnchorsOfSideBAreReported [

	| comparison warnings |
	self addCommonFile.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelB.
	comparison := self comparison.
	comparison fileComparisonFor: 'a.txt'.
	warnings := self warningsOf: comparison kind: #outOfBoundsAnchors.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #B
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testOutOfBoundsAnchorsOnBothSidesGiveTwoWarnings [

	| comparison |
	self addCommonFile.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelA.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelB.
	comparison := self comparison.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert:
			((self warningsOf: comparison kind: #outOfBoundsAnchors) collect:
				 #side) asSet
		equals: #( A B ) asSet
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testOutOfBoundsWarningAppearsOnceTheFileIsComputed [

	| comparison |
	self addCommonFile.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelA.
	comparison := self comparison.
	self assert:
		(self warningsOf: comparison kind: #outOfBoundsAnchors) isEmpty.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert: (self warningsOf: comparison kind: #outOfBoundsAnchors) size
		equals: 1
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testSameModelWarningIsKeptWhenTheVerdictIsIncomparable [
	"The same model without root folder: missingRootFolder, and the warning is still there."

	| model comparison |
	model := FamixJavaModel new.
	comparison := MMCCoverageComparison between: model and: model.
	self assert: comparison incomparableReason equals: #missingRootFolder.
	self
		assert: (self warningsOf: comparison kind: #sameModel) size
		equals: 1
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testTextsDifferWarningAppearsOnceTheFileIsComputed [

	| comparison warnings |
	comparison := self comparisonWhoseTextChangedAfterTheReadingOfA.
	self assert: (self warningsOf: comparison kind: #textsDiffer) isEmpty.
	comparison fileComparisonFor: 'a.txt'.
	warnings := self warningsOf: comparison kind: #textsDiffer.
	self assert: warnings size equals: 1.
	self assert: warnings first side equals: #both.
	self assert: warnings first file equals: 'a.txt'
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testTwoDistinctModelsDoNotWarnSameModel [

	self addCommonFile.
	self assert:
		(self warningsOf: self comparison kind: #sameModel) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testUnreadableFileGivesNoOutOfBoundsWarning [

	| comparison |
	self addCommonFile.
	(folder / 'a.txt') ensureDelete.
	self cover: { (500 -> 600) } on: 'a.txt' in: modelA.
	comparison := self comparison.
	comparison computeAll.
	self assert:
		(self warningsOf: comparison kind: #outOfBoundsAnchors) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testUnreadableInAWarningWhenOnlySideAIsUnreadable [

	| comparison |
	comparison := self comparisonWhoseFileVanishedAfterTheReadingOfB.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert: (comparison fileComparisonFor: 'a.txt') state
		equals: #unreadableA.
	self
		assert: (self warningsOf: comparison kind: #unreadableInA) size
		equals: 1.
	self
		assert:
		(self warningsOf: comparison kind: #unreadableInA) first side
		equals: #A.
	self
		assert:
		(self warningsOf: comparison kind: #unreadableInA) first file
		equals: 'a.txt'.
	self assert:
		(self warningsOf: comparison kind: #unreadableInB) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testUnreadableInBWarningWhenOnlySideBIsUnreadable [

	| comparison |
	comparison := self comparisonWhoseFileVanishedAfterTheReadingOfA.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert: (comparison fileComparisonFor: 'a.txt') state
		equals: #unreadableB.
	self
		assert: (self warningsOf: comparison kind: #unreadableInB) size
		equals: 1.
	self
		assert:
		(self warningsOf: comparison kind: #unreadableInB) first side
		equals: #B.
	self assert:
		(self warningsOf: comparison kind: #unreadableInA) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testWarningsAnsweredAreACopy [

	| comparison |
	self addCommonFile.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	comparison := self comparison.
	comparison warnings removeAll.
	self assert: comparison warnings size equals: 1
]

{ #category : 'tests' }
MMCCoverageComparisonWarningsTest >> testWarningsAreDerivedAtEachCall [
	"Asking twice does not accumulate the warnings of the computed files."

	| comparison |
	self addCommonFile.
	self cover: { (100 -> 101) } on: 'a.txt' in: modelA.
	comparison := self comparison.
	comparison computeAll.
	self
		assert: comparison warnings size
		equals: comparison warnings size.
	self assert: comparison warnings size equals: 1
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> useRootSubfolder [
	"Roots both models in the root sub folder of the fixture folder, so that the outside sub folder is outside the root folder."

	(folder / 'root') ensureCreateDirectory.
	(folder / 'outside') ensureCreateDirectory.
	modelA rootFolder: (folder / 'root') asFileReference.
	modelB rootFolder: (folder / 'root') asFileReference
]

{ #category : 'helpers' }
MMCCoverageComparisonWarningsTest >> warningsOf: aComparison kind: aKind [

	^ aComparison warnings select: [ :each | each kind = aKind ]
]
