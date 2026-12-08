Class {
	#name : 'MMCComparisonColorPlanTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonColorPlanTest >> specsOf: aTheme [

	^ (MMCComparisonColorPlan for: self zoneFileComparison theme: aTheme)
		  decoratorSpecs
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> tearDown [
	"The palette is class side state: always back to the default one."

	MMCComparisonColorPlan resetPalette.
	super tearDown
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testConsecutiveSpecsTouchEachOtherExceptAroundTheNeutralSegment [

	| specs |
	specs := self specsOf: #light.
	1 to: specs size - 1 do: [ :index |
			| gap |
			gap := ((specs at: index + 1) at: #firstIndex)
			       - ((specs at: index) at: #endIndex).
			index = 9
				ifTrue: [ self assert: gap equals: 4 ]
				ifFalse: [ self assert: gap equals: 0 ] ]
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testDarkPaletteIsGreenBlueOrangeAndDarkerThanTheLightOne [

	#( #both #onlyA #onlyB ) do: [ :label |
			| light dark |
			light := MMCComparisonColorPlan colorForLabel: label theme: #light.
			dark := MMCComparisonColorPlan colorForLabel: label theme: #dark.
			self assert: dark notNil.
			self assert: dark luminance < light luminance.
			self deny: dark = light ].
	self assert:
		(MMCComparisonColorPlan colorForLabel: #both theme: #dark) green
		> (MMCComparisonColorPlan colorForLabel: #both theme: #dark) red.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #onlyA theme: #dark) blue
		> (MMCComparisonColorPlan colorForLabel: #onlyA theme: #dark) red.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #onlyB theme: #dark) red
		> (MMCComparisonColorPlan colorForLabel: #onlyB theme: #dark) blue
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testDefaultPaletteIsNewAtEachCall [

	self deny: MMCComparisonColorPlan defaultPalette
		== MMCComparisonColorPlan defaultPalette.
	self
		assert: MMCComparisonColorPlan defaultPalette
		equals: MMCComparisonColorPlan defaultPalette
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testFileWithoutAnyCoverageHasNoSpecButALegend [

	| plan |
	plan := MMCComparisonColorPlan
		        for: self emptyCoverageComparison
		        theme: #light.
	self assert: plan decoratorSpecs isEmpty.
	self assert: plan legendEntries size equals: 3
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testLegendFollowsTheTheme [

	| legend |
	legend := (MMCComparisonColorPlan
		           for: self zoneFileComparison
		           theme: #dark) legendEntries.
	self
		assert: (legend first at: #color)
		equals: (MMCComparisonColorPlan colorForLabel: #both theme: #dark)
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testLegendHasTheThreeNonNeutralLabels [

	| legend |
	legend := (MMCComparisonColorPlan
		           for: self zoneFileComparison
		           theme: #light) legendEntries.
	self
		assert: (legend collect: [ :each | each at: #label ]) asArray
		equals: #( #both #onlyA #onlyB ).
	self
		assert: (legend collect: [ :each | each at: #text ]) asArray
		equals:
		#( 'Covered in A and B' 'Covered only in A' 'Covered only in B' ).
	legend do: [ :each |
			self
				assert: (each at: #color)
				equals:
				(MMCComparisonColorPlan
					 colorForLabel: (each at: #label)
					 theme: #light) ]
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testLegendLabelsAreTheNonNeutralOnes [

	self
		assert:
			(MMCComparisonColorPlan legendLabels collect: [ :each | each key ])
				asArray
		equals: #( #both #onlyA #onlyB )
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testLightPaletteIsGreenBlueOrange [

	| both onlyA onlyB |
	both := MMCComparisonColorPlan colorForLabel: #both theme: #light.
	onlyA := MMCComparisonColorPlan colorForLabel: #onlyA theme: #light.
	onlyB := MMCComparisonColorPlan colorForLabel: #onlyB theme: #light.
	self assert: both green > both red.
	self assert: both green > both blue.
	self assert: onlyA blue > onlyA red.
	self assert: onlyA blue > onlyA green.
	self assert: onlyB red > onlyB green.
	self assert: onlyB green > onlyB blue
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testNeutralLabelHasNoColor [

	self assert:
		(MMCComparisonColorPlan colorForLabel: #neither theme: #light) isNil.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #neither theme: #dark) isNil.
	self assert:
		((MMCComparisonColorPlan for: self zoneFileComparison theme: #light)
			 colorForLabel: #neither) isNil.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #unknown theme: #light) isNil
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testNilFileGivesEmptyPlan [

	| plan |
	plan := MMCComparisonColorPlan for: nil theme: #light.
	self assert: plan segments isEmpty.
	self assert: plan decoratorSpecs isEmpty.
	self assert: plan legendEntries isEmpty
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testNotComparableFileGivesEmptyPlan [

	| plan |
	plan := MMCComparisonColorPlan
		        for: self unreadableAFileComparison
		        theme: #light.
	self assert: plan decoratorSpecs isEmpty.
	self assert: plan legendEntries isEmpty.
	plan := MMCComparisonColorPlan
		        for: self textsDifferFileComparison
		        theme: #dark.
	self assert: plan decoratorSpecs isEmpty.
	self assert: plan legendEntries isEmpty
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testReplacedPaletteHidesTheLabelsWithoutColor [
	"onlyB has no color in the custom palette: its segments are neutral, the others keep a spec."

	MMCComparisonColorPlan palette: (Dictionary new
			 at: #light put: (Dictionary new
					  at: #both put: Color red;
					  at: #onlyA put: Color blue;
					  yourself);
			 yourself).
	self assert: ((self specsOf: #light) allSatisfy: [ :each |
			 #( #both #onlyA ) includes: (each at: #label) ]).
	self assert:
		((MMCComparisonColorPlan for: self zoneFileComparison theme: #light)
			 legendEntries detect: [ :each | (each at: #label) = #onlyB ])
			notNil
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testReplacedPaletteIsUsed [
	"Only both (3 segments) and onlyA (4 segments) have a color."

	| palette |
	palette := Dictionary new
		           at: #light put: (Dictionary new
				            at: #both put: Color red;
				            at: #onlyA put: Color blue;
				            yourself);
		           yourself.
	MMCComparisonColorPlan palette: palette.
	self assert: MMCComparisonColorPlan palette identicalTo: palette.
	self
		assert: (MMCComparisonColorPlan colorForLabel: #both theme: #light)
		equals: Color red.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #onlyB theme: #light) isNil.
	self assert: (self specsOf: #light) size equals: 7
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testReplacedPaletteWithoutLightGivesNilForAnUnknownTheme [

	MMCComparisonColorPlan palette: (Dictionary new
			 at: #dark put: (Dictionary new
					  at: #both put: Color red;
					  yourself);
			 yourself).
	self
		assert: (MMCComparisonColorPlan colorForLabel: #both theme: #dark)
		equals: Color red.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #both theme: #sepia) isNil.
	self assert:
		(MMCComparisonColorPlan colorForLabel: #both theme: #light) isNil
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testResetPaletteRestoresTheDefaultColors [

	| default |
	default := MMCComparisonColorPlan colorForLabel: #both theme: #light.
	MMCComparisonColorPlan palette: (Dictionary new
			 at: #light put: (Dictionary new
					  at: #both put: Color red;
					  yourself);
			 yourself).
	self deny:
		(MMCComparisonColorPlan colorForLabel: #both theme: #light)
		= default.
	MMCComparisonColorPlan resetPalette.
	self
		assert: (MMCComparisonColorPlan colorForLabel: #both theme: #light)
		equals: default.
	self
		assert:
			(MMCComparisonColorPlan palette keys asSortedCollection: [ :a :b |
				 a <= b ]) asArray
		equals: #( #dark #light )
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testSingleSegmentFile [
	"abcdef covered on both sides: one both segment 1-6, end index 7."

	| specs |
	specs := (MMCComparisonColorPlan
		          for: self fullCoverageComparison
		          theme: #light) decoratorSpecs.
	self assert: specs size equals: 1.
	self assert: (specs first at: #label) equals: #both.
	self assert: (specs first at: #firstIndex) equals: 1.
	self assert: (specs first at: #endIndex) equals: 7
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testSpecsCarryThePaletteColorOfTheirLabel [

	(self specsOf: #light) do: [ :each |
			self
				assert: (each at: #color)
				equals:
				(MMCComparisonColorPlan
					 colorForLabel: (each at: #label)
					 theme: #light) ]
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testSpecsCoverEveryNonNeutralCharacterWithoutGapNorOverlap [
	"Raw sizes: both 7 + onlyA 14 + onlyB 11 = 32 characters, the 4 neither ones (29-32) are left out."

	| covered file nonNeutral |
	file := self zoneFileComparison.
	covered := OrderedCollection new.
	(self specsOf: #light) do: [ :each |
			(each at: #firstIndex) to: (each at: #endIndex) - 1 do: [ :index |
			covered add: index ] ].
	self assert: covered size equals: 32.
	self assert: covered asSet size equals: 32.
	nonNeutral := file bothSet union:
		              (file onlyASet union: file onlyBSet).
	self assert: nonNeutral size equals: 32.
	covered do: [ :index | self assert: (nonNeutral includes: index) ].
	self deny: (covered includes: 29).
	self deny: (covered includes: 32)
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testSpecsCoverTheNonNeutralSegments [

	| specs |
	specs := self specsOf: #light.
	self assert: specs size equals: 10.
	self
		assert: (specs collect: [ :each | each at: #label ]) asArray
		equals:
		#( #both #onlyA #both #onlyA #onlyB #onlyA #both #onlyA #onlyB
		   #onlyB )
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testSpecsFirstAndExclusiveEndIndexes [

	| specs |
	specs := self specsOf: #light.
	self
		assert: (specs collect: [ :each |
				 (each at: #firstIndex) -> (each at: #endIndex) ]) asArray
		equals: {
				(1 -> 5).
				(5 -> 7).
				(7 -> 8).
				(8 -> 14).
				(14 -> 20).
				(20 -> 22).
				(22 -> 24).
				(24 -> 28).
				(28 -> 29).
				(33 -> 37) }
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testThemeSelectsTheColors [

	| light dark |
	light := (MMCComparisonColorPlan
		          for: self zoneFileComparison
		          theme: #light) decoratorSpecs.
	dark := (MMCComparisonColorPlan
		         for: self zoneFileComparison
		         theme: #dark) decoratorSpecs.
	self assert: light size equals: dark size.
	self deny: (light first at: #color) = (dark first at: #color).
	self
		assert: (light first at: #firstIndex)
		equals: (dark first at: #firstIndex).
	self
		assert:
			(MMCComparisonColorPlan for: self zoneFileComparison theme: #dark)
				theme
		equals: #dark
]

{ #category : 'tests' }
MMCComparisonColorPlanTest >> testUnknownThemeFallsBackOnTheLightPalette [

	self
		assert: (MMCComparisonColorPlan colorForLabel: #both theme: #sepia)
		equals: (MMCComparisonColorPlan colorForLabel: #both theme: #light)
]
