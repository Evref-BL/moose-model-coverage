"
Tests of MMCLayerProfile through a real MMCFileCoverage: UTF-16 anchors outside the BMP, multiple anchors of an entity, hidden types, cache of layerProfile, surface as the sum of the clamped lengths, unreadable file, band rows with a file coverage. Temporary mmc-layer-fixture-* folder removed in tearDown.
"
Class {
	#name : 'MMCLayerProfileFixtureTest',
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
MMCLayerProfileFixtureTest >> add: anEntityClass named: aName on: aFileName from: start to: end [
	"Add to the model an entity with an indexed file anchor (UTF-16 units)."

	| entity anchor |
	entity := anEntityClass new.
	entity name: aName.
	model add: entity.
	anchor := FamixJavaIndexedFileAnchor new.
	anchor fileName: aFileName.
	anchor startPos: start.
	anchor endPos: end.
	model add: anchor.
	entity sourceAnchor: anchor.
	^ entity
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> buildClassWithMethodFixture [
	"b/B.java (120 characters): the class ClassB 1-90 holds the method methodB 10-40."

	self writeText: (String new: 120 withAll: $y) to: 'b/B.java'.
	self
		add: FamixJavaClass
		named: 'ClassB'
		on: 'b/B.java'
		from: 1
		to: 90.
	self
		add: FamixJavaMethod
		named: 'methodB'
		on: 'b/B.java'
		from: 10
		to: 40
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> coverageOf: aFileName [
	"The coverage of the file named aFileName computed through the inventory."

	^ self inventory coverageFor:
		  (self inventory files detect: [ :each | each basename = aFileName ])
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> coverageOnText: aString regions: aCollection [

	^ MMCFileCoverage fromReadResult: (MMCAnchorReadResult
			   fileReference: 'x.java' asFileReference
			   text: aString
			   regions: aCollection
			   ignoredAnchors: #(  )
			   otherFileAnchorCount: 0)
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> emoji [
	"Grinning face, U+1F600: outside the BMP, 2 UTF-16 units, 1 Pharo character."

	^ Character value: 16r1F600
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> inventory [

	^ inventory ifNil: [ inventory := MMCModelFiles on: model ]
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> profileOfMultipleAnchors: anArrayOfPairs [
	"The profile of a FamixTest1 class whose multiple anchor has one leaf anchor per pair start -> end, on a 20 characters file."

	| test1Model entity multiple file |
	folder / 'A.txt' writeStreamDo: [ :stream |
		stream nextPutAll: '0123456789ABCDEFGHIJ' ].
	test1Model := FamixTest1Model new.
	test1Model rootFolder: folder asFileReference.
	entity := FamixTest1Class new.
	entity name: 'C1'.
	test1Model add: entity.
	multiple := FamixTest1MultipleFileAnchor new.
	multiple fileAnchors: (anArrayOfPairs collect: [ :pair |
				 | leaf |
				 leaf := FamixTest1IndexedFileAnchor new.
				 leaf fileName: 'A.txt'.
				 leaf startPos: pair key.
				 leaf endPos: pair value.
				 test1Model add: leaf.
				 leaf ]) asOrderedCollection.
	entity sourceAnchor: multiple.
	test1Model add: multiple.
	file := (folder / 'A.txt') asFileReference canonicalize.
	^ (MMCFileCoverage fromReadResult: (MMCAnchorReader
			    model: test1Model
			    matcher: (MMCCanonicalPathMatcher forFile: file)) read)
		  layerProfile
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> referenceText [
	"a, emoji, b, c, emoji: 5 characters, 7 UTF-16 units (a 1, emoji 2-3, b 4, c 5, emoji 6-7)."

	^ String withAll: {
			  $a.
			  self emoji.
			  $b.
			  $c.
			  self emoji }
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> regionNamed: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> rowsOf: aProfile [
	"Each segment as { first. last. depth. name of the finest entity. isFine }."

	^ aProfile segments collect: [ :each |
			  {
				  each interval first.
				  each interval last.
				  each depth.
				  each finestRegion entity name.
				  each isFine } ]
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> setUp [

	super setUp.
	folder := FileLocator temp
	          / ('mmc-layer-fixture-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testBandRowsOfAFileCoverageWithoutRegionAreEmpty [

	self assert:
		(self coverageOnText: 'abc' regions: #(  )) layerProfile bandRows
			isEmpty
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testBandRowsWithFileCoverageMatchTheOnesWithout [
	"The regions are in the order of the anchor reader: by increasing start then decreasing end."

	| regions coverage withCoverage without |
	regions := {
		           (self regionNamed: 'K' from: 1 to: 100).
		           (self regionNamed: 'M1' from: 11 to: 30).
		           (self regionNamed: 'S' from: 15 to: 20).
		           (self regionNamed: 'M2' from: 51 to: 70).
		           (self regionNamed: 'P' from: 90 to: 100) }.
	coverage := self
		            coverageOnText: (String new: 100 withAll: $x)
		            regions: regions.
	withCoverage := coverage layerProfile bandRows.
	without := (MMCLayerProfile forRegions: regions size: 100 text: nil)
		           bandRows.
	self assert: withCoverage size equals: 3.
	self assert: withCoverage equals: without.
	self
		assert: (withCoverage collect: [ :row |
				 row collect: [ :each | each key entity ] ]) asArray
		equals: {
				{ 'K' }.
				{ 'M1'. 'M2'. 'P' }.
				{ 'S' } }
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testDisjointAnchorsOfAnEntityAreTwoLeaves [

	| profile |
	profile := self profileOfMultipleAnchors: {
			           (1 -> 4).
			           (11 -> 20) }.
	self assert: profile leafRegions size equals: 2.
	self assert: profile maxDepth equals: 1.
	self assert: profile totalSurface equals: 14.
	self assert: profile finePercentage closeTo: 70.0
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testHiddenClassTypeKeepsTheMethodAsTheOnlyLayer [

	| hidden |
	self buildClassWithMethodFixture.
	self inventory hiddenTypeNames: #( 'Class' ).
	hidden := (self coverageOf: 'B.java') layerProfile.
	self assert: hidden maxDepth equals: 1.
	self assert: hidden totalSurface equals: 31.
	self assert: hidden leafRegions size equals: 1.
	self assert: hidden finePercentage closeTo: 31 * 100.0 / 120
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testHiddenMethodTypeMakesTheClassALeaf [

	| visible hidden |
	self buildClassWithMethodFixture.
	visible := (self coverageOf: 'B.java') layerProfile.
	self assert: visible maxDepth equals: 2.
	self assert: visible totalSurface equals: 90 + 31.
	self
		assert:
		(visible leafRegions collect: [ :each | each entity name ]) asArray
		equals: #( 'methodB' ).
	self assert: visible finePercentage closeTo: 31 * 100.0 / 120.
	self inventory hiddenTypeNames: #( 'Method' ).
	hidden := (self coverageOf: 'B.java') layerProfile.
	self deny: hidden == visible.
	self assert: hidden maxDepth equals: 1.
	self assert: hidden totalSurface equals: 90.
	self
		assert:
		(hidden leafRegions collect: [ :each | each entity name ]) asArray
		equals: #( 'ClassB' ).
	self assert: hidden finePercentage closeTo: 75.0.
	self assert: hidden coveredSize equals: 90
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testIdenticalAnchorsOfAnEntityAreTwoLayers [

	| profile |
	profile := self profileOfMultipleAnchors: {
			           (3 -> 8).
			           (3 -> 8) }.
	self assert: profile leafRegions size equals: 2.
	self assert: profile maxDepth equals: 2.
	self assert: profile totalSurface equals: 12.
	self assert: profile coveredSize equals: 6.
	self assert: profile fineCoveredSize equals: 6
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testLayerProfileIsCached [

	| coverage profile |
	self buildClassWithMethodFixture.
	coverage := self coverageOf: 'B.java'.
	profile := coverage layerProfile.
	self assert: coverage layerProfile identicalTo: profile.
	self
		assert: (self coverageOf: 'B.java') layerProfile
		identicalTo: profile.
	self deny: (MMCLayerProfile for: coverage) == profile
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testMultipleAnchorsOfAnEntityAreOneRegionEach [

	| profile |
	profile := self profileOfMultipleAnchors: {
			           (1 -> 10).
			           (5 -> 15) }.
	self assert: profile leafRegions size equals: 2.
	self assert: profile maxDepth equals: 2.
	self assert: profile totalSurface equals: 21.
	self assert: (profile depthAt: 4) equals: 1.
	self assert: (profile depthAt: 5) equals: 2.
	self assert: (profile depthAt: 10) equals: 2.
	self assert: (profile depthAt: 11) equals: 1.
	self assert: (profile depthAt: 16) equals: 0
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testProfileOfACoverageKeepsTheTextForTheSignificantFigures [

	| coverage profile |
	coverage := self
		            coverageOnText: 'ab cd'
		            regions: { (self regionNamed: 'A' from: 1 to: 3) }.
	profile := coverage layerProfile.
	self assert: profile significantSize equals: 4.
	self assert: profile fineSignificantCoveredSize equals: 2.
	self assert: profile fineSignificantPercentage closeTo: 50.0.
	self assert: profile meanCoveredDepth closeTo: 1.0
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testProfileOfAnUnreadableCoverageIgnoresItsRegions [

	| coverage |
	coverage := MMCFileCoverage fromReadResult: (MMCAnchorReadResult
			             fileReference: nil
			             text: ''
			             regions: { (self regionNamed: 'A' from: 1 to: 5) }
			             ignoredAnchors: #(  )
			             otherFileAnchorCount: 0).
	self deny: coverage isReadable.
	self assert: coverage layerProfile totalSurface equals: 0.
	self assert: coverage layerProfile leafRegions isEmpty
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testProfileOfAnUnreadableCoverageIsEmpty [

	| profile |
	profile := MMCCoveragePresenter emptyCoverage layerProfile.
	self assert: profile size equals: 0.
	self assert: profile totalSurface equals: 0.
	self assert: profile maxDepth equals: 0.
	self assert: profile segments isEmpty.
	self assert: profile finePercentage isNil.
	self assert: profile coveredPercentage isNil.
	self assert: profile meanDepth isNil.
	self assert: profile fineSignificantPercentage isNil.
	self assert: profile significantSize isNil
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testSurfaceIsTheSumOfTheClampedLengths [

	| regions coverage profile expected |
	regions := {
		           (self regionNamed: 'A' from: -3 to: 4).
		           (self regionNamed: 'B' from: 8 to: 30).
		           (self regionNamed: 'C' from: 50 to: 60).
		           (self regionNamed: 'D' from: 5 to: 5).
		           (self regionNamed: 'E' from: 2 to: 9) }.
	coverage := self coverageOnText: 'abcdefghij' regions: regions.
	profile := coverage layerProfile.
	expected := regions inject: 0 into: [ :sum :each |
			            sum
			            +
				            ((each interval last min: 10)
				             - (each interval first max: 1) + 1 max: 0) ].
	self assert: expected equals: 4 + 3 + 0 + 1 + 8.
	self assert: profile totalSurface equals: expected.
	self assert: profile size equals: 10.
	self assert: profile maxDepth equals: 2
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testUnhidingTheTypeRestoresTheLayers [

	| profile |
	self buildClassWithMethodFixture.
	self inventory hiddenTypeNames: #( 'Method' ).
	self
		assert: (self coverageOf: 'B.java') layerProfile maxDepth
		equals: 1.
	self inventory hiddenTypeNames: #(  ).
	profile := (self coverageOf: 'B.java') layerProfile.
	self assert: profile maxDepth equals: 2.
	self assert: profile totalSurface equals: 121
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testUtf16AnchorOnTheFirstHalfOfTheLastEmojiIsTheLastCharacter [
	| profile |
	self writeText: self referenceText to: 'u.java'.
	self add: FamixJavaClass named: 'K' on: 'u.java' from: 1 to: 7.
	self add: FamixJavaMethod named: 'Last' on: 'u.java' from: 6 to: 6.
	profile := (self coverageOf: 'u.java') layerProfile.
	self assert: (profile depthAt: 5) equals: 2.
	self assert: (profile depthAt: 4) equals: 1.
	self assert: (profile depthAt: 6) equals: 0.
	self assert: profile totalSurface equals: 6
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> testUtf16AnchorsOutsideTheBmpGiveCharacterSegments [

	| profile |
	self writeText: self referenceText to: 'u.java'.
	self
		add: FamixJavaClass
		named: 'K'
		on: 'u.java'
		from: 1
		to: 7.
	self
		add: FamixJavaMethod
		named: 'M'
		on: 'u.java'
		from: 2
		to: 3.
	self
		add: FamixJavaMethod
		named: 'N'
		on: 'u.java'
		from: 4
		to: 5.
	profile := (self coverageOf: 'u.java') layerProfile.
	self assert: profile size equals: 5.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 1. 1. 'K'. false }.
			{ 2. 2. 2. 'M'. true }.
			{ 3. 4. 2. 'N'. true }.
			{ 5. 5. 1. 'K'. false } }.
	self assert: profile totalSurface equals: 8.
	self assert: profile maxDepth equals: 2.
	self assert: profile finePercentage closeTo: 60.0.
	self assert: profile fineSignificantPercentage closeTo: 60.0.
	self assert: profile significantSize equals: 5
]

{ #category : 'tests' }
MMCLayerProfileFixtureTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: aString utf8Encoded ]
]
