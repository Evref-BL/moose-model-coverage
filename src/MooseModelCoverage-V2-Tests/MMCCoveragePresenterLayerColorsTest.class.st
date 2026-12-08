"
Logic tests (no window, no World) of layerTintColorFor:, layerUnderlineColorFor: and layerEmphasisIntervalsOf: on a not opened presenter.
"
Class {
	#name : 'MMCCoveragePresenterLayerColorsTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'model',
		'entities',
		'presenters'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'fixture' }
MMCCoveragePresenterLayerColorsTest >> add: anEntityClass named: aName on: aFileName from: start to: end [
	"Add to the model an entity (kept in entities) with an indexed file anchor."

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
	entities at: aName put: entity.
	^ entity
]

{ #category : 'fixture' }
MMCCoveragePresenterLayerColorsTest >> buildFixture [
	"a/A.java (100 chars) holds the method onlyInA (1-50). b/B.java (120 chars) holds the class ClassB (1-90) with the method methodB (10-40), that is 90 characters covered, 31 once the class is hidden. The types are Class and Method."

	self writeText: (String new: 100 withAll: $x) to: 'a/A.java'.
	self writeText: (String new: 120 withAll: $y) to: 'b/B.java'.
	self
		add: FamixJavaMethod
		named: 'onlyInA'
		on: 'a/A.java'
		from: 1
		to: 50.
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

{ #category : 'fixture' }
MMCCoveragePresenterLayerColorsTest >> newPresenterOnB [
	"A not opened presenter on the fixture, showing b/B.java; closed in tearDown."

	| presenter |
	self buildFixture.
	presenter := presenters add: (MMCCoveragePresenter forModel: model).
	presenter showFile: (presenter modelFiles files detect: [ :each |
			 each basename = 'B.java' ]).
	^ presenter
]

{ #category : 'fixture' }
MMCCoveragePresenterLayerColorsTest >> setUp [
	"A temporary folder, an empty FamixJava model rooted in it, no presenter."

	super setUp.
	folder := FileLocator temp
	          / ('mmc-hidden-presenter-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference.
	entities := Dictionary new.
	presenters := OrderedCollection new
]

{ #category : 'fixture' }
MMCCoveragePresenterLayerColorsTest >> tearDown [

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ] ].
	MMCColorSchemeRegistry removeFor: model.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testCoveredTintUsesTheHeatColorOfItsDepth [

	| presenter color |
	presenter := self newPresenterOnB.
	1 to: 8 do: [ :depth |
			color := presenter layerTintColorFor:
				         (self tintAtDepth: depth fine: false).
			self
				assert: color red
				closeTo: (presenter heatColorForDepth: depth) red.
			self
				assert: color green
				closeTo: (presenter heatColorForDepth: depth) green.
			self
				assert: color blue
				closeTo: (presenter heatColorForDepth: depth) blue ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testDepthZeroTintHasTheUncoveredColorWithAlpha035 [

	| presenter color |
	presenter := self newPresenterOnB.
	color := presenter layerTintColorFor:
		         (self tintAtDepth: 0 fine: false).
	self assert: (color alpha - 0.35) abs < 0.01.
	self assert: color red closeTo: presenter palette uncoveredColor red.
	self
		assert: color green
		closeTo: presenter palette uncoveredColor green.
	self
		assert: color blue
		closeTo: presenter palette uncoveredColor blue
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testEmphasisIntervalsAreEmptyWithoutEntity [

	| presenter |
	presenter := self newPresenterOnB.
	presenter selectLayersTab.
	self assert: presenter layersPresenter geometry notNil.
	self
		assert: (presenter layerEmphasisIntervalsOf: nil) asArray
		equals: #(  )
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testEmphasisIntervalsAreEmptyWithoutGeometry [

	| presenter |
	presenter := self newPresenterOnB.
	self assert: presenter layersPresenter geometry isNil.
	self
		assert:
		(presenter layerEmphasisIntervalsOf: (entities at: 'methodB'))
			asArray
		equals: #(  )
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testEmphasisIntervalsAreSortedByStart [

	| presenter starts |
	presenter := self newPresenterOnB.
	presenter selectLayersTab.
	starts := (presenter layerEmphasisIntervalsOf:
		           (entities at: 'ClassB')) collect: [ :each | each first ].
	self assert: starts asArray equals: starts asArray sort
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testEmphasisIntervalsOfAnEntityOfAnotherFileAreEmpty [

	| presenter |
	presenter := self newPresenterOnB.
	presenter selectLayersTab.
	self
		assert:
		(presenter layerEmphasisIntervalsOf: (entities at: 'onlyInA'))
			asArray
		equals: #(  )
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testEmphasisIntervalsOfAnEntityWithRegions [

	| presenter |
	presenter := self newPresenterOnB.
	presenter selectLayersTab.
	self
		assert:
		(presenter layerEmphasisIntervalsOf: (entities at: 'ClassB'))
			asArray
		equals: { (1 to: 90) }.
	self
		assert:
		(presenter layerEmphasisIntervalsOf: (entities at: 'methodB'))
			asArray
		equals: { (10 to: 40) }
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testFineTintIsMoreOpaqueThanACoarseOneOfTheSameDepth [

	| presenter fine coarse |
	presenter := self newPresenterOnB.
	fine := presenter layerTintColorFor: (self tintAtDepth: 2 fine: true).
	coarse := presenter layerTintColorFor:
		          (self tintAtDepth: 2 fine: false).
	self assert: fine alpha > coarse alpha.
	self assert: (coarse alpha - 0.35) abs < 0.01.
	self assert: (fine alpha - 0.6) abs < 0.01
]

{ #category : 'tests' }
MMCCoveragePresenterLayerColorsTest >> testUnderlineColorIsTheTextColorOfThePaletteWithAlpha075 [

	| presenter color |
	presenter := self newPresenterOnB.
	color := presenter layerUnderlineColorFor:
		         (self tintAtDepth: 1 fine: true).
	self assert: (color alpha - 0.75) abs < 0.01.
	self assert: color red closeTo: presenter palette textColor red.
	self assert: color blue closeTo: presenter palette textColor blue
]

{ #category : 'helpers' }
MMCCoveragePresenterLayerColorsTest >> tintAtDepth: aDepth fine: aBoolean [

	^ MMCLayerTint
		  interval: (1 to: 5)
		  depth: aDepth
		  isFine: aBoolean
		  entity: nil
]

{ #category : 'fixture' }
MMCCoveragePresenterLayerColorsTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :s | s nextPutAll: aString utf8Encoded ].
	^ ref
]
