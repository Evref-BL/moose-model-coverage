"
Logic tests of MMCLayerGeometry on small synthetic profiles of 100 characters cut in 10 lines of 10 characters (line height 10 px, band width 8 px). No Morph, no window, no World, no font.
"
Class {
	#name : 'MMCLayerGeometryTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'fixtures' }
MMCLayerGeometryTest >> classAloneRegions [
	"ClassA 1-50 (lines 1 to 5)."

	^ { (self regionNamed: #ClassA from: 1 to: 50) }
]

{ #category : 'fixtures' }
MMCLayerGeometryTest >> classWithTwoMethodsRegions [
	"ClassA 1-90 (lines 1-9), m1 11-30 (lines 2-3), m2 51-70 (lines 6-7)."

	^ {
		  (self regionNamed: #ClassA from: 1 to: 90).
		  (self regionNamed: #m1 from: 11 to: 30).
		  (self regionNamed: #m2 from: 51 to: 70) }
]

{ #category : 'fixtures' }
MMCLayerGeometryTest >> geometryOf: aCollection [
	"100 characters, 10 lines of 10 characters, line height 10, band width 8."

	^ MMCLayerGeometry
		  profile:
		  (MMCLayerProfile forRegions: aCollection size: 100 text: nil)
		  lineCount: 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
		  lineHeight: 10
		  bandWidth: 8
]

{ #category : 'fixtures' }
MMCLayerGeometryTest >> rectOf: aName in: aGeometry [

	^ aGeometry rectangles detect: [ :each | each entity = aName ]
]

{ #category : 'fixtures' }
MMCLayerGeometryTest >> regionNamed: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName asSymbol
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testBandCountIsTheNumberOfBandRows [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self
		assert: geometry bandCount
		equals: geometry profile bandRows size.
	self assert: geometry bandCount equals: 3
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testBandCountOfClassAloneIsOne [

	self
		assert: (self geometryOf: self classAloneRegions) bandCount
		equals: 1
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testBandCountOfClassWithTwoMethodsIsTwo [

	self
		assert: (self geometryOf: self classWithTwoMethodsRegions) bandCount
		equals: 2
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testClassAloneRectangleBounds [

	| rect |
	rect := self
		        rectOf: #ClassA
		        in: (self geometryOf: self classAloneRegions).
	self assert: rect bounds equals: (0 @ 0 extent: 8 @ 50).
	self assert: rect row equals: 1.
	self assert: rect depth equals: 1.
	self assert: rect interval equals: (1 to: 50)
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testColorBlockReceivesTheRegionAndTheRow [

	| geometry calls |
	calls := OrderedCollection new.
	geometry := self geometryOf: self threeLevelsRegions.
	geometry colorBlock: [ :region :row |
			calls add: region entity -> row.
			{
				Color red.
				Color green.
				Color blue } at: row ].
	geometry rectangles.
	self assert: calls size equals: 3.
	self assert: (calls includes: #ClassA -> 1).
	self assert: (calls includes: #m -> 2).
	self assert: (calls includes: #inner -> 3).
	self
		assert: (self rectOf: #ClassA in: geometry) color
		equals: Color red.
	self
		assert: (self rectOf: #m in: geometry) color
		equals: Color green.
	self
		assert: (self rectOf: #inner in: geometry) color
		equals: Color blue
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testEmptyProfileHasNoBandAndOnlyTheHeatWidth [

	| geometry |
	geometry := self geometryOf: #(  ).
	self assert: geometry bandCount equals: 0.
	self assert: geometry totalWidth equals: 8.
	self assert: geometry rectangles isEmpty.
	self assert: geometry heatRectangles isEmpty.
	self assert: geometry heatBandLeft equals: 0.
	self assert: (geometry rectangleAt: 3 @ 3) isNil.
	self assert: (geometry regionAt: 3 @ 3) isNil.
	self assert: (geometry heatRectangleAt: 3 @ 3) isNil.
	self assert: geometry totalHeight equals: 100
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFileOfASingleLine [

	| geometry rect |
	geometry := MMCLayerGeometry
		            profile: (MMCLayerProfile
				             forRegions:
				             { (self regionNamed: #ClassA from: 1 to: 5) }
				             size: 5
				             text: nil)
		            lineCount: 1
		            lineOf: [ :position | 1 ]
		            lineHeight: 12
		            bandWidth: 6.
	geometry fitHeight: 3.
	self assert: geometry pixelsPerLine equals: 3.
	rect := self rectOf: #ClassA in: geometry.
	self assert: rect bounds equals: (0 @ 0 extent: 6 @ 3).
	self assert: geometry totalHeight equals: 3.
	self assert: geometry totalWidth equals: 12.
	self assert: geometry heatRectangles size equals: 1.
	self
		assert: geometry heatRectangles first bounds
		equals: (6 @ 0 extent: 6 @ 3)
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightAfterTheFirstRequestIsRefused [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry rectangles.
	self should: [ geometry fitHeight: 50 ] raise: AssertionFailure
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightDividesTheHeightByTheLineCount [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 50.
	self assert: geometry pixelsPerLine equals: 5.
	self assert: geometry totalHeight equals: 50
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightIsAtLeastOnePixelPerLine [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 5.
	self assert: geometry pixelsPerLine equals: 1.
	self assert: geometry totalHeight equals: 10.
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 0.
	self assert: geometry pixelsPerLine equals: 1
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightIsAtMostTheLineHeight [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 100000.
	self assert: geometry pixelsPerLine equals: 10.
	self assert: geometry totalHeight equals: 100
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightOfASingleLineFileIsBoundedByTheLineHeight [

	| geometry |
	geometry := MMCLayerGeometry
		            profile:
		            (MMCLayerProfile forRegions: #(  ) size: 5 text: nil)
		            lineCount: 1
		            lineOf: [ :position | 1 ]
		            lineHeight: 12
		            bandWidth: 6.
	geometry fitHeight: 500.
	self assert: geometry pixelsPerLine equals: 12
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightRoundsDownToWholePixels [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 59.
	self assert: geometry pixelsPerLine equals: 5.
	self assert: geometry totalHeight equals: 50
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testFitHeightScalesTheRectangles [

	| geometry rect |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 50.
	rect := self rectOf: #inner in: geometry.
	self assert: rect bounds equals: (16 @ 10 extent: 8 @ 10)
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testGeometryOfAFileCoverageUsesItsProfileAndItsLines [

	| coverage geometry |
	coverage := MMCFileCoverage fromReadResult: (MMCAnchorReadResult
			             fileReference: 'x.java' asFileReference
			             text: (String new: 100 withAll: $y)
			             regions: #(  )
			             ignoredAnchors: #(  )
			             otherFileAnchorCount: 0).
	geometry := MMCLayerGeometry
		            for: coverage
		            lineHeight: 10
		            bandWidth: 8.
	self assert: geometry profile identicalTo: coverage layerProfile.
	self assert: geometry lineCount equals: coverage lineCount.
	self assert: geometry bandCount equals: 0.
	self assert: geometry totalWidth equals: 8
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatBandIsOnTheRightOfTheRegionBands [

	self
		assert: (self geometryOf: self threeLevelsRegions) heatBandLeft
		equals: 24
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatColorBlockReceivesTheDepth [

	| geometry depths |
	depths := OrderedCollection new.
	geometry := self geometryOf: self threeLevelsRegions.
	geometry heatColorBlock: [ :depth |
			depths add: depth.
			{
				Color white.
				Color red.
				Color green.
				Color blue } at: depth + 1 ].
	geometry heatRectangles.
	self assert: depths asArray equals: #( 1 2 3 2 1 ).
	self
		assert: (geometry heatRectangles collect: [ :each | each color ])
		equals: {
				Color red.
				Color green.
				Color blue.
				Color green.
				Color red }
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatFollowsTheFitHeight [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	geometry fitHeight: 50.
	self
		assert: (geometry heatRectangles collect: [ :each | each bounds ])
		equals: {
				(24 @ 0 extent: 8 @ 5).
				(24 @ 5 extent: 8 @ 5).
				(24 @ 10 extent: 8 @ 10).
				(24 @ 20 extent: 8 @ 10).
				(24 @ 30 extent: 8 @ 20) }
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatHasNoRectangleAtDepthZero [

	| geometry |
	geometry := self geometryOf: self classWithTwoMethodsRegions.
	self assert:
		(geometry heatRectangles allSatisfy: [ :each | each depth > 0 ]).
	self assert: geometry heatRectangles size equals: 5.
	self
		assert: (geometry heatRectangles collect: [ :each | each interval ])
		equals: {
				(1 to: 1).
				(2 to: 3).
				(4 to: 5).
				(6 to: 7).
				(8 to: 9) }.
	self assert: (geometry heatRectangleAt: 25 @ 95) isNil
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatOfClassAloneStopsAfterItsLastLine [

	| heat |
	heat := (self geometryOf: self classAloneRegions) heatRectangles.
	self assert: heat size equals: 1.
	self assert: heat first bounds equals: (8 @ 0 extent: 8 @ 50).
	self assert: heat first depth equals: 1
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatRectangleAtAnswersNilOutsideTheHeatBand [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self assert: (geometry heatRectangleAt: 10 @ 25) isNil.
	self assert: (geometry heatRectangleAt: 40 @ 25) isNil.
	self assert: (geometry heatRectangleAt: 25 @ 120) isNil
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatRectangleAtAnswersTheBandOfTheLine [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self assert: (geometry heatRectangleAt: 25 @ 25) depth equals: 3.
	self assert: (geometry heatRectangleAt: 25 @ 39) depth equals: 3.
	self assert: (geometry heatRectangleAt: 25 @ 40) depth equals: 2.
	self assert: (geometry heatRectangleAt: 25 @ 99) depth equals: 1
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testHeatRectanglesAreHeatAndNeverLeaves [

	| heat |
	heat := (self geometryOf: self threeLevelsRegions) heatRectangles.
	self assert: (heat allSatisfy: [ :each | each isHeat ]).
	self assert: (heat noneSatisfy: [ :each | each isLeaf ]).
	self assert:
		((self geometryOf: self threeLevelsRegions) rectangles noneSatisfy: [
			 :each | each isHeat ])
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testIsLeafIsTheProfileAnswer [

	| regions geometry |
	regions := self threeLevelsRegions.
	geometry := self geometryOf: regions.
	regions do: [ :region |
			self
				assert:
				(geometry rectangles detect: [ :each | each region == region ])
					isLeaf
				equals: (geometry profile isLeaf: region) ].
	self assert: (self rectOf: #inner in: geometry) isLeaf.
	self deny: (self rectOf: #m in: geometry) isLeaf.
	self deny: (self rectOf: #ClassA in: geometry) isLeaf
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testIsLeafOfClassAloneAndOfMethods [

	| geometry |
	geometry := self geometryOf: self classAloneRegions.
	self assert: (self rectOf: #ClassA in: geometry) isLeaf.
	geometry := self geometryOf: self classWithTwoMethodsRegions.
	self deny: (self rectOf: #ClassA in: geometry) isLeaf.
	self assert: (self rectOf: #m1 in: geometry) isLeaf.
	self assert: (self rectOf: #m2 in: geometry) isLeaf
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testMethodsAreInTheSecondColumnAtTheirFirstLine [

	| geometry m1 m2 |
	geometry := self geometryOf: self classWithTwoMethodsRegions.
	m1 := self rectOf: #m1 in: geometry.
	m2 := self rectOf: #m2 in: geometry.
	self assert: m1 bounds equals: (8 @ 10 extent: 8 @ 20).
	self assert: m2 bounds equals: (8 @ 50 extent: 8 @ 20).
	self assert: m1 row equals: 2.
	self
		assert: (self rectOf: #ClassA in: geometry) bounds
		equals: (0 @ 0 extent: 8 @ 90)
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testOneRectanglePerRegion [

	self
		assert: (self geometryOf: self classAloneRegions) rectangles size
		equals: 1.
	self
		assert:
		(self geometryOf: self classWithTwoMethodsRegions) rectangles size
		equals: 3.
	self
		assert: (self geometryOf: self threeLevelsRegions) rectangles size
		equals: 3
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRectangleAtAnswersNilOutsideEveryBand [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self assert: (geometry rectangleAt: 10 @ 5) isNil.
	self assert: (geometry rectangleAt: 20 @ 50) isNil.
	self assert: (geometry rectangleAt: -1 @ 30) isNil.
	self assert: (geometry rectangleAt: 4 @ 100) isNil.
	self assert: (geometry rectangleAt: 100 @ 30) isNil
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRectangleAtAnswersTheDeepestRegion [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self assert: (geometry rectangleAt: 3 @ 30) entity equals: #ClassA.
	self assert: (geometry rectangleAt: 10 @ 30) entity equals: #m.
	self assert: (geometry rectangleAt: 20 @ 30) entity equals: #inner
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRectangleAtInClassWithTwoMethods [

	| geometry |
	geometry := self geometryOf: self classWithTwoMethodsRegions.
	self assert: (geometry rectangleAt: 10 @ 15) entity equals: #m1.
	self assert: (geometry rectangleAt: 10 @ 55) entity equals: #m2.
	self assert: (geometry rectangleAt: 10 @ 40) isNil.
	self assert: (geometry rectangleAt: 2 @ 40) entity equals: #ClassA
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRectangleAtOfEqualRowsAnswersTheSmallestRegion [

	| geometry |
	geometry := self geometryOf: {
			            (self regionNamed: #ClassA from: 1 to: 100).
			            (self regionNamed: #large from: 11 to: 18).
			            (self regionNamed: #small from: 19 to: 20) }.
	self
		assert: (self rectOf: #large in: geometry) row
		equals: (self rectOf: #small in: geometry) row.
	self assert: (geometry rectangleAt: 10 @ 15) entity equals: #small
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRectanglesOfAnEntityAreTheRectanglesOfItsRegions [

	| geometry |
	geometry := self geometryOf: {
			            (self regionNamed: #ClassA from: 1 to: 100).
			            (self regionNamed: #m from: 11 to: 20).
			            (self regionNamed: #m from: 51 to: 60) }.
	self assert: (geometry rectanglesOf: #ClassA) size equals: 1.
	self assert: (geometry rectanglesOf: #m) size equals: 2.
	self assert: (geometry rectanglesOf: #unknown) isEmpty
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRectanglesOfComparesByIdentity [

	| entity geometry |
	entity := Object new.
	geometry := self geometryOf: { (MMCEntityRegion
			             entity: entity
			             anchor: nil
			             interval: (1 to: 30)
			             text: '') }.
	self assert: (geometry rectanglesOf: entity) size equals: 1.
	self assert: (geometry rectanglesOf: Object new) isEmpty
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRegionAtAnswersTheRegionOfTheRectangle [

	| regions geometry |
	regions := self threeLevelsRegions.
	geometry := self geometryOf: regions.
	self assert: (geometry regionAt: 20 @ 30) identicalTo: regions third.
	self assert: (geometry regionAt: 10 @ 15) identicalTo: regions second.
	self assert: (geometry regionAt: 2 @ 95) identicalTo: regions first.
	self assert: (geometry regionAt: 20 @ 95) isNil
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRegionBeyondTheLastLineIsClampedToTheLineCount [

	| rect |
	rect := self rectOf: #ClassA in: (MMCLayerGeometry
			         profile: (MMCLayerProfile
					          forRegions:
					          { (self regionNamed: #ClassA from: 1 to: 100) }
					          size: 100
					          text: nil)
			         lineCount: 5
			         lineOf: [ :position | position - 1 // 10 + 1 ]
			         lineHeight: 10
			         bandWidth: 8).
	self assert: rect bounds equals: (0 @ 0 extent: 8 @ 50)
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testRegionEndingOnALineBoundaryDoesNotSpillOverTheNextLine [

	| rect |
	rect := self
		        rectOf: #ClassA
		        in:
		        (self geometryOf:
			         { (self regionNamed: #ClassA from: 1 to: 20) }).
	self assert: rect bounds height equals: 20
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testThreeLevelsHaveOneColumnEach [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self
		assert: (self rectOf: #ClassA in: geometry) bounds
		equals: (0 @ 0 extent: 8 @ 100).
	self
		assert: (self rectOf: #m in: geometry) bounds
		equals: (8 @ 10 extent: 8 @ 50).
	self
		assert: (self rectOf: #inner in: geometry) bounds
		equals: (16 @ 20 extent: 8 @ 20)
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testThreeLevelsHeatMergesConsecutiveLinesOfTheSameDepth [

	| heat |
	heat := (self geometryOf: self threeLevelsRegions) heatRectangles.
	self
		assert: (heat collect: [ :each | each depth ])
		equals: #( 1 2 3 2 1 ).
	self assert: (heat collect: [ :each | each bounds ]) equals: {
			(24 @ 0 extent: 8 @ 10).
			(24 @ 10 extent: 8 @ 10).
			(24 @ 20 extent: 8 @ 20).
			(24 @ 40 extent: 8 @ 20).
			(24 @ 60 extent: 8 @ 40) }.
	self assert: (heat collect: [ :each | each interval ]) equals: {
			(1 to: 1).
			(2 to: 2).
			(3 to: 4).
			(5 to: 6).
			(7 to: 10) }
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testTotalWidthIsTheBandsPlusTheHeatBand [

	self
		assert: (self geometryOf: self classAloneRegions) totalWidth
		equals: 16.
	self
		assert:
		(self geometryOf: self classWithTwoMethodsRegions) totalWidth
		equals: 24.
	self
		assert: (self geometryOf: self threeLevelsRegions) totalWidth
		equals: 32
]

{ #category : 'tests' }
MMCLayerGeometryTest >> testWithoutFitTheScaleIsTheLineHeight [

	| geometry |
	geometry := self geometryOf: self threeLevelsRegions.
	self assert: geometry pixelsPerLine equals: 10.
	self assert: geometry totalHeight equals: 100.
	self assert: geometry lineCount equals: 10
]

{ #category : 'fixtures' }
MMCLayerGeometryTest >> threeLevelsRegions [
	"ClassA 1-100 (lines 1-10), m 11-60 (lines 2-6), inner 21-40 (lines 3-4)."

	^ {
		  (self regionNamed: #ClassA from: 1 to: 100).
		  (self regionNamed: #m from: 11 to: 60).
		  (self regionNamed: #inner from: 21 to: 40) }
]
