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
