Class {
	#name : 'MMCCoverageComparisonFiltersTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCCoverageComparisonFiltersTest >> addCountingFile [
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
MMCCoverageComparisonFiltersTest >> addExtraFiles [

	self
		addTypedFile: 'ws.txt'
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
	self cover: { (1 -> 2) } on: 'a-gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'a-gone.txt' in: modelB.
	self cover: { (1 -> 2) } on: 'B-gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'B-gone.txt' in: modelB
]

{ #category : 'helpers' }
MMCCoverageComparisonFiltersTest >> askEverything: aComparison [
	"Every query of the phase B, on the comparison and on its computed files."

	aComparison typeComparisons.
	aComparison typeNamesOnlyInA.
	aComparison typeNamesOnlyInB.
	aComparison layerSummary.
	aComparison divergentComparisons.
	aComparison identicalComparisons.
	aComparison excludedComparisons.
	aComparison comparisonsInvolvingType: 'Class'.
	aComparison comparisonsWithState: #comparable.
	aComparison computedFileComparisons do: [ :each |
			each divergenceZones.
			each onlyAZones.
			each zoneAt: 2.
			each nextZoneAfter: 0.
			each previousZoneBefore: 9.
			each zonesInLines: 1 to: 2.
			each significantDivergenceZoneCount.
			each typeComparisons.
			each typeNames.
			each layerComparison ]
]

{ #category : 'helpers' }
MMCCoverageComparisonFiltersTest >> fullComparison [
	"Every file computed: f1, f2, f3 plus ws.txt (differs by a blank only) and the unreadable a-gone.txt and B-gone.txt (anchored, not on the disk)."

	| c |
	self addExtraFiles.
	c := self comparison.
	c computeAll.
	^ c
]

{ #category : 'helpers' }
MMCCoverageComparisonFiltersTest >> namesOf: aCollectionOfFileComparisons [

	^ aCollectionOfFileComparisons collect: [ :each | each relativeName ]
]

{ #category : 'running' }
MMCCoverageComparisonFiltersTest >> setUp [

	super setUp.
	self addTypedFiles
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testComparisonWithNoCommonFileHasNoFilter [
	"Model A and B anchor different files."

	| a b c |
	a := self newModelOn: folder.
	b := self newModelOn: folder.
	self writeText: 'abc' to: 'only-a.txt'.
	self writeText: 'abc' to: 'only-b.txt'.
	self cover: { (1 -> 2) } on: 'only-a.txt' in: a.
	self cover: { (1 -> 2) } on: 'only-b.txt' in: b.
	c := MMCCoverageComparison between: a and: b.
	c computeAll.
	self deny: c isComparable.
	self assert: c divergentComparisons isEmpty.
	self assert: c excludedComparisons isEmpty.
	self assert: c fullTypeComparisons isEmpty.
	self assert: c fullLayerSummary fileCount equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testComparisonsWithAStateNobodyHasAreEmpty [

	| c |
	c := self fullComparison.
	self assert: (c comparisonsWithState: #textsDiffer) isEmpty.
	self assert: (c comparisonsWithState: #unreadableA) isEmpty.
	self assert: (c comparisonsWithState: #unreadableB) isEmpty.
	self assert: (c comparisonsWithState: #nonsense) isEmpty.
	self assert: (c comparisonsWithState: nil) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testComparisonsWithStateComparable [

	self
		assert:
		(self namesOf:
			 (self fullComparison comparisonsWithState: #comparable))
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'ws.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testComparisonsWithStateComparableIsRankedByDivergence [

	| c |
	c := self fullComparison.
	self
		assert: (self namesOf: (c comparisonsWithState: #comparable))
		equals: (self namesOf: c rankedByDivergence)
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testComparisonsWithStateKeepEveryComputedFile [

	| c |
	c := self fullComparison.
	self
		assert: (c comparisonsWithState: #comparable) size
			+ (c comparisonsWithState: #unreadableBoth) size
		equals: c computedFileComparisons size
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testComparisonsWithStateUnreadableBoth [

	self
		assert: (self namesOf:
				 (self fullComparison comparisonsWithState: #unreadableBoth))
		equals: #( 'a-gone.txt' 'B-gone.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testDivergentAndIdenticalComparisonsPartitionTheComparableFiles [

	| c |
	c := self fullComparison.
	self
		assert:
		(self namesOf: c divergentComparisons , c identicalComparisons)
			sorted
		equals: (self namesOf: c comparableFileComparisons) sorted
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testDivergentComparisonsAreTheFilesWithASignificantDivergenceRanked [
	"f1 14, f2 5; ws.txt only differs by a blank."

	self
		assert: (self namesOf: self fullComparison divergentComparisons)
		equals: #( 'f1.txt' 'f2.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testDivergentThenIdenticalIsTheRankedOrder [

	| c |
	c := self fullComparison.
	self
		assert:
		(self namesOf: c divergentComparisons , c identicalComparisons)
		equals: (self namesOf: c rankedByDivergence)
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testExcludedComparisonsAreNotComparable [

	self fullComparison excludedComparisons do: [ :each |
		self deny: each isComparable ]
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testExcludedComparisonsAreTheFilesThatAreNotComparable [
	"Sorted by lowercase name: a-gone before B-gone."

	self
		assert: (self namesOf: self fullComparison excludedComparisons)
		equals: #( 'a-gone.txt' 'B-gone.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testExcludedComparisonsDoNotContainComparableFiles [

	self fullComparison excludedComparisons do: [ :each |
			self deny:
				(#( 'f1.txt' 'f2.txt' 'f3.txt' 'ws.txt' ) includes:
					 each relativeName) ]
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testExcludedComparisonsIncludeAFileWhoseTextsDiffer [
	"The text of x.txt changes on disk between the reading of the two sides."

	| filesA c |
	self
		addFile: 'x.txt'
		text: 'abcdef'
		coveredA: { (1 -> 3) }
		coveredB: { (1 -> 3) }.
	filesA := MMCModelFiles on: modelA.
	filesA coverageFor:
		(filesA files detect: [ :each | each basename = 'x.txt' ]).
	self writeText: 'abcdeg' to: 'x.txt'.
	c := MMCCoverageComparison
		     betweenFiles: filesA
		     and: (MMCModelFiles on: modelB).
	c computeAll.
	self
		assert: (self namesOf: c excludedComparisons)
		equals: #( 'x.txt' ).
	self
		assert: (self namesOf: (c comparisonsWithState: #textsDiffer))
		equals: #( 'x.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testFiltersAreEmptyBeforeAnyComputation [

	| c |
	c := self comparison.
	self assert: c divergentComparisons isEmpty.
	self assert: c identicalComparisons isEmpty.
	self assert: c excludedComparisons isEmpty.
	self assert: (c comparisonsWithState: #comparable) isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testFiltersComputeNothing [

	| c |
	c := self comparison.
	self askEverything: c.
	self assert: c computedFileComparisons isEmpty.
	self deny: c isComplete
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testFiltersOnlyHoldTheComputedFiles [

	| c |
	c := self comparison.
	c fileComparisonFor: 'f1.txt'.
	self
		assert: (self namesOf: c divergentComparisons)
		equals: #( 'f1.txt' ).
	self assert: c identicalComparisons isEmpty.
	self assert: c excludedComparisons isEmpty
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testIdenticalComparisonsAreRankedLikeRankedByDivergence [
	"Same significant size 0: relative divergence 0 for both, then lowercase name."

	self
		assert: (self namesOf: self fullComparison identicalComparisons)
		equals: #( 'f3.txt' 'ws.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testIdenticalComparisonsHaveNoSignificantDivergence [
	"f3 is identical; ws.txt differs by one blank only and counts as identical."

	self
		assert:
		(self namesOf: self fullComparison identicalComparisons) sorted
		equals: #( 'f3.txt' 'ws.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testIncomparableComparisonHasNoFilter [

	| other |
	other := folder / 'other'.
	other ensureCreateDirectory.
	{
		(MMCCoverageComparison between: nil and: modelB).
		(MMCCoverageComparison between: modelA and: (self newModelOn: other)) }
		do: [ :each |
				self assert: each divergentComparisons isEmpty.
				self assert: each identicalComparisons isEmpty.
				self assert: each excludedComparisons isEmpty.
				self assert: (each comparisonsWithState: #comparable) isEmpty.
				self assert: each rankedByDivergence isEmpty.
				self assert: (each comparisonsInvolvingType: 'Class') isEmpty ]
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testInvalidateDropsTheCachedZonesTypesAndLayers [
	"They live in the discarded file comparisons."

	| c first second |
	c := self fullComparison.
	first := c fileComparisonFor: 'f1.txt'.
	first divergenceZones.
	first typeComparisons.
	first layerComparison.
	c invalidate.
	second := c fileComparisonFor: 'f1.txt'.
	self deny: first identicalTo: second.
	self assert: (second instVarNamed: 'divergenceZones') isNil.
	self assert: (second instVarNamed: 'typeComparisonsByName') isNil.
	self assert: (second instVarNamed: 'layerComparison') isNil
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testInvalidateEmptiesEveryFilter [

	| c |
	c := self fullComparison.
	c invalidate.
	self assert: c divergentComparisons isEmpty.
	self assert: c identicalComparisons isEmpty.
	self assert: c excludedComparisons isEmpty.
	self assert: (c comparisonsWithState: #comparable) isEmpty.
	self assert: c typeComparisons isEmpty.
	self assert: c layerSummary fileCount equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testQueriesAfterTheFirstComputationDoNotReadTheTextAgain [
	"One read by side when the file comparison is computed; zones, types, layers and filters reuse the text of the file coverages."

	| c |
	self addCountingFile.
	c := self comparison.
	c fileComparisonFor: 'a.txt'.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 2.
	self askEverything: c.
	self askEverything: c.
	c fullTypeComparisons.
	c fullLayerSummary.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 2
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testQueriesBeforeAnyComputationReadNoText [

	self addCountingFile.
	self askEverything: self comparison.
	self
		assert: MMCCountingIndexedFileAnchorStub completeTextCalls
		equals: 0
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testRecomputationAfterInvalidateGivesNewObjectsWithTheSameValues [

	| c before after |
	c := self fullComparison.
	before := c divergentComparisons.
	c invalidate.
	c computeAll.
	after := c divergentComparisons.
	self assert: (self namesOf: after) equals: (self namesOf: before).
	before with: after do: [ :a :b |
			self deny: a identicalTo: b.
			self
				assert: a significantDivergenceSize
				equals: b significantDivergenceSize ]
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testRelativeDivergenceOfAnExcludedFileIsNil [

	self fullComparison excludedComparisons do: [ :each |
		self assert: each relativeDivergence isNil ]
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testSortedByDivergenceAfterANilRelativeDivergenceStillSortsByName [
	"B-gone.txt (nil relative divergence, counted as 0) sorts before f3.txt on the lowercase name."

	| c |
	c := self fullComparison.
	self
		assert: (self namesOf: (c sortedByDivergence: {
						  (c fileComparisonFor: 'f3.txt').
						  (c fileComparisonFor: 'B-gone.txt') }))
		equals: #( 'B-gone.txt' 'f3.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testSortedByDivergenceDoesNotRaiseOnAMixOfStates [

	| c |
	c := self fullComparison.
	self
		assert: (c sortedByDivergence: c computedFileComparisons) size
		equals: 6
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testSortedByDivergenceOrdersAnUnorderedCollectionLikeRankedByDivergence [

	| c files |
	c := self comparison.
	c computeAll.
	files := {
		         (c fileComparisonFor: 'f3.txt').
		         (c fileComparisonFor: 'f1.txt').
		         (c fileComparisonFor: 'f2.txt') }.
	self
		assert: (self namesOf: (c sortedByDivergence: files))
		equals: (self namesOf: c rankedByDivergence)
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testSortedByDivergencePutsTheBiggestSignificantDivergenceFirst [

	| c |
	c := self fullComparison.
	self
		assert:
		(c sortedByDivergence: c computedFileComparisons) first relativeName
		equals: 'f1.txt'
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testSortedByDivergenceTreatsANilRelativeDivergenceAsZero [
	"a-gone.txt (nil) and f3.txt (0.0) tie on every criterion but the name, whichever the input order."

	| c gone same |
	c := self fullComparison.
	gone := c fileComparisonFor: 'a-gone.txt'.
	same := c fileComparisonFor: 'f3.txt'.
	self
		assert: (self namesOf: (c sortedByDivergence: {
						  same.
						  gone }))
		equals: #( 'a-gone.txt' 'f3.txt' ).
	self
		assert: (self namesOf: (c sortedByDivergence: {
						  gone.
						  same }))
		equals: #( 'a-gone.txt' 'f3.txt' )
]

{ #category : 'tests' }
MMCCoverageComparisonFiltersTest >> testWhitespaceOnlyDifferenceIsNotADivergence [

	| c ws |
	c := self fullComparison.
	ws := c fileComparisonFor: 'ws.txt'.
	self assert: ws divergenceSize equals: 1.
	self assert: ws significantDivergenceSize equals: 0.
	self assert: (c identicalComparisons includes: ws).
	self deny: (c divergentComparisons includes: ws)
]
