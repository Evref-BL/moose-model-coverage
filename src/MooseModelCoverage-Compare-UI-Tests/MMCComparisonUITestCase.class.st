"
Abstract fixture of the pure tests of the comparison presentation layer (no Spec, no Morph).
"
Class {
	#name : 'MMCComparisonUITestCase',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'fixtures' }
MMCComparisonUITestCase >> addGoneFile [
	"gone.txt is anchored in both models but absent from the disk: unreadable on both sides, hence excluded."

	self cover: { (1 -> 2) } on: 'gone.txt' in: modelA.
	self cover: { (1 -> 2) } on: 'gone.txt' in: modelB
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> addLongFile [
	"long.java: 61 lines (see #longText). A: Class 1-1037 (every line) holding Method 35-120 (lines 3 to 8); B: Class 1-1037 holding Method 171-340 (lines 11 to 20)."

	self
		addTypedFile: 'long.java'
		text: self longText
		regionsA: {
				{
					FamixJavaClass.
					1.
					1037 }.
				{
					FamixJavaMethod.
					35.
					120 } }
		regionsB: {
				{
					FamixJavaClass.
					1.
					1037 }.
				{
					FamixJavaMethod.
					171.
					340 } }
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> addNestedFile [
	"n.java (abcdefghij): A Class 1-10 containing Method 3-8 containing Attribute 4-5, plus Interface 9-10 and Enum 9-10 (equal sizes, Enum created last); B Class 1-10 only."

	self
		addTypedFile: 'n.java'
		text: 'abcdefghij'
		regionsA: {
				{
					FamixJavaClass.
					1.
					10 }.
				{
					FamixJavaMethod.
					3.
					8 }.
				{
					FamixJavaAttribute.
					4.
					5 }.
				{
					FamixJavaInterface.
					9.
					10 }.
				{
					FamixJavaEnum.
					9.
					10 } }
		regionsB: { {
				FamixJavaClass.
				1.
				10 } }.
	self addGoneFile
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> addTreeFiles [
	"Four files in sub folders (every file computed by computedTreeComparison). a/F1.java: abcdefghij, A Method 1-6, B Method 1-3 + Attribute 8-9 (divergence 5, depth A 1, B 1). a/b/F2.java: abcd, A Class 1-4 + Interface 1-4, B Class 1-4 (divergence 0, depth A 2, B 1). G.java: abcdefghij, A Method 1-6, B Method 1-3 (divergence 3, depth A 1, B 1). gone.txt is on no disk (unreadable, depths nil). Ranking: F1, G, F2, gone.txt."

	self
		addTypedFile: 'a/F1.java'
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
		addTypedFile: 'a/b/F2.java'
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
				4 } }.
	self
		addTypedFile: 'G.java'
		text: 'abcdefghij'
		regionsA: { {
				FamixJavaMethod.
				1.
				6 } }
		regionsB: { {
				FamixJavaMethod.
				1.
				3 } }.
	self addGoneFile
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> computedLongComparison [
	"The comparison of addTreeFiles and addLongFile (a 61 line file, long.java, in a tree of other files), every file computed."

	| comparison |
	self addTreeFiles.
	self addLongFile.
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> computedNestedComparison [
	"The comparison of addNestedFile (and gone.txt), every file computed."

	| comparison |
	self addNestedFile.
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> computedTreeComparison [
	"The comparison of addTreeFiles, every file computed."

	| comparison |
	self addTreeFiles.
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> computedTypedComparison [
	"The comparison of addTypedFiles, every file computed (f1 divergence 14, f2 5, f3 0)."

	| comparison |
	self addTypedFiles.
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> computedTypedComparisonWithGoneFile [
	"addTypedFiles and gone.txt (excluded), every file computed."

	| comparison |
	self addTypedFiles.
	self addGoneFile.
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> incomparableComparison [
	"Two models whose root folders differ."

	^ MMCCoverageComparison
		  between: modelA
		  and: (self newModelOn: (folder / 'other') ensureCreateDirectory)
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> longText [
	"61 lines of 17 characters (the line break included): line n starts at the character 17 * (n - 1) + 1."

	^ String streamContents: [ :stream |
			  1 to: 61 do: [ :index |
					  stream
						  nextPutAll: 'line ';
						  nextPutAll: (index printPaddedWith: $0 to: 2);
						  nextPutAll: ' abcdefgh';
						  nextPut: Character lf ] ]
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> namesOf: aCollectionOfRows [

	^ aCollectionOfRows collect: [ :each | each relativeName ]
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> textsDifferFileComparison [

	^ self
		  fileComparisonOfText: 'abc'
		  ranges: { (1 -> 2) }
		  andText: 'abd'
		  ranges: { (1 -> 2) }
]

{ #category : 'fixtures' }
MMCComparisonUITestCase >> unreadableAFileComparison [

	^ self
		  fileComparisonOfText: nil
		  ranges: #(  )
		  andText: 'abc'
		  ranges: { (1 -> 2) }
]
