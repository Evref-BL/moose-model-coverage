"
Tests of MMCCoveragePresenter>>layeredSummaryText without opening any window; summaryText stays unchanged. Temporary mmc-* folders removed in tearDown.
"
Class {
	#name : 'MMCLayeredSummaryTextTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'model',
		'presenters'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> add: anEntityClass named: aName on: aFileName from: start to: end [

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
MMCLayeredSummaryTextTest >> buildFixture [
	"a/A.java (100 characters): class 1-100 and method 11-30. b/B.java (50): class 1-50."

	self writeText: (String new: 100 withAll: $a) to: 'a/A.java'.
	self writeText: (String new: 50 withAll: $b) to: 'b/B.java'.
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
		to: 50
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> newPresenter [
	"A not opened presenter on the fixture (showing a/A.java), closed in tearDown."

	self buildFixture.
	^ presenters add: (MMCCoveragePresenter forModel: model)
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> setUp [

	super setUp.
	folder := FileLocator temp
	          / ('mmc-layered-text-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference.
	presenters := OrderedCollection new
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> tearDown [
	"No window is opened by these tests; a window is nevertheless closed when a presenter has one. Only the temporary mmc-* folders are deleted."

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ].
			[
				each model ifNotNil: [ :aModel |
						aModel rootFolder ifNotNil: [ :root |
								| reference |
								reference := root asFileReference.
								(reference parent = FileLocator temp asFileReference and: [
									 reference basename beginsWith: 'mmc-' ]) ifTrue: [
									reference ensureDeleteAll ] ] ] ]
				on: Error
				do: [ :e | e return ] ].
	MMCColorSchemeRegistry removeFor: model.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testInventoryAndReadableFileGivesTwoLinesSeparatedByLf [

	| presenter lines |
	presenter := self newPresenter.
	lines := presenter layeredSummaryText lines.
	self assert: lines size equals: 2.
	self
		assert: lines first
		equals:
		'Layered coverage: fine 20.0 % | mean depth 1.20 | max depth 2 | surface 120 (1/2 files, uncomplete)'.
	self
		assert: lines second
		equals:
		'Current file: fine 20.0 % | mean depth 1.20 | max depth 2 | surface 120'.
	self
		assert: (presenter layeredSummaryText occurrencesOf: Character lf)
		equals: 1.
	self deny: (presenter layeredSummaryText includes: Character cr)
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testLayeredTextComputesNoCoverage [

	| presenter coverages before |
	presenter := self newPresenter.
	coverages := presenter modelFiles instVarNamed: 'coverages'.
	before := coverages associations.
	presenter layeredSummaryText.
	presenter layeredSummaryText.
	self
		assert: (presenter modelFiles instVarNamed: 'coverages')
		identicalTo: coverages.
	self assert: coverages size equals: 1.
	self assert: coverages associations equals: before.
	self deny: presenter modelFiles isComplete
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testLayeredTextIsStableBetweenCalls [

	| presenter first |
	presenter := self newPresenter.
	first := presenter layeredSummaryText.
	self assert: presenter layeredSummaryText equals: first
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testMultiFileExampleCurrentFileReferenceProfile [

	| profile |
	profile := (presenters add: MMCCoveragePresenter newMultiFileExample)
		           fileCoverage layerProfile.
	self assert: profile size equals: 103.
	self assert: profile segments size equals: 3.
	self
		assert:
		(profile segments collect: [ :each | each interval ]) asArray
		equals: {
				(1 to: 49).
				(50 to: 100).
				(101 to: 103) }.
	self
		assert: (profile segments collect: [ :each | each depth ]) asArray
		equals: #( 1 2 1 ).
	self
		assert: (profile segments collect: [ :each | each isFine ]) asArray
		equals: #( false true false ).
	self assert: profile totalSurface equals: 154.
	self assert: profile maxDepth equals: 2.
	self assert: profile fineCoveredSize equals: 51.
	self assert: profile finePercentage closeTo: 51 * 100.0 / 103.
	self
		assert: (profile finePercentage printShowingDecimalPlaces: 1)
		equals: '49.5'.
	self assert: profile meanDepth closeTo: 154 / 103.0.
	self
		assert:
		(profile fineSignificantPercentage printShowingDecimalPlaces: 2)
		equals: '47.69'
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testMultiFileExampleReferenceTexts [

	| presenter lines |
	presenter := presenters add: MMCCoveragePresenter newMultiFileExample.
	lines := presenter layeredSummaryText lines.
	self assert: lines size equals: 2.
	self
		assert: lines first
		equals:
		'Layered coverage: fine 49.5 % | mean depth 1.50 | max depth 2 | surface 154 (1/4 files, uncomplete)'.
	self
		assert: lines second
		equals:
		'Current file: fine 49.5 % | mean depth 1.50 | max depth 2 | surface 154'
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testNoInventoryAndUnreadableFileGivesAnEmptyText [

	| presenter |
	presenter := presenters add:
		             (MMCCoveragePresenter on:
			              MMCCoveragePresenter emptyCoverage).
	self assert: presenter modelFiles isNil.
	self assert: presenter layeredSummaryText equals: ''
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testNoInventoryGivesOnlyTheCurrentFileLine [

	| text |
	text := (presenters add: MMCCoveragePresenter newExample)
		        layeredSummaryText.
	self assert: (text beginsWith: 'Current file: fine ').
	self deny: (text includesSubstring: 'Layered coverage').
	self deny: (text includes: Character lf)
]

{ #category : 'tests - rows' }
MMCLayeredSummaryTextTest >> testRowsAgreeWithTheLayeredSummaryTextFigures [

	| presenter text |
	presenter := self newPresenter.
	text := presenter layeredSummaryText.
	presenter layeredSummaryRows do: [ :row |
			self assert: (text includesSubstring: 'fine ' , row second).
			self assert: (text includesSubstring: 'mean depth ' , row third).
			self assert: (text includesSubstring: 'max depth ' , row fourth).
			self assert: (text includesSubstring: 'surface ' , row fifth) ]
]

{ #category : 'tests - rows' }
MMCLayeredSummaryTextTest >> testRowsFollowTheComputedFilesAndTheCurrentFile [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (presenter modelFiles files detect: [ :each |
			 each basename = 'B.java' ]).
	self assert: presenter layeredSummaryRows equals: {
			#( 'Layered coverage' '46.7 %' '1.13' '2' '170' '2/2 (complete)' ).
			#( 'Current file' '100.0 %' '1.00' '1' '50' '' ) }
]

{ #category : 'tests - rows' }
MMCLayeredSummaryTextTest >> testRowsOfAnUnreadableCurrentFileHaveOnlyTheModelRow [

	| presenter |
	self
		add: FamixJavaClass
		named: 'Lost'
		on: 'gone/Lost.java'
		from: 1
		to: 10.
	presenter := presenters add: (MMCCoveragePresenter forModel: model).
	self
		assert: presenter layeredSummaryRows
		equals: { #( 'Layered coverage' '?' '?' '0' '0' '1/1 (complete)' ) }
]

{ #category : 'tests - rows' }
MMCLayeredSummaryTextTest >> testRowsOfTheInventoryAndReadableFileAreTheModelRowThenTheFileRow [

	| rows |
	rows := self newPresenter layeredSummaryRows.
	self assert: rows equals: {
			#( 'Layered coverage' '20.0 %' '1.20' '2' '120' '1/2 (uncomplete)' ).
			#( 'Current file' '20.0 %' '1.20' '2' '120' '' ) }
]

{ #category : 'tests - rows' }
MMCLayeredSummaryTextTest >> testRowsWithoutInventoryAndWithUnreadableFileAreEmpty [

	self
		assert: (presenters add:
				 (MMCCoveragePresenter on: MMCCoveragePresenter emptyCoverage))
				layeredSummaryRows
		equals: #(  )
]

{ #category : 'tests - rows' }
MMCLayeredSummaryTextTest >> testRowsWithoutInventoryHaveOnlyTheCurrentFileRow [

	| rows |
	rows := (presenters add: MMCCoveragePresenter newExample)
		        layeredSummaryRows.
	self assert: rows size equals: 1.
	self assert: rows first first equals: 'Current file'.
	self assert: rows first size equals: 6
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testSummaryTextIsUnchangedByTheLayeredText [

	| presenter before |
	presenter := self newPresenter.
	before := presenter summaryText.
	presenter layeredSummaryText.
	self assert: presenter summaryText equals: before.
	self deny: (before includesSubstring: 'Layered').
	self deny: (before includesSubstring: 'depth')
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testSummaryTextOfAPresenterWithoutInventoryIsUnchanged [

	| presenter before |
	presenter := presenters add: MMCCoveragePresenter newExample.
	before := presenter summaryText.
	presenter layeredSummaryText.
	self assert: presenter summaryText equals: before
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testTextFollowsTheComputedFilesAndTheCurrentFile [

	| presenter lines |
	presenter := self newPresenter.
	presenter showFile: (presenter modelFiles files detect: [ :each |
			 each basename = 'B.java' ]).
	lines := presenter layeredSummaryText lines.
	self
		assert: lines first
		equals:
		'Layered coverage: fine 46.7 % | mean depth 1.13 | max depth 2 | surface 170 (2/2 files, complete)'.
	self
		assert: lines second
		equals:
		'Current file: fine 100.0 % | mean depth 1.00 | max depth 1 | surface 50'
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> testUnreadableCurrentFileGivesOnlyTheModelLine [

	| presenter |
	self
		add: FamixJavaClass
		named: 'Lost'
		on: 'gone/Lost.java'
		from: 1
		to: 10.
	presenter := presenters add: (MMCCoveragePresenter forModel: model).
	self deny: presenter fileCoverage isReadable.
	self
		assert: presenter layeredSummaryText
		equals:
		'Layered coverage: fine ? | mean depth ? | max depth 0 | surface 0 (1/1 files, complete)'
]

{ #category : 'tests' }
MMCLayeredSummaryTextTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: aString utf8Encoded ]
]
