"
Tests of MMCFlameLayout: the frames of the flame diagram, in lines (pure, no morph).
"
Class {
	#name : 'MMCFlameLayoutTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCFlameLayoutTest >> classWithTwoMethodsLayout [
	"ClassA 1-90 (lines 1-9), m1 11-30 (lines 2-3), m2 51-70 (lines 6-7)."

	^ self layoutOf: {
			  (self regionNamed: #ClassA from: 1 to: 90).
			  (self regionNamed: #m1 from: 11 to: 30).
			  (self regionNamed: #m2 from: 51 to: 70) }
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> entitiesAtLine: aLine in: aLayout [

	^ (aLayout framesAtLine: aLine) collect: [ :each | each entity ]
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> fillRegions: aCollection in: anInterval depth: aDepth random: aRandom [

	| position |
	position := anInterval first.
	[ position <= anInterval last ] whileTrue: [
			| length last |
			position := position + (aRandom nextInteger: 12) - 1.
			length := aRandom nextInteger: 90.
			last := position + length - 1 min: anInterval last.
			position <= last ifTrue: [
					aCollection add: (self
							 regionNamed: 'r' , (aCollection size + 1) printString
							 from: position
							 to: last).
					(aDepth < 3 and: [ last - position >= 4 ]) ifTrue: [
							self
								fillRegions: aCollection
								in: (position + 1 to: last - 1)
								depth: aDepth + 1
								random: aRandom ] ].
			position := last + 1 ]
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> frameOf: aName in: aLayout [

	^ aLayout frames detect: [ :each | each entity == aName ]
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> layoutOf: aCollection [
	"100 characters, 10 lines of 10 characters."

	^ MMCFlameLayout
		  profile:
		  (MMCLayerProfile forRegions: aCollection size: 100 text: nil)
		  lineCount: 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> layoutOf: aCollection size: anInteger lineLength: aLength [
	"A layout over anInteger characters cut into lines of aLength characters (headless: no morph, no font)."

	^ MMCFlameLayout
		  profile:
		  (MMCLayerProfile forRegions: aCollection size: anInteger text: nil)
		  lineCount: anInteger + aLength - 1 // aLength
		  lineOf: [ :position | position - 1 // aLength + 1 ]
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> randomRegionsSeed: aSeed [
	"Answer a collection of properly nested regions (siblings disjoint) over 1 to: 300, generated from a fixed seed."

	| random result |
	random := Random seed: aSeed.
	result := OrderedCollection new.
	self
		fillRegions: result
		in: (1 to: 300)
		depth: 0
		random: random.
	^ result
]

{ #category : 'helpers' }
MMCFlameLayoutTest >> regionNamed: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName asSymbol
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testBoundedFractionKeepsTheValuesInRange [

	#( #( 0.2 0.2 ) #( 0.65 0.65 ) #( 0.85 0.85 ) #( 0.5 0.5 ) ) do: [
			:each |
			self
				assert: (MMCFlameLayout boundedFraction: each first)
				equals: each second ]
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testBoundedFractionOfANonNumericValueFails [

	self should: [ MMCFlameLayout boundedFraction: 'abc' ] raise: Error
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testBoundedFractionOfNilIsTheDefault [

	self assert: (MMCFlameLayout boundedFraction: nil) equals: 0.65
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testBoundedFractionRaisesToTheMinimumAndLowersToTheMaximum [
	#( 0 0.01 -1 -0.5 ) do: [ :each |
		self assert: (MMCFlameLayout boundedFraction: each) equals: 0.05 ].
	#( 0.9 1 5 ) do: [ :each |
		self assert: (MMCFlameLayout boundedFraction: each) equals: 0.85 ].
	"Between the bounds: kept as is (0.1 and 0.2 were under the former minimum)"
	self assert: (MMCFlameLayout boundedFraction: 0.1) equals: 0.1.
	self assert: (MMCFlameLayout boundedFraction: 0.2) equals: 0.2
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testClassAloneIsOneFrameFromItsFirstToItsLastLine [

	| layout frame |
	layout := self layoutOf:
		          { (self regionNamed: #ClassA from: 1 to: 50) }.
	self assert: layout frames size equals: 1.
	self assert: layout columnCount equals: 1.
	frame := layout frames first.
	self assert: frame column equals: 1.
	self assert: frame firstLine equals: 1.
	self assert: frame lastLine equals: 5.
	self assert: frame entity equals: #ClassA.
	self assert: frame interval equals: (1 to: 50).
	self assert: frame lineCount equals: 5.
	self assert: frame characterCount equals: 50
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthIsAnIntegerRoundedDown [

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 100
				 columns: 3
				 minimum: 10
				 maximum: 100)
		equals: 33.
	self assert: (MMCFlameLayout
			 columnWidthFor: 100
			 columns: 3
			 minimum: 10
			 maximum: 100) isInteger.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 199
				 columns: 2
				 minimum: 10
				 maximum: 100)
		equals: 99
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testColumnWidthIsBoundedByTheMinimumAndMaximumColumnWidths [
	"Equal share of the width, never under the minimum nor over the maximum."
	| min max |
	min := MMCFlameLayout minimumColumnWidth.
	max := MMCFlameLayout maximumColumnWidth.
	self
		assert: (MMCFlameLayout columnWidthFor: 100000 columns: 2 minimum: min maximum: max)
		equals: max.
	self
		assert: (MMCFlameLayout columnWidthFor: 10 columns: 100 minimum: min maximum: max)
		equals: min.
	self
		assert: (MMCFlameLayout columnWidthFor: min * 10 columns: 10 minimum: min maximum: max)
		equals: min * 1
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthIsNeverOverTheMaximum [

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 1000
				 columns: 2
				 minimum: 30
				 maximum: 100)
		equals: 100
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthIsNeverUnderTheMinimum [
	"1000 / 50 = 20 is under the minimum of 30."

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 1000
				 columns: 50
				 minimum: 30
				 maximum: 100)
		equals: 30.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 0
				 columns: 3
				 minimum: 30
				 maximum: 100)
		equals: 30
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthIsTheEqualShareOfTheTotalWidth [

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 200
				 columns: 4
				 minimum: 20
				 maximum: 100)
		equals: 50.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 200
				 columns: 1
				 minimum: 20
				 maximum: 300)
		equals: 200
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthWhenShareEqualsTheBounds [

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 120
				 columns: 4
				 minimum: 30
				 maximum: 100)
		equals: 30.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 400
				 columns: 4
				 minimum: 30
				 maximum: 100)
		equals: 100.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 100
				 columns: 4
				 minimum: 25
				 maximum: 25)
		equals: 25
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthWithMinimumOverMaximumIsTheMinimum [
	"Defined behavior: the minimum wins."

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 1000
				 columns: 2
				 minimum: 60
				 maximum: 40)
		equals: 60.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 10
				 columns: 2
				 minimum: 60
				 maximum: 40)
		equals: 60
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testColumnWidthWithoutColumnIsTheMinimumAndDoesNotDivideByZero [

	self
		assert: (MMCFlameLayout
				 columnWidthFor: 500
				 columns: 0
				 minimum: 30
				 maximum: 100)
		equals: 30.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 0
				 columns: 0
				 minimum: 30
				 maximum: 100)
		equals: 30.
	self
		assert: (MMCFlameLayout
				 columnWidthFor: 500
				 columns: -2
				 minimum: 30
				 maximum: 100)
		equals: 30
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testDefaultColumnWidthFollowsTheFont [
	"13 pixels at the default font, scaled with the font."
	self
		assert: MMCFlameLayout defaultColumnWidth
		equals: (MMCFontMetrics scaled: 13).
	self assert: MMCFlameLayout defaultColumnWidth > 0
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testDefaultColumnWidthIsAboutAThirdOfTheFormerFortyAtTheDefaultFont [
	"40 px became 13 px at a font of 17 px: about a third, whatever the font."
	| former |
	former := MMCFontMetrics scaled: 40.
	self assert: MMCFlameLayout defaultColumnWidth * 3 >= (former - 3).
	self assert: MMCFlameLayout defaultColumnWidth * 3 <= (former + 3)
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testEffectiveFractionBoundsAnExplicitFraction [

	self assert: (MMCFlameLayout effectiveFraction: 0.4) equals: 0.4.
	self
		assert: (MMCFlameLayout effectiveFraction: 0.01)
		equals: MMCFlameLayout minimumFraction.
	self
		assert: (MMCFlameLayout effectiveFraction: 5)
		equals: MMCFlameLayout maximumFraction
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testEffectiveFractionOfNilIsNil [

	self assert: (MMCFlameLayout effectiveFraction: nil) isNil
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testEmptyFileHasNoFrameAndNoColumn [

	| layout |
	layout := self
		          layoutOf: { (self regionNamed: #ghost from: 1 to: 10) }
		          size: 0
		          lineLength: 10.
	self assert: layout frames isEmpty.
	self assert: layout columnCount equals: 0.
	self assert: layout lineCount equals: 1.
	self assert: (layout framesAtLine: 1) isEmpty.
	self assert: (layout deepestFrameAtLine: 1) isNil.
	self assert: (layout frameAt: 1 column: 1) isNil.
	self assert: (layout framesInColumn: 1) isEmpty
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFractionConstants [
	self assert: MMCFlameLayout minimumFraction equals: 0.05.
	self assert: MMCFlameLayout maximumFraction equals: 0.85.
	self assert: MMCFlameLayout defaultFraction equals: 0.65.
	self assert:
		MMCFlameLayout minimumFraction < MMCFlameLayout defaultFraction.
	self assert:
		MMCFlameLayout defaultFraction < MMCFlameLayout maximumFraction
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFrameAtLineAndColumn [

	| layout |
	layout := self classWithTwoMethodsLayout.
	self assert: (layout frameAt: 2 column: 1) entity equals: #ClassA.
	self assert: (layout frameAt: 3 column: 2) entity equals: #m1.
	self assert: (layout frameAt: 4 column: 2) isNil.
	self assert: (layout frameAt: 6 column: 3) isNil.
	self assert: (layout deepestFrameAtLine: 7) entity equals: #m2.
	self assert: (layout deepestFrameAtLine: 8) entity equals: #ClassA.
	self assert: (layout deepestFrameAtLine: 10) isNil
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFramesAreExactlyOnePerRegionAndNeverOverlapInAColumnOnRandomRegions [
	"Property over 100 pseudo-random (fixed seed) sets of properly nested regions: one frame per region, first <= last, columns match the profile bands, and in a column two frames only share their contact line."

	| profile |
	1 to: 100 do: [ :seed |
			| regions layout |
			regions := self randomRegionsSeed: seed.
			profile := MMCLayerProfile forRegions: regions size: 300 text: nil.
			layout := MMCFlameLayout
				          profile: profile
				          lineCount: 30
				          lineOf: [ :position | position - 1 // 10 + 1 ].
			self assert: layout columnCount equals: profile bandRows size.
			self assert: layout frames size equals: regions size.
			regions do: [ :region |
					self
						assert: (layout frames count: [ :each | each region == region ])
						equals: 1 ].
			layout frames do: [ :frame |
					self assert: frame firstLine <= frame lastLine.
					self assert: (frame firstLine between: 1 and: 30).
					self assert: (frame lastLine between: 1 and: 30).
					self assert: (frame column between: 1 and: layout columnCount) ].
			1 to: layout columnCount do: [ :column |
					| inColumn |
					inColumn := (layout framesInColumn: column) sorted: [ :a :b |
						            a interval first <= b interval first ].
					inColumn overlappingPairsDo: [ :a :b |
						self assert: a lastLine <= b firstLine ] ].
			1 to: 30 do: [ :line |
					(layout framesAtLine: line) overlappingPairsDo: [ :a :b |
						self assert: a column <= b column ] ] ]
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFramesAreSortedByColumnThenByFirstLine [

	| layout |
	layout := self classWithTwoMethodsLayout.
	self
		assert: (layout frames collect: [ :each | each entity ])
		equals: #( #ClassA #m1 #m2 ) asOrderedCollection asArray
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFramesAtLineAreOrderedByColumnWhateverTheInputOrder [

	| layout |
	layout := self layoutOf: {
			          (self regionNamed: #inner from: 41 to: 60).
			          (self regionNamed: #middle from: 21 to: 80).
			          (self regionNamed: #outer from: 1 to: 100) }.
	self
		assert: ((layout framesAtLine: 5) collect: [ :each | each column ])
		equals: #( 1 2 3 ).
	self
		assert: (self entitiesAtLine: 5 in: layout)
		equals: #( #outer #middle #inner )
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFramesAtLineAreOrderedFromTheLargestToTheSmallest [

	| layout |
	layout := self classWithTwoMethodsLayout.
	self
		assert: ((layout framesAtLine: 2) collect: [ :each | each entity ])
		equals: #( #ClassA #m1 ).
	self
		assert: ((layout framesAtLine: 4) collect: [ :each | each entity ])
		equals: #( #ClassA ).
	self assert: (layout framesAtLine: 10) isEmpty.
	self assert: (layout framesAtLine: 0) isEmpty.
	self assert: (layout framesAtLine: 11) isEmpty
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFramesOfAnEntityAnswersAllItsRegions [

	| layout frames |
	layout := self layoutOf: {
			          (self regionNamed: #twice from: 1 to: 20).
			          (self regionNamed: #twice from: 61 to: 80).
			          (self regionNamed: #once from: 31 to: 40) }.
	frames := layout framesOf: #twice.
	self assert: frames size equals: 2.
	self
		assert: (frames collect: [ :each | each firstLine ]) asArray
		equals: #( 1 7 ).
	self assert: (layout framesOf: #once) size equals: 1.
	self assert: (layout framesOf: #absent) isEmpty
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testFramesOfAnEntityComparesByIdentity [

	| layout |
	layout := self classWithTwoMethodsLayout.
	self assert: (layout framesOf: #m2) size equals: 1.
	self assert: (layout framesOf: #m2) first column equals: 2.
	self assert: (layout framesOf: #unknown) isEmpty.
	self assert: (layout framesInColumn: 2) size equals: 2
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleAtTheLeftEdgeGivesTheMaximumFraction [

	self
		assert:
		(MMCFlameLayout
			 fractionForHandleX: 0
			 widgetLeft: 0
			 widgetRight: 1000)
		closeTo: 0.85
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testHandleAtTheRightEdgeGivesTheMinimumFraction [
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 1000
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.05
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleFractionAcceptsFractionsAndFloatsAndRoundedPixels [
	"The result may be a Fraction (13/20 = 0.65 is false in Pharo): compare with a tolerance."

	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 350
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.65.
	self
		assert:
		(MMCFlameLayout
			 fractionForHandleX: 1 / 3
			 widgetLeft: 0
			 widgetRight: 1)
		closeTo: 2 / 3.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 333.3
				 widgetLeft: 0.0
				 widgetRight: 1000.0)
		closeTo: 0.6667.
	self
		assert:
		(MMCFlameLayout fractionForHandleX: 7 widgetLeft: 3 widgetRight: 13)
		closeTo: 0.6
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleFractionIsBoundedAndDecreasingOnFixedSeeds [
	"For 100 fixed seeds: whatever the widget, the fraction is in [0.2, 0.85], and the farther on the right the handle, the smaller the fraction (never greater)."

	1 to: 100 do: [ :seed |
			| random left width minimum previous |
			random := Random seed: seed.
			left := (random next * 400) floor - 200.
			width := (random next * 1500) floor + 1.
			minimum := (random next * 300) floor - 1.
			previous := nil.
			left - 100 to: left + width + 100 by: (width // 40 max: 1) do: [ :x |
					| fraction |
					fraction := MMCFlameLayout
						            fractionForHandleX: x
						            widgetLeft: left
						            widgetRight: left + width
						            textMinimum: minimum.
					self assert:
						fraction >= (MMCFlameLayout minimumFraction - 0.0000001).
					self assert:
						fraction <= (MMCFlameLayout maximumFraction + 0.0000001).
					previous ifNotNil: [
						self assert: fraction <= (previous + 0.0000001) ].
					previous := fraction ] ]
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleInTheMiddleGivesHalfTheWidth [

	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 500
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.5.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 150
				 widgetLeft: 100
				 widgetRight: 300)
		closeTo: 0.75
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleOnAnEmptyWidgetGivesTheDefaultFraction [

	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 50
				 widgetLeft: 100
				 widgetRight: 100)
		closeTo: 0.65.
	self
		assert:
		(MMCFlameLayout
			 fractionForHandleX: 50
			 widgetLeft: 100
			 widgetRight: 90)
		closeTo: 0.65
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testHandleOutsideOfTheWidgetIsBounded [
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: -500
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.85.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 5000
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.05.
	"Beyond the 0.95 position, the fraction is still the minimum"
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 970
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.05.
	"Between the bounds the handle position is followed"
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 900
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.1.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 100
				 widgetLeft: 0
				 widgetRight: 1000)
		closeTo: 0.85
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleWithTextMinimumInANarrowWidgetLeavesThePixelsToTheText [
	"Width 400: the diagram takes at most 250 px (0.625). Width 250: at most 100 px (0.4)."

	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 0
				 widgetLeft: 0
				 widgetRight: 400
				 textMinimum: 150)
		closeTo: 0.625.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 0
				 widgetLeft: 0
				 widgetRight: 250
				 textMinimum: 150)
		closeTo: 0.4.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 100
				 widgetLeft: 0
				 widgetRight: 250
				 textMinimum: 150)
		closeTo: 0.4.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 200
				 widgetLeft: 0
				 widgetRight: 250
				 textMinimum: 150)
		closeTo: 0.2
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testHandleWithTextMinimumKeepsThePixelsOfTheText [
	"Width 1000, minimum 150: the text keeps 150 px, so the diagram takes at most 850 px: exactly the maximum fraction 0.85 (not more)."
	#( 0 100 150 ) do: [ :x |
		self
			assert: (MMCFlameLayout
					 fractionForHandleX: x
					 widgetLeft: 0
					 widgetRight: 1000
					 textMinimum: 150)
			closeTo: 0.85 ].
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 300
				 widgetLeft: 0
				 widgetRight: 1000
				 textMinimum: 150)
		closeTo: 0.7.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 1000
				 widgetLeft: 0
				 widgetRight: 1000
				 textMinimum: 150)
		closeTo: 0.05
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testHandleWithTextMinimumUnderTheMinimumFractionIsTheMinimumFraction [
	"When the widget is so narrow that the text minimum leaves less than 0.05, the minimum fraction wins (the minimum is the floor)."
	#( 150 100 155 ) do: [ :right |
		self
			assert: (MMCFlameLayout
					 fractionForHandleX: 0
					 widgetLeft: 0
					 widgetRight: right
					 textMinimum: 150)
			closeTo: 0.05 ].
	"Above the minimum fraction, the room left by the text is followed"
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 0
				 widgetLeft: 0
				 widgetRight: 180
				 textMinimum: 150)
		closeTo: 30 / 180.
	self
		assert: (MMCFlameLayout
				 fractionForHandleX: 0
				 widgetLeft: 0
				 widgetRight: 0
				 textMinimum: 150)
		closeTo: 0.65
]

{ #category : 'tests - handle' }
MMCFlameLayoutTest >> testHandleWithoutTextMinimumIsTheSameAsAZeroMinimum [

	#( 0 100 500 900 1000 ) do: [ :x |
			self
				assert:
				(MMCFlameLayout
					 fractionForHandleX: x
					 widgetLeft: 0
					 widgetRight: 1000)
				closeTo: (MMCFlameLayout
						 fractionForHandleX: x
						 widgetLeft: 0
						 widgetRight: 1000
						 textMinimum: 0) ]
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testLayoutOfAGeometryHasTheSameFrames [

	| geometry layout |
	geometry := MMCLayerGeometry
		            profile: (MMCLayerProfile
				             forRegions: {
						             (self regionNamed: #ClassA from: 1 to: 90).
						             (self regionNamed: #m1 from: 11 to: 30) }
				             size: 100
				             text: nil)
		            lineCount: 10
		            lineOf: [ :position | position - 1 // 10 + 1 ]
		            lineHeight: 10
		            bandWidth: 8.
	layout := MMCFlameLayout for: geometry.
	self assert: layout frames size equals: geometry rectangles size.
	self assert: layout columnCount equals: geometry bandCount.
	self assert: layout lineCount equals: 10
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testLeafFlagIsTheProfileOne [

	| layout |
	layout := self classWithTwoMethodsLayout.
	self deny: (self frameOf: #ClassA in: layout) isLeaf.
	self assert: (self frameOf: #m1 in: layout) isLeaf.
	self assert: (self frameOf: #m2 in: layout) isLeaf
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testLineCountIsAtLeastOne [

	| layout |
	layout := MMCFlameLayout
		          profile:
		          (MMCLayerProfile forRegions: #(  ) size: 0 text: nil)
		          lineCount: 0
		          lineOf: [ :position | 1 ].
	self assert: layout lineCount equals: 1.
	self assert: layout frames isEmpty
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testMaximumColumnWidthIsThreeTimesTheDefault [
	self
		assert: MMCFlameLayout maximumColumnWidth
		equals: 3 * MMCFlameLayout defaultColumnWidth.
	self assert:
		MMCFlameLayout minimumColumnWidth < MMCFlameLayout defaultColumnWidth.
	self assert:
		MMCFlameLayout defaultColumnWidth < MMCFlameLayout maximumColumnWidth
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testMethodsAreNextToTheClassAndShareTheSecondColumn [

	| layout |
	layout := self classWithTwoMethodsLayout.
	self assert: layout columnCount equals: 2.
	self assert: layout frames size equals: 3.
	self assert: (self frameOf: #ClassA in: layout) column equals: 1.
	self assert: (self frameOf: #m1 in: layout) column equals: 2.
	self assert: (self frameOf: #m2 in: layout) column equals: 2.
	self assert: (self frameOf: #m1 in: layout) firstLine equals: 2.
	self assert: (self frameOf: #m1 in: layout) lastLine equals: 3.
	self assert: (self frameOf: #m2 in: layout) firstLine equals: 6.
	self assert: (self frameOf: #m2 in: layout) lastLine equals: 7
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testMinimumColumnWidthIsHalfTheDefaultAndNeverUnderFourPixels [
	self
		assert: MMCFlameLayout minimumColumnWidth
		equals: (MMCFlameLayout defaultColumnWidth // 2 max: 4).
	self assert: MMCFlameLayout minimumColumnWidth >= 4.
	self assert:
		MMCFlameLayout minimumColumnWidth <= MMCFlameLayout defaultColumnWidth
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testMinimumFractionIsFivePercent [
	self assert: MMCFlameLayout minimumFraction equals: 0.05
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testMinimumNameColumnWidthIsTheFontHeightAndTwoPixels [
	self
		assert: (MMCFlameLayout minimumNameColumnWidthForFontHeight: 17)
		equals: 19.
	self
		assert: (MMCFlameLayout minimumNameColumnWidthForFontHeight: 0)
		equals: 2.
	self
		assert: (MMCFlameLayout minimumNameColumnWidthForFontHeight: 30)
		equals: 32
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testNaturalRulerWidthIsTheColumnsPlusTheHandleAndThePadding [

	self
		assert: (MMCFlameLayout
				 naturalRulerWidthFor: 3
				 columnWidth: 40
				 handle: 6
				 padding: 4)
		equals: 130.
	self
		assert: (MMCFlameLayout
				 naturalRulerWidthFor: 0
				 columnWidth: 40
				 handle: 6
				 padding: 4)
		equals: 10
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRegionBeyondTheLastLineIsClampedToTheLineCount [

	| layout |
	layout := MMCFlameLayout
		          profile: (MMCLayerProfile
				           forRegions:
				           { (self regionNamed: #ClassA from: 1 to: 90) }
				           size: 100
				           text: nil)
		          lineCount: 4
		          lineOf: [ :position | position - 1 // 10 + 1 ].
	self assert: layout frames first lastLine equals: 4
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRegionOutsideTheTextIsIgnored [

	| layout |
	layout := self layoutOf: {
			          (self regionNamed: #inside from: 1 to: 50).
			          (self regionNamed: #beyond from: 150 to: 200).
			          (self regionNamed: #before from: -9 to: 0).
			          (self regionNamed: #empty from: 5 to: 4) }.
	self assert: layout frames size equals: 1.
	self assert: layout frames first entity equals: #inside.
	self assert: (layout framesOf: #beyond) isEmpty.
	self assert: (layout framesOf: #before) isEmpty.
	self assert: (layout framesOf: #empty) isEmpty
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRegionPartlyOutsideTheTextIsClamped [

	| layout frame |
	layout := self layoutOf: {
			          (self regionNamed: #overflow from: 91 to: 250).
			          (self regionNamed: #underflow from: -5 to: 12) }.
	frame := self frameOf: #overflow in: layout.
	self assert: frame firstLine equals: 10.
	self assert: frame lastLine equals: 10.
	self assert: frame interval equals: (91 to: 100).
	self
		assert: (self frameOf: #underflow in: layout) firstLine
		equals: 1
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRegionSmallerThanALineTakesTheWholeLine [

	| layout frame |
	layout := self layoutOf: {
			          (self regionNamed: #ClassA from: 1 to: 90).
			          (self regionNamed: #tiny from: 43 to: 45) }.
	frame := self frameOf: #tiny in: layout.
	self assert: frame firstLine equals: 5.
	self assert: frame lastLine equals: 5.
	self assert: frame lineCount equals: 1
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRegionsTouchingOnALineShareTheColumnAndTheLastOneIsOnTop [

	| layout |
	layout := self layoutOf: {
			          (self regionNamed: #ClassA from: 1 to: 90).
			          (self regionNamed: #m1 from: 11 to: 29).
			          (self regionNamed: #m2 from: 30 to: 50) }.
	self assert: layout columnCount equals: 2.
	self assert: (self frameOf: #m1 in: layout) lastLine equals: 3.
	self assert: (self frameOf: #m2 in: layout) firstLine equals: 3.
	self
		assert: ((layout framesAtLine: 3) collect: [ :each | each entity ])
		equals: #( #ClassA #m1 #m2 ).
	self assert: (layout frameAt: 3 column: 2) entity equals: #m2.
	self assert: (layout deepestFrameAtLine: 3) entity equals: #m2.
	"The touching frames are also drawn side by side (sub-slots, see MMCFlameSubSlotTest); the enclosing class keeps the whole column."
	self assert: (self frameOf: #m1 in: layout) subSlot equals: 0.
	self assert: (self frameOf: #m1 in: layout) subSlotCount equals: 2.
	self assert: (self frameOf: #m2 in: layout) subSlot equals: 1.
	self assert: (self frameOf: #m2 in: layout) subSlotCount equals: 2.
	self
		assert: (self frameOf: #ClassA in: layout) subSlotCount
		equals: 1
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testRulerWidthAtTheMaximumFractionIsEightyFivePercent [

	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: 0.85
				 columns: 2
				 columnMinimum: 20
				 textMinimum: 100
				 chrome: 10)
		equals: 850.
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: 1
				 columns: 2
				 columnMinimum: 20
				 textMinimum: 100
				 chrome: 10)
		equals: 850
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRulerWidthAtTheMinimumFractionIsFivePercent [
	"The minimum fraction is 5 percent: 50 pixels of 1000 (more is only given by the columns). An explicit 0.2 is no more the minimum."
	#( 0.05 0 ) do: [ :fraction |
		self
			assert: (MMCFlameLayout
					 rulerWidthFor: 1000
					 fraction: fraction
					 columns: 1
					 columnMinimum: 20
					 textMinimum: 150
					 chrome: 10)
			equals: 50 ].
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: 0.2
				 columns: 1
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 200.
	"Columns that need more than 5 percent win over the fraction"
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: 0.05
				 columns: 5
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 5 * 20 + 10
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRulerWidthAutomaticDoesNotDependOnTheWidthWhenItFits [
	#( 2000 1200 ) do: [ :width |
		self
			assert: (MMCFlameLayout
					 rulerWidthFor: width
					 fraction: nil
					 columns: 3
					 columnMinimum: 6
					 textMinimum: 150
					 chrome: 10)
			equals: 3 * MMCFlameLayout defaultColumnWidth + 10 ]
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRulerWidthAutomaticIsCappedToLeaveTheTextItsMinimum [
	"Many columns at the default width (13 px) do not fit in 400 pixels: the text keeps its 150 pixels."
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 400
				 fraction: nil
				 columns: 60
				 columnMinimum: 2
				 textMinimum: 150
				 chrome: 10)
		equals: 250
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testRulerWidthAutomaticIsNeverLessThanTheColumnsAtTheirMinimum [
	"The cap (300 - 150) is under what the columns need at their minimum (10 x 20 + 10): the floor wins."

	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 300
				 fraction: nil
				 columns: 10
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 210
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testRulerWidthGivesThePriorityToTheColumnMinimum [
	"10 columns of 40 and a chrome of 8 need 408 px, over the 20 % (200) and over what the text leaves (300 - 150 = 150)."

	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: 0.2
				 columns: 10
				 columnMinimum: 40
				 textMinimum: 150
				 chrome: 8)
		equals: 408.
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 300
				 fraction: 0.85
				 columns: 10
				 columnMinimum: 40
				 textMinimum: 150
				 chrome: 8)
		equals: 408
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testRulerWidthLeavesTheMinimumToTheText [
	"85 % of 800 is 680, but the text keeps 150 (explicit, so scale independent): 650."

	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 800
				 fraction: 0.85
				 columns: 2
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 650.
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 800
				 fraction: 0.85
				 columns: 2
				 columnMinimum: 20
				 textMinimum: 300
				 chrome: 10)
		equals: 500
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testRulerWidthOfAnEmptyWidget [
	"Total width 0: the text minimum would give a negative width; the columns need at least the chrome."

	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 0
				 fraction: 0.65
				 columns: 0
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 10.
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 0
				 fraction: 0.65
				 columns: 3
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 70.
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 0
				 fraction: 0.65
				 columns: 0
				 columnMinimum: 0
				 textMinimum: 0
				 chrome: 0)
		equals: 0
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testRulerWidthWithTheDefaultFraction [
	"A nil fraction (automatic) gives the natural width (columns at the default width plus the chrome), an explicit one its share of the width."
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: nil
				 columns: 2
				 columnMinimum: 6
				 textMinimum: 150
				 chrome: 10)
		equals: 2 * MMCFlameLayout defaultColumnWidth + 10.
	"A column minimum over the default width (20 > 13) is a floor: the ruler is never narrower than its columns need."
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: nil
				 columns: 2
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: (2 * MMCFlameLayout defaultColumnWidth + 10 max: 2 * 20 + 10).
	self
		assert: (MMCFlameLayout
				 rulerWidthFor: 1000
				 fraction: 0.65
				 columns: 2
				 columnMinimum: 20
				 textMinimum: 150
				 chrome: 10)
		equals: 650
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testTextWithoutLineBreakIsOneLineAndAllFramesCoverIt [

	| layout |
	layout := MMCFlameLayout
		          profile: (MMCLayerProfile
				           forRegions: {
						           (self regionNamed: #Class from: 1 to: 50).
						           (self regionNamed: #method from: 10 to: 20) }
				           size: 50
				           text: nil)
		          lineCount: 1
		          lineOf: [ :position | 1 ].
	self assert: layout lineCount equals: 1.
	self assert: layout columnCount equals: 2.
	layout frames do: [ :each |
			self assert: each firstLine equals: 1.
			self assert: each lastLine equals: 1 ].
	self
		assert: (self entitiesAtLine: 1 in: layout)
		equals: #( #Class #method ).
	self assert: (layout deepestFrameAtLine: 1) entity equals: #method
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testThreeLevelsGiveThreeColumnsOrderedFromTheOutermost [

	| layout |
	layout := self
		          layoutOf: {
				          (self regionNamed: #outer from: 1 to: 100).
				          (self regionNamed: #middle from: 21 to: 80).
				          (self regionNamed: #inner from: 41 to: 60) }
		          size: 100
		          lineLength: 10.
	self assert: layout columnCount equals: 3.
	self assert: (self frameOf: #outer in: layout) column equals: 1.
	self assert: (self frameOf: #middle in: layout) column equals: 2.
	self assert: (self frameOf: #inner in: layout) column equals: 3.
	self
		assert: (self entitiesAtLine: 5 in: layout)
		equals: #( #outer #middle #inner ).
	self
		assert: (self entitiesAtLine: 3 in: layout)
		equals: #( #outer #middle ).
	self assert: (layout deepestFrameAtLine: 5) entity equals: #inner.
	self assert: (layout deepestFrameAtLine: 3) entity equals: #middle.
	self assert: (layout deepestFrameAtLine: 1) entity equals: #outer
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testTwoRegionsTouchingOnALineAreNotOverlappingTheNextLine [

	| layout |
	layout := self layoutOf: {
			          (self regionNamed: #Class from: 1 to: 100).
			          (self regionNamed: #a from: 11 to: 35).
			          (self regionNamed: #b from: 36 to: 60) }.
	self
		assert: (self entitiesAtLine: 3 in: layout)
		equals: #( #Class #a ).
	self
		assert: (self entitiesAtLine: 4 in: layout)
		equals: #( #Class #a #b ).
	self assert: (layout frameAt: 4 column: 2) entity equals: #b.
	self
		assert: (self entitiesAtLine: 5 in: layout)
		equals: #( #Class #b ).
	self assert: (layout frameAt: 4 column: 1) entity equals: #Class
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testTwoSiblingMethodsShareTheSameColumnWithoutOverlap [

	| layout first second |
	layout := self
		          layoutOf: {
				          (self regionNamed: #Class from: 1 to: 300).
				          (self regionNamed: #first from: 21 to: 60).
				          (self regionNamed: #second from: 101 to: 160) }
		          size: 300
		          lineLength: 10.
	first := self frameOf: #first in: layout.
	second := self frameOf: #second in: layout.
	self assert: first column equals: 2.
	self assert: second column equals: 2.
	self assert: layout columnCount equals: 2.
	self assert: first lastLine < second firstLine.
	self
		assert:
		((layout framesInColumn: 2) collect: [ :each | each entity ])
		equals: #( #first #second ).
	self assert: (layout frameAt: 8 column: 2) isNil
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testUserExampleClassAndMethodAreAdjacentColumns [
	"A class on lines 13..25 is column 1; its method on lines 15..20 is column 2, next to it."

	| layout class method |
	layout := self
		          layoutOf: {
				          (self regionNamed: #Class from: 125 to: 245).
				          (self regionNamed: #method from: 145 to: 195) }
		          size: 300
		          lineLength: 10.
	class := self frameOf: #Class in: layout.
	method := self frameOf: #method in: layout.
	self assert: layout lineCount equals: 30.
	self assert: layout columnCount equals: 2.
	self assert: class column equals: 1.
	self assert: class firstLine equals: 13.
	self assert: class lastLine equals: 25.
	self assert: method column equals: 2.
	self assert: method firstLine equals: 15.
	self assert: method lastLine equals: 20.
	self assert: (layout frameAt: 17 column: 1) equals: class.
	self assert: (layout frameAt: 17 column: 2) equals: method.
	self assert: (layout frameAt: 22 column: 2) isNil
]

{ #category : 'tests' }
MMCFlameLayoutTest >> testVerticalNamesAreOmittedInTheDefaultColumnWidth [
	"At the default font (17 px) the default column (13 px) is narrower than a vertical name needs (19 px): names appear only when the user widens the columns."
	self assert: (MMCFlameLayout defaultColumnWidth
		< (MMCFlameLayout minimumNameColumnWidthForFontHeight: 17))
]

{ #category : 'tests - width' }
MMCFlameLayoutTest >> testWidthPropertiesOnFixedSeeds [
	"100 fixed seeds: the ruler never takes more than total - textMinimum (the text keeps its minimum) unless the columns need it, and the column width stays within [minimum, maximum]."

	1 to: 100 do: [ :seed |
			| random between total fraction columns minimum maximum textMinimum chrome ruler column label |
			random := Random seed: seed.
			between := [ :low :high |
			           low - 1 + (random nextInteger: high - low + 1) ].
			total := between value: 0 value: 2000.
			fraction := (between value: 0 value: 120) / 100.
			columns := between value: 0 value: 30.
			minimum := between value: 10 value: 50.
			maximum := minimum + (between value: -20 value: 180).
			textMinimum := between value: 0 value: 400.
			chrome := between value: 0 value: 20.
			label := 'seed ' , seed printString.
			ruler := MMCFlameLayout
				         rulerWidthFor: total
				         fraction: fraction
				         columns: columns
				         columnMinimum: minimum
				         textMinimum: textMinimum
				         chrome: chrome.
			self
				assert: (ruler <= (total - textMinimum) or: [
						 ruler = (columns * minimum + chrome) ])
				description: label.
			column := MMCFlameLayout
				          columnWidthFor: ruler - chrome
				          columns: columns
				          minimum: minimum
				          maximum: maximum.
			self assert: column >= minimum description: label.
			self assert: column <= (maximum max: minimum) description: label ]
]
