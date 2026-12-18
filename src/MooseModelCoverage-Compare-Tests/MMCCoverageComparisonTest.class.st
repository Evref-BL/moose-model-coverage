"
Tests of MMCCoverageComparison on comparable models: laziness, cache, invalidate, summaries, ranking and betweenFiles:and:.
"
Class {
	#name : 'MMCCoverageComparisonTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCCoverageComparisonTest >> addCountingFile [
	"a.txt, abcdef, with anchors counting the reads of the text of the file."

	self writeText: 'abcdef' to: 'a.txt'.
	self
		classOn: 'a.txt'
		from: 1
		to: 3
		in: modelA
		anchorClass: MMCCountingIndexedFileAnchorStub.
	self
		classOn: 'a.txt'
		from: 2
		to: 4
		in: modelB
		anchorClass: MMCCountingIndexedFileAnchorStub.
	MMCCountingIndexedFileAnchorStub resetCompleteTextCalls
]

{ #category : 'helpers' }
MMCCoverageComparisonTest >> addHandAndSameFiles [
	"src/Hand.txt is the hand computed 15 characters case, src/Same.txt is covered identically."

	self
		addFile: 'src/Hand.txt'
		text: self handText
		coveredA: { (1 -> 7) }
		coveredB: { (5 -> 11) }.
	self
		addFile: 'src/Same.txt'
		text: 'abcd'
		coveredA: { (1 -> 4) }
		coveredB: { (1 -> 4) }
]

{ #category : 'helpers' }
MMCCoverageComparisonTest >> addRankingFiles [
	"Divergence sizes (significant): zz 6, tall 3, rel 2 (relative divergence 1.0), aa Bb and cc 2 (0.5), same 0. An anchor out of the text keeps a file in the inventory of a model that covers nothing of it."

	self
		addFile: 'cc.txt'
		text: 'abcdefghij'
		coveredA: { (1 -> 4) }
		coveredB: { (1 -> 2) }.
	self
		addFile: 'aa.txt'
		text: 'abcdefghij'
		coveredA: { (1 -> 4) }
		coveredB: { (1 -> 2) }.
	self
		addFile: 'Bb.txt'
		text: 'abcdefghij'
		coveredA: { (1 -> 4) }
		coveredB: { (1 -> 2) }.
	self
		addFile: 'zz.txt'
		text: 'abcdefghij'
		coveredA: { (1 -> 6) }
		coveredB: { (1000 -> 1001) }.
	self
		addFile: 'tall.txt'
		text: 'abcdefghijkl'
		coveredA: { (1 -> 6) }
		coveredB: { (1 -> 3) }.
	self
		addFile: 'rel.txt'
		text: 'abcdefghij'
		coveredA: { (1 -> 2) }
		coveredB: { (1000 -> 1001) }.
	self
		addFile: 'same.txt'
		text: 'abcdefghij'
		coveredA: { (1 -> 4) }
		coveredB: { (1 -> 4) }
]

{ #category : 'helpers' }
MMCCoverageComparisonTest >> firstFileOf: aModelFiles [

	^ aModelFiles files first
]

{ #category : 'helpers' }
MMCCoverageComparisonTest >> fullyComputedComparison [
	| comparison |
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'helpers' }
MMCCoverageComparisonTest >> hideClassTypeInTheColorSchemeRegistry [

	(MMCColorSchemeRegistry for: modelA) hideType: 'Class'.
	(MMCColorSchemeRegistry for: modelB) hideType: 'Class'
]

{ #category : 'helpers' }
MMCCoverageComparisonTest >> rankedNamesOf: aComparison [

	^ aComparison rankedByDivergence collect: #relativeName
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenCreatesModelFilesOfBothSides [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	self assert: comparison filesA class equals: MMCModelFiles.
	self assert: comparison filesB class equals: MMCModelFiles.
	self deny: comparison filesA == comparison filesB
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesAndBetweenModelsGiveTheSameResult [

	| viaModels viaFiles |
	self addHandAndSameFiles.
	viaModels := self comparison fullSummary.
	viaFiles := (MMCCoverageComparison
		             betweenFiles: (MMCModelFiles on: modelA)
		             and: (MMCModelFiles on: modelB)) fullSummary.
	self assert: viaFiles size equals: viaModels size.
	self assert: viaFiles bothSize equals: viaModels bothSize.
	self
		assert: viaFiles significantOnlyASize
		equals: viaModels significantOnlyASize
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesOfTwoDifferentRootFoldersIsIncomparable [

	| comparison |
	self addHandAndSameFiles.
	comparison := MMCCoverageComparison
		              betweenFiles: (MMCModelFiles on: modelA)
		              and: (MMCModelFiles on:
				               (self newModelOn:
					                (folder / 'other') ensureCreateDirectory)).
	self
		assert: comparison incomparableReason
		equals: #differentRootFolders
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesReusesModelFilesWithoutHiddenTypes [

	| filesA filesB comparison |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	self assert: comparison filesA identicalTo: filesA.
	self assert: comparison filesB identicalTo: filesB.
	self assert: comparison modelA identicalTo: modelA.
	self assert: comparison modelB identicalTo: modelB
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesUsesTheCoveragesAlreadyComputedByTheCaller [

	| filesA filesB comparison file |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	file := self firstFileOf: filesA.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	self
		assert: (comparison fileComparisonFor: 'src/Hand.txt') coverageA
		identicalTo: (filesA coverageFor: file)
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesWithHiddenTypesBuildsNewModelFiles [

	| filesA filesB comparison |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	filesA hiddenTypeNames: #( 'Class' ) asSet.
	filesB hiddenTypeNames: #( 'Class' ) asSet.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	self deny: comparison filesA == filesA.
	self deny: comparison filesB == filesB.
	self assert: comparison filesA hiddenTypeNames isEmpty.
	self assert: comparison filesB hiddenTypeNames isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesWithHiddenTypesDoesNotInvalidateTheCallerCoverages [

	| filesA filesB comparison file |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	filesA hiddenTypeNames: #( 'Class' ) asSet.
	filesB hiddenTypeNames: #( 'Class' ) asSet.
	file := self firstFileOf: filesA.
	filesA coverageFor: file.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	comparison computeAll.
	comparison invalidate.
	self assert: (filesA summaryFor: file) notNil
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesWithHiddenTypesDoesNotModifyTheCallerModelFiles [

	| filesA filesB comparison |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	filesA hiddenTypeNames: #( 'Class' ) asSet.
	filesB hiddenTypeNames: #( 'Class' ) asSet.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	comparison computeAll.
	comparison invalidate.
	self assert: filesA hiddenTypeNames equals: #( 'Class' ) asSet.
	self assert: filesB hiddenTypeNames equals: #( 'Class' ) asSet
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesWithHiddenTypesIgnoresThemInTheComparison [
	"The caller hides Class so its own coverage is empty, the comparison does not."

	| filesA filesB comparison |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	filesA hiddenTypeNames: #( 'Class' ) asSet.
	filesB hiddenTypeNames: #( 'Class' ) asSet.
	self
		assert:
		(filesA coverageFor: (self firstFileOf: filesA)) coveredSet size
		equals: 0.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	self
		assert: (comparison fileComparisonFor: 'src/Hand.txt') bothSize
		equals: 3
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testBetweenFilesWithHiddenTypesOnOneSideOnlyBuildsOneNewModelFiles [

	| filesA filesB comparison |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	filesA hiddenTypeNames: #( 'Class' ) asSet.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	self deny: comparison filesA == filesA.
	self assert: comparison filesB identicalTo: filesB
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testCommonFileNamesAreACopy [
	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison commonFileNames at: 1 put: 'x'.
	self assert: comparison commonFileNames first equals: 'src/Hand.txt'
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testCommonFileNamesAreRelativeAndSorted [

	self addHandAndSameFiles.
	self
		assert: self comparison commonFileNames
		equals: #( 'src/Hand.txt' 'src/Same.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComparingAModelWithItselfWarnsAndFindsNoDifference [

	| comparison file |
	self cover: { (1 -> 7) } on: 'a.txt' in: modelA.
	self writeText: self handText to: 'a.txt'.
	comparison := MMCCoverageComparison between: modelA and: modelA.
	self assert: comparison isComparable.
	self assert:
		(comparison warnings anySatisfy: [ :each | each kind = #sameModel ]).
	file := comparison fileComparisonFor: 'a.txt'.
	self assert: file jaccard equals: 1.0.
	self assert: file divergence equals: 0.0.
	self assert: file divergenceSize equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComparisonIgnoresTheHiddenTypesOfTheColorSchemeRegistry [
	"Even when the registry hides the class type of both models, the coverage of the comparison hides nothing."

	| file |
	self addHandAndSameFiles.
	self hideClassTypeInTheColorSchemeRegistry.
	self assert: (MMCModelFiles on: modelA) hiddenTypeNames notEmpty.
	file := self comparison fileComparisonFor: 'src/Hand.txt'.
	self assert: file bothSize equals: 3.
	self assert: file onlyASize equals: 4.
	self assert: file onlyBSize equals: 4.
	self assert: (file jaccardRaw closeTo: 3 / 11.0)
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComparisonIsNotCompleteBeforeComputingEveryFile [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	self deny: comparison isComplete.
	comparison fileComparisonFor: 'src/Same.txt'.
	self deny: comparison isComplete
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComparisonModelFilesHideNoType [

	| comparison |
	self addHandAndSameFiles.
	self hideClassTypeInTheColorSchemeRegistry.
	comparison := self comparison.
	self assert: comparison filesA hiddenTypeNames isEmpty.
	self assert: comparison filesB hiddenTypeNames isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComputeAllMakesTheComparisonComplete [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison isComplete.
	self assert: comparison computedFileComparisons size equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComputeAllTwiceKeepsTheSameFileComparisons [

	| comparison first |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison computeAll.
	first := comparison computedFileComparisons.
	comparison computeAll.
	self assert: comparison computedFileComparisons size equals: 2.
	self
		assert: comparison computedFileComparisons first
		identicalTo: first first
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testComputedFileComparisonsFollowTheCommonFileOrder [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison fileComparisonFor: 'src/Same.txt'.
	comparison fileComparisonFor: 'src/Hand.txt'.
	self
		assert: (comparison computedFileComparisons collect: #relativeName)
		equals: #( 'src/Hand.txt' 'src/Same.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testCreationReadsNoText [
	"Verdict, inventories, names and warnings are computed without reading any file text."

	| comparison |
	self addCountingFile.
	comparison := self comparison.
	comparison commonFileNames.
	comparison warnings.
	comparison summary.
	self assert: comparison isComparable.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonAfterInvalidateIsANewObjectWithTheSameValues [

	| comparison first second |
	self addHandAndSameFiles.
	comparison := self comparison.
	first := comparison fileComparisonFor: 'src/Hand.txt'.
	comparison invalidate.
	second := comparison fileComparisonFor: 'src/Hand.txt'.
	self deny: second == first.
	self assert: second bothSize equals: first bothSize.
	self assert: second jaccard equals: first jaccard
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonAfterInvalidateReadsTheTextsAgain [

	| comparison |
	self addCountingFile.
	comparison := self comparison.
	comparison fileComparisonFor: 'a.txt'.
	comparison invalidate.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 4
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonForAFileOnlyInOneModelIsNil [

	self addHandAndSameFiles.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self assert: (self comparison fileComparisonFor: 'onlyA.txt') isNil
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonForAnUnknownFileIsNil [

	self addHandAndSameFiles.
	self assert: (self comparison fileComparisonFor: 'nope.txt') isNil
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonForNilIsNil [

	self addHandAndSameFiles.
	self assert: (self comparison fileComparisonFor: nil) isNil
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonIsComputedOnDemandOnly [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	self assert: comparison computedFileComparisons isEmpty.
	comparison fileComparisonFor: 'src/Same.txt'.
	self assert: comparison computedFileComparisons size equals: 1.
	self
		assert: comparison computedFileComparisons first relativeName
		equals: 'src/Same.txt'
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileComparisonOfACommonFileHasItsValues [

	| file |
	self addHandAndSameFiles.
	file := self comparison fileComparisonFor: 'src/Hand.txt'.
	self assert: file relativeName equals: 'src/Hand.txt'.
	self assert: file state equals: #comparable.
	self assert: file size equals: 15.
	self assert: file bothSize equals: 3.
	self assert: file onlyASize equals: 4.
	self assert: file onlyBSize equals: 4.
	self assert: file neitherSize equals: 4.
	self assert: file significantSize equals: 12.
	self assert: (file jaccard closeTo: 1 / 3.0)
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileNamesDifferingOnlyByCaseAreDifferentFiles [
	"Foo.txt and foo.txt are not written on disk: they only name anchors."

	| comparison |
	self
		addFile: 'a.txt'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (1 -> 3) }.
	self cover: { (1 -> 1) } on: 'Foo.txt' in: modelA.
	self cover: { (1 -> 1) } on: 'foo.txt' in: modelB.
	comparison := self comparison.
	self assert: comparison commonFileNames equals: #( 'a.txt' ).
	self assert: comparison fileNamesOnlyInA equals: #( 'Foo.txt' ).
	self assert: comparison fileNamesOnlyInB equals: #( 'foo.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileNamesOnlyInAreACopy [
	| comparison |
	self addHandAndSameFiles.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	comparison := self comparison.
	comparison fileNamesOnlyInA at: 1 put: 'x'.
	self assert: comparison fileNamesOnlyInA first equals: 'onlyA.txt'
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFileNamesOnlyInEachSide [

	| comparison |
	self addHandAndSameFiles.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self cover: { (1 -> 1) } on: 'onlyB.txt' in: modelB.
	comparison := self comparison.
	self assert: comparison fileNamesOnlyInA equals: #( 'onlyA.txt' ).
	self assert: comparison fileNamesOnlyInB equals: #( 'onlyB.txt' ).
	self assert: comparison commonFileNames size equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFirstFileComparisonReadsTheTextOnceBySide [

	| comparison |
	self addCountingFile.
	comparison := self comparison.
	comparison fileComparisonFor: 'a.txt'.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFullSummaryComputesEveryFile [

	| comparison summary |
	self addHandAndSameFiles.
	comparison := self comparison.
	summary := comparison fullSummary.
	self assert: comparison isComplete.
	self assert: summary isComplete.
	self assert: summary fileCount equals: 2.
	self assert: summary size equals: 19
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFullSummaryExcludesAFileWhoseTextsDiffer [
	"The text of x.txt is changed on disk between the reading of the two sides: the file is excluded from the summary."

	| filesA comparison summary |
	self addHandAndSameFiles.
	self
		addFile: 'x.txt'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (1 -> 3) }.
	filesA := MMCModelFiles on: modelA.
	filesA coverageFor:
		(filesA files detect: [ :each | each basename = 'x.txt' ]).
	self writeText: 'abcdeg' to: 'x.txt'.
	comparison := MMCCoverageComparison
		              betweenFiles: filesA
		              and: (MMCModelFiles on: modelB).
	summary := comparison fullSummary.
	self assert: summary commonFileCount equals: 3.
	self assert: summary fileCount equals: 2.
	self assert: summary excludedFileCount equals: 1.
	self assert: summary size equals: 19.
	self assert: summary isComplete
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFullSummaryExcludesAnUnreadableFile [
	"Anchored in both models but absent from the disk."

	| summary |
	self addHandAndSameFiles.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelB.
	summary := self comparison fullSummary.
	self assert: summary commonFileCount equals: 3.
	self assert: summary fileCount equals: 2.
	self assert: summary excludedFileCount equals: 1
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testFullSummaryOfHandComputedCase [
	"Hand computed: both 7, onlyA 3, onlyB 3 over 16 significant characters (raw: 7, 4, 4 over 19); 1 file only in A and 1 only in B."

	| summary |
	self addHandAndSameFiles.
	self cover: { (1 -> 1) } on: 'onlyA.txt' in: modelA.
	self cover: { (1 -> 1) } on: 'onlyB.txt' in: modelB.
	summary := self comparison fullSummary.
	self assert: summary commonFileCount equals: 2.
	self assert: summary fileCount equals: 2.
	self assert: summary excludedFileCount equals: 0.
	self assert: summary filesOnlyA equals: 1.
	self assert: summary filesOnlyB equals: 1.
	self assert: summary divergentFileCount equals: 1.
	self assert: summary size equals: 19.
	self assert: summary significantSize equals: 16.
	self assert: summary bothSize equals: 7.
	self assert: summary onlyASize equals: 4.
	self assert: summary onlyBSize equals: 4.
	self assert: summary significantBothSize equals: 7.
	self assert: summary significantOnlyASize equals: 3.
	self assert: summary significantOnlyBSize equals: 3.
	self assert: (summary percentageA closeTo: 62.5).
	self assert: (summary delta closeTo: 0.0).
	self assert: (summary jaccard closeTo: 7 / 13.0).
	self assert: (summary divergence closeTo: 0.375)
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testHidingTypesAfterTheCreationDoesNotChangeTheComparison [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	self hideClassTypeInTheColorSchemeRegistry.
	self
		assert: (comparison fileComparisonFor: 'src/Hand.txt') bothSize
		equals: 3
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testInvalidateDropsTheComputedFileComparisons [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison computeAll.
	comparison invalidate.
	self assert: comparison computedFileComparisons isEmpty.
	self deny: comparison isComplete.
	self assert: comparison summary fileCount equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testInvalidateInvalidatesTheModelFiles [

	| comparison file |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison filesA globalSummary fileCount equals: 2.
	comparison invalidate.
	self assert: comparison filesA globalSummary fileCount equals: 0.
	self assert: comparison filesB globalSummary fileCount equals: 0.
	file := self firstFileOf: comparison filesA.
	self assert: (comparison filesA summaryFor: file) isNil
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testInvalidateInvalidatesTheModelFilesOfTheCaller [

	| filesA filesB comparison file |
	self addHandAndSameFiles.
	filesA := MMCModelFiles on: modelA.
	filesB := MMCModelFiles on: modelB.
	comparison := MMCCoverageComparison betweenFiles: filesA and: filesB.
	file := self firstFileOf: filesA.
	filesA coverageFor: file.
	self assert: (filesA summaryFor: file) notNil.
	comparison invalidate.
	self assert: (filesA summaryFor: file) isNil
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testInvalidateKeepsTheInventories [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	comparison invalidate.
	self
		assert: comparison commonFileNames
		equals: #( 'src/Hand.txt' 'src/Same.txt' ).
	self assert: comparison isComparable
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testInvalidateSeesAFileChangedOnDisk [
	"The comparison computed again reads the new text."

	| comparison |
	self
		addFile: 'a.txt'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (1 -> 3) }.
	comparison := self comparison.
	self assert: (comparison fileComparisonFor: 'a.txt') size equals: 6.
	self writeText: 'abcdefgh' to: 'a.txt'.
	comparison invalidate.
	self assert: (comparison fileComparisonFor: 'a.txt') size equals: 8
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testLabelsAreTheNamesOfTheModels [

	| comparison |
	self addHandAndSameFiles.
	modelA name: 'first'.
	modelB name: 'second'.
	comparison := self comparison.
	self assert: comparison labelA equals: 'first'.
	self assert: comparison labelB equals: 'second'
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testModelsAreKept [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	self assert: comparison modelA identicalTo: modelA.
	self assert: comparison modelB identicalTo: modelB
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceBiggerDivergenceSizeComesFirstWhateverTheRelativeDivergence [
	"tall has a divergence of 3 characters but a relative divergence of 0.5, rel only 2 but 1.0."

	| names |
	self addRankingFiles.
	names := self rankedNamesOf: self fullyComputedComparison.
	self assert: (names indexOf: 'tall.txt') < (names indexOf: 'rel.txt')
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceBreaksFullTiesWithTheLowercaseName [
	"Bb.txt sorts between aa.txt and cc.txt although an uppercase B sorts before a lowercase a."

	| names |
	self addRankingFiles.
	names := self rankedNamesOf: self fullyComputedComparison.
	self assert: (names indexOf: 'aa.txt') < (names indexOf: 'Bb.txt').
	self assert: (names indexOf: 'Bb.txt') < (names indexOf: 'cc.txt')
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceBreaksSizeTiesWithRelativeDivergence [

	| names |
	self addRankingFiles.
	names := self rankedNamesOf: self fullyComputedComparison.
	self assert: (names indexOf: 'rel.txt') < (names indexOf: 'aa.txt')
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceIsEmptyBeforeAnyComputation [

	self addRankingFiles.
	self assert: self comparison rankedByDivergence isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceOnlyHoldsTheComputedFiles [

	| comparison |
	self addRankingFiles.
	comparison := self comparison.
	comparison fileComparisonFor: 'zz.txt'.
	comparison fileComparisonFor: 'cc.txt'.
	self
		assert: (self rankedNamesOf: comparison)
		equals: #( 'zz.txt' 'cc.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceOrdersBySignificantDivergenceSizeThenRelativeDivergenceThenLowercaseName [

	| comparison |
	self addRankingFiles.
	comparison := self comparison.
	comparison computeAll.
	self
		assert: (self rankedNamesOf: comparison)
		equals:
		#( 'zz.txt' 'tall.txt' 'rel.txt' 'aa.txt' 'Bb.txt' 'cc.txt' 'same.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testRankedByDivergenceSkipsFilesThatAreNotComparable [

	| comparison |
	self addHandAndSameFiles.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelB.
	comparison := self comparison.
	comparison computeAll.
	self assert: comparison computedFileComparisons size equals: 3.
	self
		assert: (self rankedNamesOf: comparison)
		equals: #( 'src/Hand.txt' 'src/Same.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testSecondFileComparisonRequestRereadsNothing [

	| comparison first |
	self addCountingFile.
	comparison := self comparison.
	first := comparison fileComparisonFor: 'a.txt'.
	self
		assert: (comparison fileComparisonFor: 'a.txt')
		identicalTo: first.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonTest >> testSummaryOnlyCountsTheComputedFiles [

	| comparison |
	self addHandAndSameFiles.
	comparison := self comparison.
	self assert: comparison summary fileCount equals: 0.
	self deny: comparison summary isComplete.
	comparison fileComparisonFor: 'src/Same.txt'.
	self assert: comparison summary fileCount equals: 1.
	self assert: comparison summary size equals: 4.
	self deny: comparison summary isComplete
]
