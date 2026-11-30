"
Tests of the total coverage segment ('Total coverage P % (K/N files) (complete or uncomplete)') shown first in the Summary of MMCCoveragePresenter. The example presenters use the multi-file example (Alpha 103/103, Beta 67/162, Gamma 90/107, Delta unreadable).
"
Class {
	#name : 'MMCCoveragePresenterTotalCoverageTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenters',
		'folders'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'running' }
MMCCoveragePresenterTotalCoverageTest >> computeFileNamed: aName in: aPresenter [
	"Compute the coverage of the file only (the others stay as they are) and refresh the labels."

	aPresenter modelFiles coverageFor:
		(aPresenter modelFiles files detect: [ :each |
			 each basename = aName ]).
	aPresenter refreshFileLabels
]

{ #category : 'running' }
MMCCoveragePresenterTotalCoverageTest >> newExamplePresenter [
	"A not opened presenter on the multi-file example (current file Alpha.java, only computed one), closed and deleted in tearDown."

	^ presenters add: MMCCoveragePresenter newMultiFileExample
]

{ #category : 'helpers' }
MMCCoveragePresenterTotalCoverageTest >> presenterOnEmptyFileAnd: someAssociations [
	"A not opened presenter on a model whose inventory is e.txt (empty, anchored) and the given files (associations name -> text). A class is anchored on the first character of each file."

	| folder model |
	folder := FileLocator temp
	          / ('mmc-total-coverage-' , UUID new asString).
	folder ensureCreateDirectory.
	folders add: folder.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference.
	{ ('e.txt' -> '') } , someAssociations do: [ :each |
			| class anchor |
			(folder / each key) ensureCreateFile writeStreamDo: [ :stream |
				stream nextPutAll: each value ].
			class := FamixJavaClass new
				         name: each key;
				         yourself.
			model add: class.
			anchor := FamixJavaIndexedFileAnchor new.
			anchor fileName: each key.
			anchor startPos: 1.
			anchor endPos: 1.
			model add: anchor.
			class sourceAnchor: anchor ].
	^ presenters add: (MMCCoveragePresenter forModel: model)
]

{ #category : 'running' }
MMCCoveragePresenterTotalCoverageTest >> setUp [

	super setUp.
	presenters := OrderedCollection new.
	folders := OrderedCollection new
]

{ #category : 'running' }
MMCCoveragePresenterTotalCoverageTest >> tearDown [
	"Close every window, forget the color schemes, delete the temporary folders (the example ones too)."

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ].
			[
				each model ifNotNil: [ :aModel |
						MMCColorSchemeRegistry removeFor: aModel.
						aModel rootFolder ifNotNil: [ :root |
								| ref |
								ref := root asFileReference.
								(ref isDirectory and: [ ref basename beginsWith: 'mmc-' ])
									ifTrue: [ ref ensureDeleteAll ] ] ] ]
				on: Error
				do: [ :e | e return ] ].
	folders do: [ :each | each ensureDeleteAll ].
	super tearDown
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testAnEmptyFileDoesNotDivideByZero [
	"e.txt is empty (0 character): it is counted as computed but weighs nothing; alone, the percentage is '?'."

	| presenter |
	presenter := self presenterOnEmptyFileAnd: #(  ).
	self assert: presenter modelFiles fileCount equals: 1.
	presenter computeAllFiles.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage ? (1/1 files) (complete)'.
	presenter := self presenterOnEmptyFileAnd: { ('f.txt' -> 'abcd') }.
	presenter showFile:
		(presenter modelFiles files detect: [ :each |
			 each basename = 'f.txt' ]).
	presenter computeAllFiles.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage 25.0 % (2/2 files) (complete)'.
	self assert: (presenter summaryText beginsWith:
			 'Total coverage 25.0 % (2/2 files) (complete) | Covered ')
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testChangingTheVisibilityOfATypeInvalidatesTheOtherFilesAndSaysUncomplete [

	| presenter |
	presenter := self newExamplePresenter.
	presenter computeAllFiles.
	self assert: presenter modelFiles isComplete.
	presenter colorScheme hideAll: #( 'Method' ).
	self assert: (presenter totalCoverageText endsWith: '(uncomplete)').
	self assert: presenter modelFiles globalSummary fileCount < 4.
	self assert:
		(presenter summaryText includesSubstring: '(uncomplete) | Covered ').
	presenter computeAllFiles.
	self assert: (presenter totalCoverageText endsWith: '(complete)').
	presenter colorScheme showAll.
	self assert: (presenter totalCoverageText endsWith: '(uncomplete)')
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testComputeAllFilesShowsTheCompleteTotalInTheSummary [

	| presenter |
	presenter := self newExamplePresenter.
	presenter computeAllFiles.
	self assert: (presenter summaryText beginsWith:
			 'Total coverage 69.9 % (4/4 files) (complete) | Covered ')
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testNothingComputedShowsAQuestionMarkAndUncomplete [

	| presenter |
	presenter := self newExamplePresenter.
	presenter modelFiles invalidate.
	presenter refreshFileLabels.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage ? (0/4 files) (uncomplete)'.
	self assert: (presenter summaryText beginsWith:
			 'Total coverage ? (0/4 files) (uncomplete) | Covered ')
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testProgressionFromOneToAllFilesFlipsToCompleteAndAggregatesCharacters [
	"Alpha 103/103, Beta 67/162, Delta unreadable (0), Gamma 90/107: 100.0 % then 170/265 = 64.2 % then 260/372 = 69.9 %."

	| presenter |
	presenter := self newExamplePresenter.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage 100.0 % (1/4 files) (uncomplete)'.
	self computeFileNamed: 'Beta.java' in: presenter.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage 64.2 % (2/4 files) (uncomplete)'.
	self computeFileNamed: 'Delta.java' in: presenter.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage 64.2 % (3/4 files) (uncomplete)'.
	self deny: presenter modelFiles isComplete.
	self computeFileNamed: 'Gamma.java' in: presenter.
	self
		assert: presenter totalCoverageText
		equals: 'Total coverage 69.9 % (4/4 files) (complete)'.
	self assert: presenter modelFiles isComplete
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testSummaryLabelAndSummaryDisplayShowTheSameTextAfterRefreshFileLabels [

	| presenter |
	presenter := self newExamplePresenter.
	self computeFileNamed: 'Beta.java' in: presenter.
	self
		assert: presenter summaryPresenter label
		equals: presenter summaryText.
	self
		assert: presenter summaryDisplayPresenter text
		equals: presenter summaryText.
	self assert: (presenter summaryDisplayPresenter text beginsWith:
			 'Total coverage 64.2 % (2/4 files) (uncomplete) | Covered ').
	presenter modelFiles invalidate.
	presenter refreshFileLabels.
	self
		assert: presenter summaryPresenter label
		equals: presenter summaryDisplayPresenter text.
	self assert: (presenter summaryPresenter label beginsWith:
			 'Total coverage ? (0/4 files)')
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testTheTotalCoverageNeverComputesTheFilesNotYetComputed [
	"Reading the texts and refreshing the labels leaves the cache as it is (same coverage objects, uncomputed files stay uncomputed)."

	| presenter files alpha before |
	presenter := self newExamplePresenter.
	files := presenter modelFiles.
	alpha := files files detect: [ :each | each basename = 'Alpha.java' ].
	before := files coverageFor: alpha.
	3 timesRepeat: [
			presenter totalCoverageText.
			presenter summaryText.
			presenter refreshFileLabels.
			files isComplete ].
	self assert: files globalSummary fileCount equals: 1.
	self assert: (files coverageFor: alpha) == before.
	(files files reject: [ :each | each == alpha ]) do: [ :each |
		self assert: (files summaryFor: each) isNil ]
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testTheTotalSegmentComesBeforeTheCoveredSegment [

	| presenter text |
	presenter := self newExamplePresenter.
	text := presenter summaryText.
	self assert: (text indexOfSubCollection: 'Total coverage ') equals: 1.
	self
		assert: (text indexOfSubCollection: ' | Covered ')
		equals: presenter totalCoverageText size + 1.
	self assert: (text indexOfSubCollection: 'Covered ') > 1
]

{ #category : 'tests - total coverage' }
MMCCoveragePresenterTotalCoverageTest >> testWithoutInventoryTheTotalCoverageIsEmptyAndTheSummaryHasNoSegment [

	| presenter |
	presenter := presenters add:
		             (MMCCoveragePresenter on:
			              MMCCoveragePresenter emptyCoverage).
	self assert: presenter modelFiles isNil.
	self assert: presenter totalCoverageText equals: ''.
	self deny:
		(presenter summaryText includesSubstring: 'Total coverage')
]
