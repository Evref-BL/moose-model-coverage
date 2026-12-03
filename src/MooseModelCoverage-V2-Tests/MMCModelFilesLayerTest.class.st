"
Tests of MMCModelFiles>>layerSummary: aggregation of the computed files only, never forcing a computation, invalidation when the hidden types change. Temporary mmc-layer-files-* folder removed in tearDown.
"
Class {
	#name : 'MMCModelFilesLayerTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'model',
		'inventory'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCModelFilesLayerTest >> add: anEntityClass named: aName on: aFileName from: start to: end [

	| entity anchor |
	entity := anEntityClass new.
	entity name: aName.
	model add: entity.
	anchor := FamixJavaIndexedFileAnchor new.
	anchor fileName: aFileName.
	anchor startPos: start.
	anchor endPos: end.
	model add: anchor.
	entity sourceAnchor: anchor
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> buildFixture [
	"a/A.java (100 characters): class 1-100 and method 11-30, surface 120. b/B.java (50): class 1-50. c/C.java (30): method 1-10. d/D.java: referenced by an anchor, absent from the disk (unreadable)."

	self writeText: (String new: 100 withAll: $a) to: 'a/A.java'.
	self writeText: (String new: 50 withAll: $b) to: 'b/B.java'.
	self writeText: (String new: 30 withAll: $c) to: 'c/C.java'.
	self
		add: FamixJavaClass
		named: 'A'
		on: 'a/A.java'
		from: 1
		to: 100.
	self
		add: FamixJavaMethod
		named: 'a'
		on: 'a/A.java'
		from: 11
		to: 30.
	self
		add: FamixJavaClass
		named: 'B'
		on: 'b/B.java'
		from: 1
		to: 50.
	self
		add: FamixJavaMethod
		named: 'c'
		on: 'c/C.java'
		from: 1
		to: 10.
	self
		add: FamixJavaClass
		named: 'D'
		on: 'd/D.java'
		from: 1
		to: 10
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> computeCoverageOf: aName [

	^ self inventory coverageFor: (self fileNamed: aName)
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> computedCoverages [
	"The cache of the inventory, read without computing anything."

	^ self inventory instVarNamed: 'coverages'
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> fileNamed: aName [

	^ self inventory files detect: [ :each | each basename = aName ]
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> inventory [

	^ inventory ifNil: [ inventory := MMCModelFiles on: model ]
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> setUp [

	super setUp.
	folder := FileLocator temp / ('mmc-layer-files-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference.
	self buildFixture
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testChangingTheHiddenTypesInvalidatesTheSummary [

	self computeCoverageOf: 'A.java'.
	self computeCoverageOf: 'B.java'.
	self assert: self inventory layerSummary fileCount equals: 2.
	self inventory hiddenTypeNames: #( 'Method' ).
	self assert: self inventory layerSummary fileCount equals: 0.
	self assert: self inventory layerSummary size equals: 0.
	self computeCoverageOf: 'A.java'.
	self assert: self inventory layerSummary fileCount equals: 1.
	self assert: self inventory layerSummary totalSurface equals: 100.
	self assert: self inventory layerSummary maxDepth equals: 1
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testFileCountIsTheNumberOfComputedFiles [

	| names |
	names := #( 'A.java' 'B.java' 'C.java' 'D.java' ).
	names withIndexDo: [ :name :index |
			self computeCoverageOf: name.
			self assert: self inventory layerSummary fileCount equals: index.
			self
				assert: self inventory layerSummary fileCount
				equals: self computedCoverages size ]
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testFixtureHasFourFilesAndNothingComputed [

	self assert: self inventory fileCount equals: 4.
	self assert: self computedCoverages isEmpty.
	self deny: self inventory isComplete
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryAfterEveryFileCountsTheUnreadableOne [

	| summary |
	self inventory files do: [ :each | self inventory coverageFor: each ].
	self assert: self inventory isComplete.
	summary := self inventory layerSummary.
	self assert: summary fileCount equals: 4.
	self assert: summary size equals: 180.
	self assert: summary totalSurface equals: 120 + 50 + 10.
	self assert: summary fineCoveredSize equals: 20 + 50 + 10.
	self assert: summary finePercentage closeTo: 80 * 100.0 / 180.
	self assert: summary maxDepth equals: 2
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryAfterOneFile [

	| summary |
	self computeCoverageOf: 'A.java'.
	summary := self inventory layerSummary.
	self assert: summary fileCount equals: 1.
	self assert: summary size equals: 100.
	self assert: summary coveredSize equals: 100.
	self assert: summary totalSurface equals: 120.
	self assert: summary maxDepth equals: 2.
	self assert: summary fineCoveredSize equals: 20.
	self assert: summary finePercentage closeTo: 20.0.
	self assert: summary meanDepth closeTo: 1.2
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryAfterTwoFiles [

	| summary |
	self computeCoverageOf: 'A.java'.
	self computeCoverageOf: 'B.java'.
	summary := self inventory layerSummary.
	self assert: summary fileCount equals: 2.
	self assert: summary size equals: 150.
	self assert: summary totalSurface equals: 170.
	self assert: summary maxDepth equals: 2.
	self assert: summary fineCoveredSize equals: 70.
	self assert: summary finePercentage closeTo: 70 * 100.0 / 150.
	self assert: summary meanDepth closeTo: 170 / 150.0
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryMatchesTheAggregateOfTheProfiles [

	| expected actual |
	#( 'A.java' 'C.java' 'D.java' ) do: [ :name |
		self computeCoverageOf: name ].
	expected := MMCLayerSummary fromProfiles:
		            (self computedCoverages values collect: [ :each |
			             each layerProfile ]).
	actual := self inventory layerSummary.
	self assert: actual fileCount equals: expected fileCount.
	self assert: actual size equals: expected size.
	self assert: actual totalSurface equals: expected totalSurface.
	self assert: actual fineCoveredSize equals: expected fineCoveredSize.
	self assert: actual maxDepth equals: expected maxDepth
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryNeverComputesACoverage [

	| before cachedCoverages |
	self computeCoverageOf: 'A.java'.
	cachedCoverages := self computedCoverages.
	before := cachedCoverages associations.
	self inventory layerSummary.
	self inventory layerSummary.
	self assert: self computedCoverages identicalTo: cachedCoverages.
	self assert: cachedCoverages size equals: 1.
	self assert: cachedCoverages associations equals: before.
	self deny: self inventory isComplete.
	self
		assert: (self computedCoverages at: (self fileNamed: 'A.java'))
		identicalTo: before first value
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryReusesTheCachedProfiles [

	| coverage profile |
	coverage := self computeCoverageOf: 'A.java'.
	profile := coverage layerProfile.
	self inventory layerSummary.
	self assert: coverage layerProfile identicalTo: profile.
	self assert: (self computeCoverageOf: 'A.java') identicalTo: coverage
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testLayerSummaryWithoutComputedFile [

	| summary |
	summary := self inventory layerSummary.
	self assert: summary fileCount equals: 0.
	self assert: summary size equals: 0.
	self assert: summary totalSurface equals: 0.
	self assert: summary maxDepth equals: 0.
	self assert: summary finePercentage isNil.
	self assert: summary meanDepth isNil.
	self assert: self computedCoverages isEmpty
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testSettingTheSameHiddenTypesKeepsTheSummary [

	self inventory hiddenTypeNames: #( 'Method' ).
	self computeCoverageOf: 'A.java'.
	self inventory hiddenTypeNames: #( 'Method' ).
	self assert: self inventory layerSummary fileCount equals: 1.
	self inventory hiddenTypeNames: #(  ).
	self assert: self inventory layerSummary fileCount equals: 0
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> testUnhidingTheTypesRecomputesTheLayers [

	self inventory hiddenTypeNames: #( 'Method' ).
	self computeCoverageOf: 'A.java'.
	self assert: self inventory layerSummary maxDepth equals: 1.
	self inventory hiddenTypeNames: #(  ).
	self computeCoverageOf: 'A.java'.
	self assert: self inventory layerSummary maxDepth equals: 2.
	self assert: self inventory layerSummary totalSurface equals: 120
]

{ #category : 'tests' }
MMCModelFilesLayerTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: aString utf8Encoded ]
]
