"
Abstract test case with the fixtures shared by the tests of the coverage comparison: a dedicated temporary folder (deleted at tearDown), two Famix Java models rooted in it, and helpers writing texts and anchored classes.
"
Class {
	#name : 'MMCComparisonTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'modelA',
		'modelB',
		'classCounter',
		'zoneFileComparisonCache'
	],
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'testing' }
MMCComparisonTestCase class >> isAbstract [

	^ self == MMCComparisonTestCase
]

{ #category : 'helpers' }
MMCComparisonTestCase >> addFile: aFileName text: aText coveredA: rangesA coveredB: rangesB [
	"Write the file in the fixture folder, then anchor classes on it in model A (rangesA) and in model B (rangesB)."

	self writeText: aText to: aFileName.
	self cover: rangesA on: aFileName in: modelA.
	self cover: rangesB on: aFileName in: modelB
]

{ #category : 'helpers' }
MMCComparisonTestCase >> addTypedFile: aFileName text: aText regionsA: specificationsA regionsB: specificationsB [
	"Write the file in the fixture folder, then anchor typed entities on it in model A and in model B."

	self writeText: aText to: aFileName.
	self coverTyped: specificationsA on: aFileName in: modelA.
	self coverTyped: specificationsB on: aFileName in: modelB
]

{ #category : 'helpers' }
MMCComparisonTestCase >> addTypedFiles [
	"Three comparable files: f1.txt is the zone fixture (raw divergence 25, significant 14); f2.txt is abcdefghij with A Method 1-6 and B Method 1-3 + Attribute 8-9 (divergence 5, 5); f3.txt is abcd with A Class 1-4 + Interface 1-4 and B Class 1-4 (no divergence). Totals: raw 30, significant 19."

	self addZoneFileNamed: 'f1.txt'.
	self
		addTypedFile: 'f2.txt'
		text: 'abcdefghij'
		regionsA: { {
				FamixJavaMethod.
				1.
				6 } }
		regionsB: {
				{
					FamixJavaMethod.
					1.
					3 }.
				{
					FamixJavaAttribute.
					8.
					9 } }.
	self
		addTypedFile: 'f3.txt'
		text: 'abcd'
		regionsA: {
				{
					FamixJavaClass.
					1.
					4 }.
				{
					FamixJavaInterface.
					1.
					4 } }
		regionsB: { {
				FamixJavaClass.
				1.
				4 } }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> addZoneFileNamed: aFileName [
	"Add the zoneText file with the zoneRegionsA / zoneRegionsB of the fixture. Raw sets: both 1-4, 7, 22-23 (7); onlyA 5-6, 8-13, 20-21, 24-27 (14); onlyB 14-19, 28, 33-36 (11); neither 29-32 (4). Significant: both 7, onlyA 10, onlyB 4, neither 4 (size 25)."

	self
		addTypedFile: aFileName
		text: self zoneText
		regionsA: self zoneRegionsA
		regionsB: self zoneRegionsB
]

{ #category : 'helpers' }
MMCComparisonTestCase >> allSampleComparisons [

	^ {
		  self handComparison.
		  self identicalComparison.
		  self disjointComparison.
		  self includedComparison.
		  self emptyCoverageComparison.
		  self fullCoverageComparison.
		  self oneCharacterComparison.
		  self whitespaceComparison.
		  self blankOnlyComparison }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> assertDisjointPartsOf: aFileComparison [

	self assert:
		(aFileComparison bothSet intersection: aFileComparison onlyASet)
			isEmpty.
	self assert:
		(aFileComparison bothSet intersection: aFileComparison onlyBSet)
			isEmpty.
	self assert:
		(aFileComparison onlyASet intersection: aFileComparison onlyBSet)
			isEmpty.
	self assert:
		(aFileComparison neitherSet intersection: aFileComparison bothSet)
			isEmpty
]

{ #category : 'helpers' }
MMCComparisonTestCase >> assertPartitionOf: aFileComparison [
	"The four raw sets and the four significant sets partition the file: sizes add up and the union is as big as the file."

	| raw significant |
	raw := ((aFileComparison bothSet union: aFileComparison onlyASet)
		        union: aFileComparison onlyBSet) union:
		       aFileComparison neitherSet.
	self
		assert: aFileComparison bothSize + aFileComparison onlyASize
			+ aFileComparison onlyBSize + aFileComparison neitherSize
		equals: aFileComparison size.
	self assert: raw size equals: aFileComparison size.
	significant := ((aFileComparison significantBothSet union:
		                 aFileComparison significantOnlyASet) union:
		                aFileComparison significantOnlyBSet) union:
		               aFileComparison significantNeitherSet.
	self
		assert: aFileComparison significantBothSize
			+ aFileComparison significantOnlyASize
			+ aFileComparison significantOnlyBSize
			+ aFileComparison significantNeitherSize
		equals: aFileComparison significantSize.
	self assert: significant size equals: aFileComparison significantSize
]

{ #category : 'helpers' }
MMCComparisonTestCase >> blankOnlyComparison [
	"Four blank characters: no significant character."

	^ self
		  fileComparisonOfText: (String withAll: {
					   Character space.
					   Character lf.
					   Character tab.
					   Character space })
		  rangesA: { (1 -> 2) }
		  rangesB: { (2 -> 4) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> classOn: aFileName from: start to: end in: aModel [
	"Add to aModel a class anchored on aFileName between start and end (UTF-16 units, 1-based)."

	^ self
		  classOn: aFileName
		  from: start
		  to: end
		  in: aModel
		  anchorClass: FamixJavaIndexedFileAnchor
]

{ #category : 'helpers' }
MMCComparisonTestCase >> classOn: aFileName from: start to: end in: aModel anchorClass: anAnchorClass [

	| entity anchor |
	classCounter := classCounter + 1.
	entity := FamixJavaClass new.
	entity name: 'C' , classCounter printString.
	aModel add: entity.
	anchor := anAnchorClass new.
	anchor fileName: aFileName.
	anchor startPos: start.
	anchor endPos: end.
	aModel add: anchor.
	entity sourceAnchor: anchor.
	^ entity
]

{ #category : 'helpers' }
MMCComparisonTestCase >> comparison [

	^ MMCCoverageComparison between: modelA and: modelB
]

{ #category : 'helpers' }
MMCComparisonTestCase >> cover: aCollectionOfAssociations on: aFileName in: aModel [
	"Anchor one class per start -> end association."

	aCollectionOfAssociations do: [ :each |
			self
				classOn: aFileName
				from: each key
				to: each value
				in: aModel ]
]

{ #category : 'helpers' }
MMCComparisonTestCase >> coverTyped: aCollectionOfSpecifications on: aFileName in: aModel [
	"Anchor one entity per { entity class. start. end } specification."

	aCollectionOfSpecifications do: [ :each |
			self
				typedEntityOf: each first
				on: aFileName
				from: each second
				to: each third
				in: aModel ]
]

{ #category : 'helpers' }
MMCComparisonTestCase >> coverageOfText: aText ranges: aCollectionOfAssociations inFolder: aFolder [
	"Answer the MMCFileCoverage of f.txt in a fresh model rooted in aFolder. A nil text leaves no file (unreadable); no range anchors a class out of bounds so that the file is still in the inventory."

	| model files |
	aText
		ifNil: [ (aFolder / 'f.txt') ensureDelete ]
		ifNotNil: [ self writeText: aText to: 'f.txt' in: aFolder ].
	model := self newModelOn: aFolder.
	aCollectionOfAssociations ifEmpty: [
			self
				classOn: 'f.txt'
				from: 1000
				to: 1001
				in: model ].
	self cover: aCollectionOfAssociations on: 'f.txt' in: model.
	files := MMCModelFiles on: model.
	^ files coverageFor: files files first
]

{ #category : 'helpers' }
MMCComparisonTestCase >> disjointComparison [
	"abcdef, A covers 1-2 and B covers 5-6."

	^ self
		  fileComparisonOfText: 'abcdef'
		  rangesA: { (1 -> 2) }
		  rangesB: { (5 -> 6) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> emojiText [
	"a, grinning face (2 UTF-16 units), b, grinning face, c: 5 characters, 7 UTF-16 units."

	^ String withAll: {
			  $a.
			  (Character value: 16r1F600).
			  $b.
			  (Character value: 16r1F600).
			  $c }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> emptyCoverageComparison [
	"abcdef, nothing covered on either side."

	^ self fileComparisonOfText: 'abcdef' rangesA: #(  ) rangesB: #(  )
]

{ #category : 'helpers' }
MMCComparisonTestCase >> emptyFileComparison [

	^ self fileComparisonOfText: '' rangesA: #(  ) rangesB: #(  )
]

{ #category : 'helpers' }
MMCComparisonTestCase >> fileComparisonOfText: aTextA ranges: rangesA andText: aTextB ranges: rangesB [
	"Answer an MMCFileComparison of f.txt read in two distinct sub folders of the fixture folder."

	| folderA folderB |
	folderA := folder / 'a'.
	folderB := folder / 'b'.
	folderA ensureCreateDirectory.
	folderB ensureCreateDirectory.
	^ MMCFileComparison
		  relativeName: 'f.txt'
		  coverageA:
		  (self coverageOfText: aTextA ranges: rangesA inFolder: folderA)
		  coverageB:
		  (self coverageOfText: aTextB ranges: rangesB inFolder: folderB)
]

{ #category : 'helpers' }
MMCComparisonTestCase >> fileComparisonOfText: aText rangesA: rangesA rangesB: rangesB [
	"Same text on both sides."

	^ self
		  fileComparisonOfText: aText
		  ranges: rangesA
		  andText: aText
		  ranges: rangesB
]

{ #category : 'helpers' }
MMCComparisonTestCase >> folder [

	^ folder
]

{ #category : 'helpers' }
MMCComparisonTestCase >> fullCoverageComparison [

	^ self
		  fileComparisonOfText: 'abcdef'
		  rangesA: { (1 -> 6) }
		  rangesB: { (1 -> 6) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> handComparison [
	"Hand computed case: A covers 1-7 and B covers 5-11 of handText. Raw: both 5-7 (3), onlyA 1-4 (4), onlyB 8-11 (4), neither 12-15 (4). Significant (3 blanks, one in each of onlyA, onlyB and neither): size 12, both 3, onlyA 3, onlyB 3, neither 3."

	^ self
		  fileComparisonOfText: self handText
		  rangesA: { (1 -> 7) }
		  rangesB: { (5 -> 11) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> handText [
	"15 characters, blanks at 3, 9 and 13: 'ab cdefg hij kl'."

	^ 'ab cdefg hij kl'
]

{ #category : 'helpers' }
MMCComparisonTestCase >> identicalComparison [
	"abcdef, both sides cover 1-4."

	^ self
		  fileComparisonOfText: 'abcdef'
		  rangesA: { (1 -> 4) }
		  rangesB: { (1 -> 4) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> includedComparison [
	"abcdef, A covers 2-3 inside the 1-5 covered by B."

	^ self
		  fileComparisonOfText: 'abcdef'
		  rangesA: { (2 -> 3) }
		  rangesB: { (1 -> 5) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> intervalsOf: anIntervalSet [

	^ anIntervalSet intervals asArray
]

{ #category : 'helpers' }
MMCComparisonTestCase >> modelA [

	^ modelA
]

{ #category : 'helpers' }
MMCComparisonTestCase >> modelB [

	^ modelB
]

{ #category : 'helpers' }
MMCComparisonTestCase >> newModelOn: aFolder [
	"Answer an empty Famix Java model whose explicit root folder is aFolder."

	| model |
	model := FamixJavaModel new.
	model rootFolder: aFolder asFileReference.
	^ model
]

{ #category : 'helpers' }
MMCComparisonTestCase >> oneCharacterComparison [
	"a, only A covers it."

	^ self fileComparisonOfText: 'a' rangesA: { (1 -> 1) } rangesB: #(  )
]

{ #category : 'running' }
MMCComparisonTestCase >> setUp [

	super setUp.
	classCounter := 0.
	folder := FileLocator temp / ('mmc-cmp-test-' , UUID new asString).
	folder ensureCreateDirectory.
	modelA := self newModelOn: folder.
	modelB := self newModelOn: folder
]

{ #category : 'running' }
MMCComparisonTestCase >> tearDown [

	MMCColorSchemeRegistry removeFor: modelA.
	MMCColorSchemeRegistry removeFor: modelB.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'helpers' }
MMCComparisonTestCase >> typedEntityOf: anEntityClass on: aFileName from: start to: end in: aModel [
	"Add to aModel an entity of anEntityClass anchored on aFileName between start and end (UTF-16 units, 1-based)."

	| entity anchor |
	classCounter := classCounter + 1.
	entity := anEntityClass new.
	entity name: 'E' , classCounter printString.
	aModel add: entity.
	anchor := FamixJavaIndexedFileAnchor new.
	anchor fileName: aFileName.
	anchor startPos: start.
	anchor endPos: end.
	aModel add: anchor.
	entity sourceAnchor: anchor.
	^ entity
]

{ #category : 'helpers' }
MMCComparisonTestCase >> whitespaceComparison [
	"Nine characters a, space, b, LF, tab, c, CR, LF, d: 4 significant ones. A covers all, B covers a, space and b."

	^ self
		  fileComparisonOfText: (String withAll: {
					   $a.
					   Character space.
					   $b.
					   Character lf.
					   Character tab.
					   $c.
					   Character cr.
					   Character lf.
					   $d })
		  rangesA: { (1 -> 9) }
		  rangesB: { (1 -> 3) }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> writeBytes: aByteArray to: aFileName in: aFolder [

	| ref |
	ref := aFolder resolve: aFileName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :s | s nextPutAll: aByteArray ].
	^ ref
]

{ #category : 'helpers' }
MMCComparisonTestCase >> writeText: aString to: aFileName [
	"Write the file in the fixture folder."

	^ self writeText: aString to: aFileName in: folder
]

{ #category : 'helpers' }
MMCComparisonTestCase >> writeText: aString to: aFileName in: aFolder [
	"UTF-8 without BOM."

	^ self writeBytes: aString utf8Encoded to: aFileName in: aFolder
]

{ #category : 'helpers' }
MMCComparisonTestCase >> zoneFileComparison [
	"The MMCFileComparison of the zone fixture (f.txt), built on the first request of the test then kept: asking again must not add the entities twice."

	^ zoneFileComparisonCache ifNil: [
		  self addZoneFileNamed: 'f.txt'.
		  zoneFileComparisonCache := self comparison fileComparisonFor: 'f.txt' ]
]

{ #category : 'helpers' }
MMCComparisonTestCase >> zoneRegionsA [
	"Typed regions of A over zoneText as { entity class. start. end }: Class 1-13 containing Method 3-8 and Method 5-6, Method 20-23 and Attribute 22-27 (partly overlapping)."

	^ {
		  {
			  FamixJavaClass.
			  1.
			  13 }.
		  {
			  FamixJavaMethod.
			  3.
			  8 }.
		  {
			  FamixJavaMethod.
			  5.
			  6 }.
		  {
			  FamixJavaMethod.
			  20.
			  23 }.
		  {
			  FamixJavaAttribute.
			  22.
			  27 } }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> zoneRegionsB [
	"Typed regions of B over zoneText: Class 1-4, Method 7-7, Enum 14-19, Method 22-23, Method 28-28 (a tab) and Class 33-36."

	^ {
		  {
			  FamixJavaClass.
			  1.
			  4 }.
		  {
			  FamixJavaMethod.
			  7.
			  7 }.
		  {
			  FamixJavaEnum.
			  14.
			  19 }.
		  {
			  FamixJavaMethod.
			  22.
			  23 }.
		  {
			  FamixJavaMethod.
			  28.
			  28 }.
		  {
			  FamixJavaClass.
			  33.
			  36 } }
]

{ #category : 'helpers' }
MMCComparisonTestCase >> zoneText [
	"36 characters, 11 of them blank: abcde, space, fg, LF, tab, hijk, 2 spaces, l, CR, LF, mnop, space, qrs, tab, tuvw, space, xy, tab. Blanks at 6, 9, 10, 15, 16, 18, 19, 24, 28, 33, 36. Lines: 1-9, 10-19 (CRLF), 20-36."

	^ String streamContents: [ :s |
			  s
				  nextPutAll: 'abcde';
				  space;
				  nextPutAll: 'fg';
				  nextPut: Character lf;
				  tab;
				  nextPutAll: 'hijk';
				  space;
				  space;
				  nextPut: $l;
				  nextPut: Character cr;
				  nextPut: Character lf;
				  nextPutAll: 'mnop';
				  space;
				  nextPutAll: 'qrs';
				  tab;
				  nextPutAll: 'tuvw';
				  space;
				  nextPutAll: 'xy';
				  tab ]
]
