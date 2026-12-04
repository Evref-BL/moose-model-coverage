"
Pure tests (no Morph, no World, no font) of MMCFlameSmoothing: the geometry of the smoothed flame diagram (one polygon per frame, stacked columns, oblique borders where a frame starts or ends) and its hit test. Layouts are built like in MMCFlameLayoutTest (100 characters, 10 lines of 10), lines 10 high and columns 20 wide.
"
Class {
	#name : 'MMCFlameSmoothingTest',
	#superclass : 'TestCase',
	#instVars : [
		'layout',
		'smoothing',
		'presenceMatrix'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCFlameSmoothingTest >> areaOf: aName [
	"The polygon of the first frame of the entity aName in the current layout."

	^ smoothing areaOf: (layout framesOf: aName asSymbol) first
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> assertFrameAtAgreesWithTheReferenceOnGridOf: aSeed [
	"On a layout of many frames (nested random regions, fixed seed), frameAt: gives exactly the frame of the reference (see #referenceFrameAt:) on every point of a half pixel grid, so the vertices, the borders, the exact line boundaries and the tails of the bands are hit. Answer the number of points that hit a frame."

	| hits bounds |
	self smoothingOfRandomRegionsSeed: aSeed.
	self assert: layout frames size > 25.
	bounds := smoothing bounds.
	hits := 0.
	-2 to: bounds right + 2 by: 0.5 do: [ :x |
			-2 to: bounds bottom + 2 by: 0.5 do: [ :y |
					| expected |
					expected := self referenceFrameAt: x @ y.
					expected ifNotNil: [ hits := hits + 1 ].
					self
						assert: (smoothing frameAt: x @ y) == expected
						description:
						'frameAt: differs from the reference at ' , (x @ y) printString ] ].
	^ hits
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> assertLeftEdgeOf: aRightArea meetsRightEdgeOf: aLeftArea [
	"On every ordinate (half pixels) covered by both polygons, the left edge of the one is the right edge of the other."

	| top bottom |
	top := aLeftArea bounds top max: aRightArea bounds top.
	bottom := aLeftArea bounds bottom min: aRightArea bounds bottom.
	top to: bottom by: 0.5 do: [ :y |
			self
				assert: ((self xOf: aRightArea leftPoints at: y) closeTo:
						 (self xOf: aLeftArea rightPoints at: y))
				description: 'Edges differ at y = ' , y printString ]
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> fabricatedRegionSets [
	"Sets of regions (10 lines of 10 characters) for the properties checked on several layouts."

	^ {
		  {
			  (self regionNamed: #A from: 1 to: 100).
			  (self regionNamed: #c from: 31 to: 60) }.
		  {
			  (self regionNamed: #A from: 1 to: 100).
			  (self regionNamed: #c from: 21 to: 60).
			  (self regionNamed: #d from: 31 to: 50) }.
		  {
			  (self regionNamed: #A from: 1 to: 30).
			  (self regionNamed: #B from: 71 to: 100) }.
		  { (self regionNamed: #lone from: 41 to: 50) }.
		  {
			  (self regionNamed: #A from: 1 to: 90).
			  (self regionNamed: #c from: 11 to: 50).
			  (self regionNamed: #d from: 21 to: 30).
			  (self regionNamed: #e from: 61 to: 70).
			  (self regionNamed: #f from: 95 to: 100) }.
		  { (self regionNamed: #A from: 1 to: 100) }.
		  {
			  (self regionNamed: #A from: 1 to: 100).
			  (self regionNamed: #c from: 21 to: 40).
			  (self regionNamed: #d from: 41 to: 60).
			  (self regionNamed: #e from: 61 to: 80) } }
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> isClose: aNumber to: anotherNumber [
	"Whether two abscissas differ by less than 1e-4 (the interpolations of two ordinates 1e-7 apart do not give exactly the same Float)."

	^ (aNumber - anotherNumber) abs < 1.0e-4
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> presenceInColumn: aColumn atLine: aLine [
	"1 when a frame of the layout covers aLine in aColumn, else 0: computed from the layout, independently of the smoothing."

	^ (layout frames anySatisfy: [ :each |
			   each column = aColumn and: [
				   aLine between: each firstLine and: each lastLine ] ])
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> referenceFrameAt: aPoint [
	"The frame the hit-test must answer at aPoint, found independently of the smoothing: the deepest level holding the point (see #referenceLevelAt:), then the frame owning the ordinate in the band."

	^ (self referenceLevelAt: aPoint) ifNotNil: [ :level |
		  self referenceFrameInColumn: level atY: aPoint y ]
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> referenceFrameCovering: aLine inColumn: aColumn [
	"The frame of the column covering aLine; the one starting last when several, and the one coming last in the layout when several start on the same line. Nil when none."

	| best |
	best := nil.
	layout frames do: [ :each |
			(each column = aColumn and: [
				 aLine between: each firstLine and: each lastLine ]) ifTrue: [
					(best isNil or: [ each firstLine >= best firstLine ]) ifTrue: [
						best := each ] ] ].
	^ best
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> referenceFrameInColumn: aColumn atY: y [
	"The frame owning the ordinate y in the band of aColumn: the one covering the line of y (on the bottom of a line, the line below first), else the one of the neighbour line on the side of the middle of the line (tail of the band). Computed from the layout."

	| line lines |
	lines := layout lineCount.
	line := (y / 10) ceiling max: 1.
	(y = (line * 10) and: [ line < lines ]) ifTrue: [
			(self referenceFrameCovering: line + 1 inColumn: aColumn)
				ifNotNil: [ :found | ^ found ] ].
	(self referenceFrameCovering: line inColumn: aColumn) ifNotNil: [
		:found | ^ found ].
	^ self
		  referenceFrameCovering: (y < (line * 10 - 5)
				   ifTrue: [ line - 1 ]
				   ifFalse: [ line + 1 ])
		  inColumn: aColumn
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> referenceLevelAt: aPoint [
	"The deepest level k whose band holds aPoint (C_(k-1)(y) <= x <= C_k(y), thickness above 1e-6), nil when none, from the reference boundaries."

	| y |
	y := aPoint y.
	(y < 0 or: [ y > (layout lineCount * 10) ]) ifTrue: [ ^ nil ].
	layout columnCount to: 1 by: -1 do: [ :level |
			| left right |
			left := self referenceXOf: level - 1 atY: y.
			right := self referenceXOf: level atY: y.
			(right - left > 1.0e-6 and: [
				 aPoint x >= left and: [ aPoint x <= right ] ]) ifTrue: [ ^ level ] ].
	^ nil
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> referenceSamplesOf: aLevel [
	"The abscissa of the cumulated boundary aLevel at the middle of each line: the number of columns up to aLevel present on the line, times the column width (20)."

	presenceMatrix ifNil: [ presenceMatrix := Dictionary new ].
	^ presenceMatrix at: aLevel ifAbsentPut: [
			  (1 to: layout lineCount) collect: [ :line |
					  ((1 to: aLevel)
						   inject: 0
						   into: [ :sum :column |
						   sum + (self presenceInColumn: column atLine: line) ]) * 20 ] ]
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> referenceXOf: aLevel atY: y [
	"C_aLevel(y) recomputed from the presence of the columns on the lines (lines 10 high): linear between the middles of the lines (5, 15, ...), constant before the first and after the last."

	| samples lines i |
	samples := self referenceSamplesOf: aLevel.
	lines := layout lineCount.
	y <= 5 ifTrue: [ ^ samples first ].
	y >= (lines * 10 - 5) ifTrue: [ ^ samples last ].
	i := y - 5 // 10 + 1.
	^ (samples at: i)
	  + ((samples at: i + 1) - (samples at: i) * (y - (i * 10 - 5)) / 10)
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> regionNamed: aName from: first to: last [
	"A fabricated region, like MMCFlameLayoutTest does."

	^ MMCFlameLayoutTest new regionNamed: aName from: first to: last
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> sampleLayoutsDo: aBlock [
	"Evaluate aBlock once per sample layout, layout and smoothing being set in the instance variables: the nested random regions of four seeds (30 lines), and the fabricated regions (10 lines)."

	#( 1 7 42 2024 ) do: [ :seed |
			self smoothingOfRandomRegionsSeed: seed.
			aBlock value ].
	self fabricatedRegionSets do: [ :regions |
			self smoothingOfRegions: regions.
			aBlock value ]
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> smoothingOfRandomRegionsSeed: aSeed [
	"layout and smoothing (lines 10 high, columns 20 wide) of nested random regions (fixed seed, see MMCFlameLayoutTest) over 300 characters cut into 30 lines of 10."

	presenceMatrix := nil.
	layout := MMCFlameLayoutTest new
		          layoutOf:
		          (MMCFlameLayoutTest new randomRegionsSeed: aSeed)
		          size: 300
		          lineLength: 10.
	^ smoothing := MMCFlameSmoothing
		               layout: layout
		               lineHeight: 10
		               columnWidth: 20
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> smoothingOfRegions: aCollection [
	"Build layout (100 characters, 10 lines of 10, see MMCFlameLayoutTest) and smoothing (lines 10 high, columns 20 wide) of the regions."

	presenceMatrix := nil.
	layout := MMCFlameLayoutTest new layoutOf: aCollection.
	^ smoothing := MMCFlameSmoothing
		               layout: layout
		               lineHeight: 10
		               columnWidth: 20
]

{ #category : 'tests - layouts' }
MMCFlameSmoothingTest >> testASingleLevelHasTwoStraightBoundariesAndOneBand [
	"One frame on all the lines: C_0 is x = 0, C_1 is x = 20, the band is a rectangle, with one stroke (its right edge); the border x = 20 is hit, not x = 21."

	self smoothingOfRegions: { (self regionNamed: #A from: 1 to: 100) }.
	self assert: smoothing columnCount equals: 1.
	self assert: smoothing boundaries size equals: 2.
	self assert: (smoothing boundaryAt: 0) asArray equals: {
			(0 @ 0).
			(0 @ 100) }.
	self assert: (smoothing boundaryAt: 1) asArray equals: {
			(20 @ 0).
			(20 @ 100) }.
	self assert: (smoothing bandPointsOf: 1) equals: {
			(0 @ 0).
			(0 @ 100).
			(20 @ 100).
			(20 @ 0) }.
	self assert: (smoothing strokesOf: 1) equals: { {
			(20 @ 0).
			(20 @ 100) } }.
	self assert: (smoothing levelAt: 0 @ 0) equals: 1.
	self assert: (smoothing levelAt: 20 @ 100) equals: 1.
	self assert: (smoothing levelAt: 21 @ 50) isNil.
	self assert: (smoothing levelAt: -1 @ 50) isNil.
	self assert: (smoothing thicknessOf: 1 atY: 33) equals: 20.
	self
		assert: (smoothing frameAt: 20 @ 50)
		identicalTo: layout frames first
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testAccessors [

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	self assert: smoothing columnWidth equals: 20.
	self assert: smoothing columnCount equals: 2.
	self assert: smoothing lineCount equals: 10.
	self assert: smoothing areas size equals: 2.
	self assert: smoothing bounds equals: (0 @ 0 corner: 40 @ 100).
	self assert: (smoothing areaOf: MMCFlameFrame new) isNil.
	layout frames do: [ :each |
		self assert: (smoothing areaOf: each) frame identicalTo: each ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testAreasAreMadeOfPiecesOfTheSharedBoundaries [
	"The left points of the stretch of a frame lie on the boundary C_(k-1) of its column k, the right ones on C_k, and both go from the top to the bottom of the stretch."

	self sampleLayoutsDo: [
			smoothing areas do: [ :each |
					| column |
					column := each frame column.
					self assert: each leftPoints first y equals: each bounds top.
					self assert: each leftPoints last y equals: each bounds bottom.
					self assert: each rightPoints first y equals: each bounds top.
					self assert: each rightPoints last y equals: each bounds bottom.
					each leftPoints do: [ :point |
							self assert:
								(self
									 isClose: (smoothing xOf: column - 1 atY: point y)
									 to: point x) ].
					each rightPoints do: [ :point |
							self assert:
								(self
									 isClose: (smoothing xOf: column atY: point y)
									 to: point x) ] ] ]
]

{ #category : 'tests - layouts' }
MMCFlameSmoothingTest >> testAreasAreTheFramesAndTheirBoundsContainThePoints [
	"One area per frame of the layout, whose lines are the ones of the frame and whose bounds are the top of its first line and the bottom of its last one, left and right being the extremes of its points; areaOf: gives the one of the frame, areaOf:first:last: on its own lines gives the same points; the bounds of the smoothing are the union of the bounds of the areas."

	self sampleLayoutsDo: [
			| union |
			self assert: smoothing areas size equals: layout frames size.
			union := nil.
			layout frames do: [ :frame |
					| area again |
					area := smoothing areaOf: frame.
					self assert: area frame identicalTo: frame.
					self assert: (smoothing areas includes: area).
					self assert: area firstLine equals: frame firstLine.
					self assert: area lastLine equals: frame lastLine.
					self assert: area bounds top equals: frame firstLine - 1 * 10.
					self assert: area bounds bottom equals: frame lastLine * 10.
					self
						assert: area bounds left
						equals: (area points collect: #x) min.
					self
						assert: area bounds right
						equals: (area points collect: #x) max.
					self
						assert: area points asArray
						equals:
						area leftPoints asArray , area rightPoints asArray reversed.
					again := smoothing
						         areaOf: frame
						         first: frame firstLine
						         last: frame lastLine.
					self assert: again points asArray equals: area points asArray.
					self assert: again bounds equals: area bounds.
					union := union
						         ifNil: [ area bounds ]
						         ifNotNil: [ union merge: area bounds ].
					area points do: [ :point |
						self assert: (point x between: area bounds left and: area bounds right) ] ].
			self assert: smoothing bounds equals: union ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testBandPointsBetweenTwoOrdinatesAreAPieceOfTheSharedBoundaries [
	"bandPointsOf:from:to: is the part of the polygon of the band between the two ordinates: the left side is the piece of C1, the right one the piece of C2 (the abscissas interpolated at the two ordinates, the vertices between), and the polygon is closed from the bottom of the right side to the bottom of the left side."

	| band |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	band := smoothing bandPointsOf: 2 from: 27.5 to: 52.5.
	self assert: band equals: {
			(20 @ 27.5).
			(20 @ 52.5).
			(40 @ 52.5).
			(40 @ 35).
			(25 @ 27.5) }
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testBandSharesItsBoundariesWithItsNeighboursExactly [
	"The right side of the band k and the left side of the band k + 1 are the same points (same polyline C_k, exact equality, and even the same array): no gap, no overlap, whatever the layout."

	self sampleLayoutsDo: [
			1 to: smoothing columnCount do: [ :level |
					| band left right |
					band := smoothing bandPointsOf: level.
					left := smoothing boundaryAt: level - 1.
					right := smoothing boundaryAt: level.
					self assert: band size equals: left size + right size.
					self assert: (band first: left size) equals: left asArray.
					self
						assert: (band allButFirst: left size) reversed
						equals: right asArray ].
			1 to: smoothing columnCount - 1 do: [ :level |
					| rightOfThis leftOfNext thisBand nextBand |
					thisBand := smoothing bandPointsOf: level.
					nextBand := smoothing bandPointsOf: level + 1.
					rightOfThis := (thisBand allButFirst:
						                (smoothing boundaryAt: level - 1) size) reversed.
					leftOfNext := nextBand first: (smoothing boundaryAt: level) size.
					self assert: rightOfThis equals: leftOfNext.
					self
						assert: (smoothing boundaryAt: level)
						identicalTo: (smoothing boundaries at: level + 1) ] ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testBoundariesAgreeWithThePresenceOfTheColumnsOnEachLine [
	"On every ordinate (quarter pixels), each boundary C_k is the one recomputed from the layout: linear between the middles of the lines, whose value is the number of columns up to k present on the line, times the width; C_0 is x = 0."

	self sampleLayoutsDo: [
			0 to: smoothing lineCount * 10 * 4 do: [ :step |
					| y |
					y := step * 0.25.
					self assert: (smoothing xOf: 0 atY: y) equals: 0.
					1 to: smoothing columnCount do: [ :level |
							self
								assert: (self
										 isClose: (smoothing xOf: level atY: y)
										 to: (self referenceXOf: level atY: y))
								description:
								'C' , level printString , ' differs at y = ' , y printString ] ] ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testBoundariesAreContinuousAtTheVerticesAndAtTheLineBoundaries [
	"No jump of the abscissa when the ordinate crosses a vertex or the boundary between two lines (the polylines are continuous, with no step): the value just before, at and just after is the same, and at a vertex it is the vertex itself."

	| epsilon |
	epsilon := 1.0e-7.
	self sampleLayoutsDo: [
			0 to: smoothing columnCount do: [ :level |
					| ordinates |
					ordinates := Set new.
					0 to: smoothing lineCount do: [ :line | ordinates add: line * 10 ].
					(smoothing boundaryAt: level) do: [ :point |
							ordinates add: point y.
							self
								assert: (smoothing xOf: level atY: point y)
								equals: point x ].
					ordinates do: [ :y |
							| here |
							here := smoothing xOf: level atY: y.
							self assert:
								(self
									 isClose: here
									 to: (smoothing xOf: level atY: y - epsilon)).
							self assert:
								(self
									 isClose: here
									 to: (smoothing xOf: level atY: y + epsilon)) ] ] ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testBoundariesOfTheFirstLinesOfAnIrregularTextAreTheBoundariesOfItsLines [
	"Lines of 10, 30 and 5 pixels: the boundaries start at the top of the first line (y 0) and end at the bottom of the last one (y 45)."

	| frame ranges shape |
	frame := MMCFlameFrame new
		         column: 1;
		         firstLine: 1;
		         lastLine: 3;
		         yourself.
	ranges := IdentityDictionary new.
	ranges at: frame put: #( 1 3 ).
	shape := MMCFlameSmoothing
		         frames: { frame }
		         ranges: ranges
		         columnCount: 1
		         lineTops: #( 0 10 40 )
		         lineBottoms: #( 10 40 45 )
		         columnWidth: 20.
	self assert: (shape boundaryAt: 0) asArray equals: {
			(0 @ 0).
			(0 @ 45) }.
	self assert: (shape boundaryAt: 1) asArray equals: {
			(20 @ 0).
			(20 @ 45) }.
	self
		assert: (shape areaOf: frame) bounds
		equals: (0 @ 0 corner: 20 @ 45)
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testChildEndingAtTheLastLineHasNoTaperAtTheBottom [

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 71 to: 100) }.
	area := self areaOf: #c.
	self assert: area bounds bottom equals: 100.
	self assert: (self xOf: area rightPoints at: 100) equals: 40.
	self assert: (self xOf: area rightPoints at: 70) equals: 30.
	self assert: area points size equals: 5
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testChildInTheMiddleOfItsParentHasHalfAWidthAtTheTopAndTheBottomAndAFullWidthInTheMiddle [
	"c covers the lines 4 to 6 (y 30 to 60) of A. Its stretch of band is exactly from y 30 to y 60. Its band is 10 thick at the top and the bottom (half of the width 20), 20 from the middle of the first line (y 35) to the middle of the last one (y 55), and tails off to nothing at the middle of the absent lines (y 25 and y 65): the boundary C2 is a continuous polyline, whose vertices are at those middles."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	area := self areaOf: #c.
	self assert: area bounds equals: (20 @ 30 corner: 40 @ 60).
	self assert: area points asArray equals: {
			(20 @ 30).
			(20 @ 60).
			(30 @ 60).
			(40 @ 55).
			(40 @ 35).
			(30 @ 30) }.
	self assert: (smoothing boundaryAt: 2) asArray equals: {
			(20 @ 0).
			(20 @ 25).
			(40 @ 35).
			(40 @ 55).
			(20 @ 65).
			(20 @ 100) }.
	self assert: (smoothing thicknessOf: 2 atY: 25) equals: 0.
	self assert: (smoothing thicknessOf: 2 atY: 30) equals: 10.
	self assert: (smoothing thicknessOf: 2 atY: 35) equals: 20.
	self assert: (smoothing thicknessOf: 2 atY: 45) equals: 20.
	self assert: (smoothing thicknessOf: 2 atY: 55) equals: 20.
	self assert: (smoothing thicknessOf: 2 atY: 60) equals: 10.
	self assert: (smoothing thicknessOf: 2 atY: 65) equals: 0
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testChildStartingAtTheFirstLineHasNoTaperAtTheTop [
	"The top of the text is not a place where a frame starts: no oblique edge there."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 1 to: 30) }.
	area := self areaOf: #c.
	self assert: area bounds top equals: 0.
	self assert: (self xOf: area rightPoints at: 0) equals: 40.
	"It ends before the last line: the bottom is half a width."
	self assert: (self xOf: area rightPoints at: 30) equals: 30.
	self assert: area points size equals: 5
]

{ #category : 'tests - polylines' }
MMCFlameSmoothingTest >> testClipKeepsTheInterpolatedEndsAndTheVerticesBetweenThem [
	"The piece of a polyline between two ordinates: the two interpolated ends and the vertices strictly between; clamped to the polyline; one point when both ordinates are the same."

	| points shape |
	shape := MMCFlameSmoothing new.
	points := {
		          (0 @ 0).
		          (10 @ 10).
		          (10 @ 20).
		          (0 @ 40) }.
	self assert: (shape clip: points from: 5 to: 30) equals: {
			(5 @ 5).
			(10 @ 10).
			(10 @ 20).
			(5 @ 30) }.
	self assert: (shape clip: points from: 0 to: 40) equals: points.
	self assert: (shape clip: points from: -10 to: 100) equals: points.
	self assert: (shape clip: points from: 10 to: 20) equals: {
			(10 @ 10).
			(10 @ 20) }.
	self
		assert: (shape clip: points from: 12 to: 12)
		equals: { (10 @ 12) }.
	self assert: (shape clip: #(  ) from: 0 to: 5) equals: #(  )
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testEachBoundaryHasStrictlyIncreasingOrdinates [
	"No vertical segment and no going back: the ordinates of the vertices of every boundary C_0 to C_n increase strictly."

	self sampleLayoutsDo: [
			self
				assert: smoothing boundaries size
				equals: smoothing columnCount + 1.
			smoothing boundaries doWithIndex: [ :points :index |
					self assert: points size >= 2.
					points overlappingPairsDo: [ :a :b |
							self
								assert: a y < b y
								description:
								'Ordinates do not increase on C' , (index - 1) printString ] ] ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testEachBoundaryStartsAtTheTopOfTheFirstLineAndEndsAtTheBottomOfTheLastOneWithTheValueOfItsLine [
	"C_k goes from y 0 to the bottom of the text, with at both ends the value of the first and of the last line (the number of columns up to k present on the line, times the width): no spike, the abscissa at the very top is the one of the middle of the first line."

	self sampleLayoutsDo: [
			| bottom |
			bottom := smoothing lineCount * 10.
			0 to: smoothing columnCount do: [ :level |
					| points |
					points := smoothing boundaryAt: level.
					self assert: points first y equals: 0.
					self assert: points last y equals: bottom.
					self
						assert: points first x
						equals: (self referenceXOf: level atY: 5).
					self
						assert: points last x
						equals: (self referenceXOf: level atY: bottom - 5).
					self
						assert: (smoothing xOf: level atY: 0)
						equals: (smoothing xOf: level atY: 5).
					self
						assert: (smoothing xOf: level atY: bottom)
						equals: (smoothing xOf: level atY: bottom - 5) ] ].
	"On the layout of the frame starting on the first line and ending at the last one, C2 has the value 40 at both ends."
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 1 to: 30).
			(self regionNamed: #d from: 71 to: 100) }.
	self assert: (smoothing boundaryAt: 2) first equals: 40 @ 0.
	self assert: (smoothing boundaryAt: 2) last equals: 40 @ 100
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testEmptyLayoutHasNoAreaAndNoBounds [

	self smoothingOfRegions: #(  ).
	self assert: smoothing areas isEmpty.
	self assert: smoothing bounds isNil.
	self assert: smoothing columnCount equals: 0.
	self assert: (smoothing frameAt: 0 @ 0) isNil.
	self assert: (smoothing frameAt: 10 @ 50) isNil.
	self assert: (smoothing areaAt: 10 @ 50) isNil
]

{ #category : 'tests - layouts' }
MMCFlameSmoothingTest >> testEmptyLayoutHasOnlyTheFirstBoundaryAndNoHit [
	"A layout without frame: only C_0 (x = 0, the whole height of the text), no band, no stroke, no hit; even the points of C_0."

	self smoothingOfRegions: #(  ).
	self assert: smoothing columnCount equals: 0.
	self assert: smoothing boundaries size equals: 1.
	self assert: (smoothing boundaryAt: 0) asArray equals: {
			(0 @ 0).
			(0 @ 100) }.
	self assert: (smoothing xOf: 0 atY: 50) equals: 0.
	self assert: (smoothing levelAt: 0 @ 50) isNil.
	self assert: (smoothing levelAt: 10 @ 50) isNil.
	self assert: (smoothing areaAt: 0 @ 50) isNil.
	self assert: smoothing areas isEmpty
]

{ #category : 'tests - hit' }
MMCFlameSmoothingTest >> testEveryLineOfEveryFrameIsHitInTheMiddleOfItsBand [
	"In the middle of the band (x halfway between the boundaries) at the middle of each line covered by a frame, the hit area is the one of that frame, and its frame is the frame itself."

	self sampleLayoutsDo: [
			layout frames do: [ :frame |
					frame firstLine to: frame lastLine do: [ :line |
							| y x area |
							y := line * 10 - 5.
							x := (smoothing xOf: frame column - 1 atY: y)
							     + (smoothing xOf: frame column atY: y) / 2.
							area := smoothing areaAt: x @ y.
							self assert: area notNil.
							self assert: area frame column equals: frame column.
							self assert:
								(area firstLine <= line and: [ area lastLine >= line ]).
							self assert: (smoothing frameAt: x @ y) identicalTo: area frame ] ] ]
]

{ #category : 'tests - extended' }
MMCFlameSmoothingTest >> testExtendedTopAndBottomEncloseTheBoundsAndStartWhereTheBandIsZeroThick [
	"Whatever the layout, the extended top is at most the top of the bounds and the extended bottom at least the bottom; when they go beyond the bounds, it is up to the middle of an absent line (a line before or after), where the band is zero thick; otherwise it is the bounds, where the band is thick."

	self sampleLayoutsDo: [
			smoothing areas do: [ :each |
					| top bottom column |
					top := smoothing extendedTopOf: each.
					bottom := smoothing extendedBottomOf: each.
					column := each frame column.
					self assert: top <= each bounds top.
					self assert: bottom >= each bounds bottom.
					top < each bounds top
						ifTrue: [
								self assert: top equals: each firstLine - 1 * 10 - 5.
								self
									assert: (smoothing thicknessOf: column atY: top)
									equals: 0 ]
						ifFalse: [
								self assert: top equals: each bounds top.
								self assert: (smoothing thicknessOf: column atY: top) > 0 ].
					bottom > each bounds bottom
						ifTrue: [
								self assert: bottom equals: each lastLine * 10 + 5.
								self
									assert: (smoothing thicknessOf: column atY: bottom)
									equals: 0 ]
						ifFalse: [
								self assert: bottom equals: each bounds bottom.
								self assert: (smoothing thicknessOf: column atY: bottom) > 0 ] ] ]
]

{ #category : 'tests - extended' }
MMCFlameSmoothingTest >> testExtendedTopAndBottomGoToTheMiddleOfTheAbsentLines [
	"The colored stretch of a frame goes up to the middle of the line before when the level is absent from it, and down to the middle of the line after; otherwise (the level is present there, the text ends) to the top of its first line or the bottom of its last one."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	self assert: (smoothing extendedTopOf: (self areaOf: #c)) equals: 25.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #c))
		equals: 65.
	self assert: (smoothing extendedTopOf: (self areaOf: #A)) equals: 0.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #A))
		equals: 100.
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 1 to: 30) }.
	self assert: (smoothing extendedTopOf: (self areaOf: #c)) equals: 0.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #c))
		equals: 35.
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 71 to: 100) }.
	self assert: (smoothing extendedTopOf: (self areaOf: #c)) equals: 65.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #c))
		equals: 100.
	"Two consecutive frames of a column: no tail between them."
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 40).
			(self regionNamed: #d from: 41 to: 60) }.
	self assert: (smoothing extendedTopOf: (self areaOf: #c)) equals: 15.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #c))
		equals: 40.
	self assert: (smoothing extendedTopOf: (self areaOf: #d)) equals: 40.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #d))
		equals: 65
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testFirstColumnStartsAtZero [

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 50).
			(self regionNamed: #B from: 71 to: 100) }.
	smoothing areas do: [ :each |
			self assert: each bounds left equals: 0.
			self assert: each bounds right equals: 20 ]
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameAtAgreesWithTheReferenceOnManyFramesSeed1 [

	self assert:
		(self assertFrameAtAgreesWithTheReferenceOnGridOf: 1) > 1000
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameAtAgreesWithTheReferenceOnManyFramesSeed2024 [

	self assert:
		(self assertFrameAtAgreesWithTheReferenceOnGridOf: 2024) > 1000
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameAtAgreesWithTheReferenceOnManyFramesSeed42 [

	self assert:
		(self assertFrameAtAgreesWithTheReferenceOnGridOf: 42) > 1000
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameAtAgreesWithTheReferenceOnManyFramesSeed7 [

	self assert:
		(self assertFrameAtAgreesWithTheReferenceOnGridOf: 7) > 1000
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtAnswersTheDeepestColumnOfThePoint [
	"A (column 1, x 0 to 20), c (column 2, lines 3 to 6) and d (column 3, lines 4 to 5) are stacked from the left."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 60).
			(self regionNamed: #d from: 31 to: 50) }.
	self assert: (smoothing frameAt: 10 @ 40) entity equals: #A.
	self assert: (smoothing frameAt: 30 @ 40) entity equals: #c.
	self assert: (smoothing frameAt: 50 @ 40) entity equals: #d.
	self assert: (smoothing frameAt: 10 @ 90) entity equals: #A.
	self assert: (smoothing frameAt: 59 @ 40) entity equals: #d.
	"On the border shared by two columns, the deepest one."
	self assert: (smoothing frameAt: 20 @ 40) entity equals: #c.
	self assert: (smoothing frameAt: 40 @ 40) entity equals: #d.
	self assert: (smoothing frameAt: 20 @ 10) entity equals: #A
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtAnswersTheFrameOnTheVerticesAndTheObliqueEdgesOfAPolygon [
	"Every vertex of the polygon, the ones of the top edge (on a line boundary) included."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	area := self areaOf: #c.
	area points do: [ :each |
		self assert: (smoothing frameAt: each) identicalTo: area frame ].
	self assert: (smoothing frameAt: 35 @ 32.5) identicalTo: area frame.
	self assert: (smoothing frameAt: 36 @ 32.5) isNil.
	self assert: (smoothing frameAt: 39 @ 31) isNil.
	self assert: (smoothing frameAt: 39 @ 59) isNil
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtAnswersTheFrameStartingLastWhenTwoFramesOfTheSameColumnShareABorder [
	"c (lines 3-4) and d (lines 5-6): the border y 40 belongs to both polygons; just above it is c, just under it d, and exactly on it the one starting last, d."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 40).
			(self regionNamed: #d from: 41 to: 60) }.
	self assert: (self areaOf: #c) bounds bottom equals: 40.
	self assert: (self areaOf: #d) bounds top equals: 40.
	self assert: ((self areaOf: #c) containsPoint: 30 @ 40).
	self assert: ((self areaOf: #d) containsPoint: 30 @ 40).
	self assert: (smoothing frameAt: 30 @ 39.5) entity equals: #c.
	self assert: (smoothing frameAt: 30 @ 40.5) entity equals: #d.
	self assert: (smoothing frameAt: 30 @ 40) entity equals: #d
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtAnswersTheFrameWhoseAreaIsUnderThePoint [

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 60).
			(self regionNamed: #d from: 31 to: 50) }.
	self
		assert: (smoothing frameAt: 50 @ 40)
		identicalTo: (layout framesOf: #d) first.
	self
		assert: (smoothing areaAt: 50 @ 40)
		identicalTo: (self areaOf: #d).
	self
		assert: (smoothing areaAt: 30 @ 40) frame
		identicalTo: (layout framesOf: #c) first
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameAtInTheTailOfABandIsTheNeighbourFrameOnTheSideOfTheMiddleOfTheLine [
	"c (line 3) and d (line 6) in the second column, nothing on the lines 4 and 5 (y 30 to 50): the band c goes on under c up to the middle of the line 4 (y 35), the one of d starts at the middle of the line 5 (y 45); and above c, from y 15, and under d, up to y 65. In those tails the owner is the frame on the side of the middle of the line."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 30).
			(self regionNamed: #d from: 51 to: 60) }.
	self assert: (smoothing frameAt: 22 @ 17) entity equals: #c.
	self assert: (smoothing frameAt: 22 @ 25) entity equals: #c.
	self assert: (smoothing frameAt: 22 @ 32) entity equals: #c.
	self assert: (smoothing frameAt: 22 @ 48) entity equals: #d.
	self assert: (smoothing frameAt: 22 @ 55) entity equals: #d.
	self assert: (smoothing frameAt: 22 @ 63) entity equals: #d.
	"Zero thickness between the two tails, and before the first one."
	self assert: (smoothing frameAt: 22 @ 38) isNil.
	self assert: (smoothing frameAt: 22 @ 13) isNil.
	self assert: (smoothing frameAt: 22 @ 70) isNil.
	self assert: (smoothing frameAt: 10 @ 38) entity equals: #A
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtIsNilInAHoleBetweenTwoFramesOfTheSameColumn [

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 30).
			(self regionNamed: #B from: 71 to: 100) }.
	self assert: (smoothing frameAt: 10 @ 15) entity equals: #A.
	self assert: (smoothing frameAt: 10 @ 90) entity equals: #B.
	self assert: (smoothing frameAt: 10 @ 50) isNil.
	self assert: (smoothing frameAt: 10 @ 35) isNil.
	self assert: (smoothing frameAt: 10 @ 65) isNil.
	self assert: (smoothing frameAt: 0 @ 50) isNil.
	self assert: (smoothing frameAt: 20 @ 50) isNil
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtIsNilOutsideTheLinesAndTheStack [

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	self assert: (smoothing frameAt: 10 @ -1) isNil.
	self assert: (smoothing frameAt: 10 @ 100.5) isNil.
	self assert: (smoothing frameAt: 10 @ 1000) isNil.
	self assert: (smoothing frameAt: -1 @ 50) isNil.
	self assert: (smoothing frameAt: 41 @ 45) isNil.
	self assert: (smoothing frameAt: 1000 @ 45) isNil.
	"The first and last pixels are inside."
	self assert: (smoothing frameAt: 10 @ 0) entity equals: #A.
	self assert: (smoothing frameAt: 10 @ 100) entity equals: #A.
	"The column 2 is only there between the lines 4 and 6."
	self assert: (smoothing frameAt: 30 @ 10) isNil.
	self assert: (smoothing frameAt: 30 @ 80) isNil.
	self assert: (smoothing frameAt: 30 @ 45) entity equals: #c
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtIsNilOutsideTheTaperedCorners [
	"A ends at the line 3 (bottom y 30): half a width there; B starts at the line 8 (y 70)."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 30).
			(self regionNamed: #B from: 71 to: 100) }.
	self assert: (smoothing frameAt: 5 @ 30) entity equals: #A.
	self assert: (smoothing frameAt: 10 @ 30) entity equals: #A.
	self assert: (smoothing frameAt: 15 @ 30) isNil.
	self assert: (smoothing frameAt: 19 @ 29) isNil.
	self assert: (smoothing frameAt: 19 @ 71) isNil.
	self assert: (smoothing frameAt: 5 @ 71) entity equals: #B
]

{ #category : 'tests - hit test' }
MMCFlameSmoothingTest >> testFrameAtOnTheExactBottomOfALineIncludingTheBorderBetweenTwoFramesOfTheSameColumn [
	"On the bottom of the last line of c and d (y 60) the frame is still hit; on the border between two frames of the same column (y 40) the one starting last is answered; under the bottom nothing is left in column 2."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 40).
			(self regionNamed: #d from: 41 to: 60) }.
	area := self areaOf: #d.
	self assert: area bounds bottom equals: 60.
	self assert: (smoothing frameAt: 30 @ 60) identicalTo: area frame.
	self assert: (smoothing frameAt: 30 @ 60.5) isNil.
	self assert: (smoothing frameAt: 30 @ 40) identicalTo: area frame.
	self assert: (smoothing frameAt: 10 @ 100) entity equals: #A
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameAtOnTheExactTopEdgeOfAColumnTwoChildIsTheChildNotItsParent [
	"c (column 2) starts at y 30: the points of its top edge belong to c, not to the parent A of column 1. Above that, the band of c is a thin tail (thickness 0 at y 25, up to the middle of the line 3): on the boundary shared with A the deepest band, c, is hit, and inside the tail the neighbour frame on the side of the middle of the line, c again, is the owner. Where the band has a zero thickness, A is hit (nothing in the second column)."

	| area top |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	area := self areaOf: #c.
	top := area points select: [ :each | each y = 30 ].
	self assert: top notEmpty.
	top do: [ :each |
		self assert: (smoothing frameAt: each) identicalTo: area frame ].
	self assert: (smoothing frameAt: 20 @ 30) identicalTo: area frame.
	self assert: (smoothing frameAt: 10 @ 30) entity equals: #A.
	"The tail: C2 goes from (20, 25) to (40, 35)."
	self assert: (smoothing frameAt: 20 @ 29.5) entity equals: #c.
	self assert: (smoothing frameAt: 22 @ 27) entity equals: #c.
	self assert: (smoothing frameAt: 25 @ 27) isNil.
	self assert: (smoothing frameAt: 20 @ 25) entity equals: #A.
	self assert: (smoothing frameAt: 20 @ 24) entity equals: #A.
	self assert: (smoothing frameAt: 10 @ 29.5) entity equals: #A
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testFrameBetweenTwoNeighboursOfItsColumnIsARectangle [

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 40).
			(self regionNamed: #d from: 41 to: 60).
			(self regionNamed: #e from: 61 to: 80) }.
	area := self areaOf: #d.
	self assert: area points asArray equals: {
			(20 @ 40).
			(20 @ 60).
			(40 @ 60).
			(40 @ 40) }
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testFrameCoveringAllTheLinesIsARectangleOfFourPoints [

	| area |
	self smoothingOfRegions: { (self regionNamed: #A from: 1 to: 100) }.
	area := self areaOf: #A.
	self assert: area points asArray equals: {
			(0 @ 0).
			(0 @ 100).
			(20 @ 100).
			(20 @ 0) }.
	self assert: area leftCount equals: 2.
	self assert: area bounds equals: (0 @ 0 corner: 20 @ 100).
	self assert: area firstLine equals: 1.
	self assert: area lastLine equals: 10
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameOfASingleIsolatedLineOfTheFirstColumnHasExactBoundsAndATailOnEachSide [
	"Alone in the first column, on one line (y 40 to 50): its stretch is exactly from y 40 to y 50, half a width thick at both ends (10), 20 thick at the middle of the line (y 45). The band goes on as a tail up to the middle of the lines around (y 35 and y 55), with the left edge x = 0."

	| area |
	self smoothingOfRegions:
		{ (self regionNamed: #lone from: 41 to: 50) }.
	area := self areaOf: #lone.
	self assert: area bounds equals: (0 @ 40 corner: 20 @ 50).
	self assert: area points asArray equals: {
			(0 @ 40).
			(0 @ 50).
			(10 @ 50).
			(20 @ 45).
			(10 @ 40) }.
	self assert: (smoothing boundaryAt: 1) asArray equals: {
			(0 @ 0).
			(0 @ 35).
			(20 @ 45).
			(0 @ 55).
			(0 @ 100) }.
	self assert: (smoothing extendedTopOf: area) equals: 35.
	self assert: (smoothing extendedBottomOf: area) equals: 55
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameOfASingleLineHasExactBoundsAndATailOnEachSide [
	"One line (y 50 to 60) in the second column, free on both sides: its stretch is exactly from y 50 to y 60, and it is the part of the band between the boundary C1 (x 20, straight) and C2 (the tail starts at the middle of the line before, y 45, and ends at the middle of the line after, y 65)."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #lone from: 51 to: 60) }.
	area := self areaOf: #lone.
	self assert: area bounds equals: (20 @ 50 corner: 40 @ 60).
	self assert: area points asArray equals: {
			(20 @ 50).
			(20 @ 60).
			(30 @ 60).
			(40 @ 55).
			(30 @ 50) }.
	self assert: area leftCount equals: 2.
	self assert: area firstLine equals: area lastLine.
	self assert: (smoothing boundaryAt: 2) asArray equals: {
			(20 @ 0).
			(20 @ 45).
			(40 @ 55).
			(20 @ 65).
			(20 @ 100) }.
	self assert: (smoothing extendedTopOf: area) equals: 45.
	self assert: (smoothing extendedBottomOf: area) equals: 65
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testFrameOfTwoIsolatedLinesHasExactBoundsAndATailOnEachSide [
	"Two lines (y 40 to 60) in the second column: its stretch is exactly from y 40 to y 60, 20 thick between the middles of its lines (y 45 and y 55), tails up to y 35 and y 65."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #two from: 41 to: 60) }.
	area := self areaOf: #two.
	self assert: area bounds equals: (20 @ 40 corner: 40 @ 60).
	self assert: area points asArray equals: {
			(20 @ 40).
			(20 @ 60).
			(30 @ 60).
			(40 @ 55).
			(40 @ 45).
			(30 @ 40) }.
	self assert: (smoothing boundaryAt: 2) asArray equals: {
			(20 @ 0).
			(20 @ 35).
			(40 @ 45).
			(40 @ 55).
			(20 @ 65).
			(20 @ 100) }.
	self assert: (smoothing extendedTopOf: area) equals: 35.
	self assert: (smoothing extendedBottomOf: area) equals: 65
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testFrameTouchingANeighbourOfItsColumnIsNotTaperedWhereTheyTouch [
	"c (lines 3-4) and d (lines 5-6) are consecutive in the column 2: the width is the same on both sides of y 40."

	| c d |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 40).
			(self regionNamed: #d from: 41 to: 60) }.
	c := self areaOf: #c.
	d := self areaOf: #d.
	self assert: (self xOf: c rightPoints at: 40) equals: 40.
	self assert: (self xOf: d rightPoints at: 40) equals: 40.
	self assert: c bounds bottom equals: 40.
	self assert: d bounds top equals: 40.
	"Only the free ends are oblique: the top of c and the bottom of d."
	self assert: c points size equals: 5.
	self assert: d points size equals: 5.
	self assert: (self xOf: c rightPoints at: 20) equals: 30.
	self assert: (self xOf: d rightPoints at: 60) equals: 30
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testLayoutAndExplicitConstructionGiveTheSamePolygons [

	| other ranges |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	ranges := IdentityDictionary new.
	layout frames do: [ :each |
		ranges at: each put: (each firstLine to: each lastLine) ].
	other := MMCFlameSmoothing
		         frames: layout frames
		         ranges: ranges
		         columnCount: layout columnCount
		         lineTops: ((1 to: 10) collect: [ :i | i - 1 * 10 ])
		         lineBottoms: ((1 to: 10) collect: [ :i | i * 10 ])
		         columnWidth: 20.
	layout frames do: [ :each |
			self
				assert: (other areaOf: each) points asArray
				equals: (smoothing areaOf: each) points asArray ].
	self assert: other bounds equals: smoothing bounds
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testLeftEdgeOfAColumnIsTheRightEdgeOfThePreviousOne [

	| a c d e |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 11 to: 90).
			(self regionNamed: #d from: 31 to: 70).
			(self regionNamed: #e from: 41 to: 60) }.
	a := self areaOf: #A.
	c := self areaOf: #c.
	d := self areaOf: #d.
	e := self areaOf: #e.
	self assertLeftEdgeOf: c meetsRightEdgeOf: a.
	self assertLeftEdgeOf: d meetsRightEdgeOf: c.
	self assertLeftEdgeOf: e meetsRightEdgeOf: d
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testLeftEdgeOfAColumnIsTheRightEdgeOfThePreviousOneOnManyFrames [
	"On a layout of many nested frames (fixed seed), for each pair of polygons of two consecutive columns, the second one being inside the lines of the first one, the edges meet where both exist."

	| checked |
	self smoothingOfRandomRegionsSeed: 11.
	checked := 0.
	smoothing areas do: [ :left |
			smoothing areas do: [ :right |
					(right frame column = (left frame column + 1) and: [
							 right firstLine >= left firstLine and: [
								 right lastLine <= left lastLine ] ]) ifTrue: [
							checked := checked + 1.
							self assertLeftEdgeOf: right meetsRightEdgeOf: left ] ] ].
	self assert: checked > 5
]

{ #category : 'tests - hit' }
MMCFlameSmoothingTest >> testLevelAtIsNilWhereTheThicknessIsZero [
	"The first column only has frames on the lines 1-3 and 8-10: at the middle of the lines 4 to 7 (y 35 to 65) the bands are zero thick, nothing is hit, not even on the boundary x = 0 where they all are; where the band starts again, in the tails, it is hit."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 30).
			(self regionNamed: #B from: 71 to: 100) }.
	self assert: (smoothing levelAt: 0 @ 50) isNil.
	self assert: (smoothing levelAt: 10 @ 50) isNil.
	self assert: (smoothing levelAt: 20 @ 50) isNil.
	self assert: (smoothing levelAt: 0 @ 35) isNil.
	self assert: (smoothing levelAt: 0 @ 65) isNil.
	self assert: (smoothing levelAt: 0 @ 34) equals: 1.
	self assert: (smoothing levelAt: 1 @ 34) equals: 1.
	self assert: (smoothing levelAt: 10 @ 15) equals: 1.
	self assert: (smoothing levelAt: 10 @ 90) equals: 1.
	self assert: (smoothing levelAt: 10 @ -1) isNil.
	self assert: (smoothing levelAt: 10 @ 101) isNil.
	self assert: (smoothing levelAt: 21 @ 15) isNil
]

{ #category : 'tests - hit' }
MMCFlameSmoothingTest >> testLevelAtIsTheDeepestThickBandOnEveryPointOfAGrid [
	"levelAt: answers, on every point of a half pixel grid (vertices, borders, line boundaries and tails included), the level of the reference: the deepest band holding the point whose thickness is not zero; nil otherwise. A band of a zero thickness is never answered, and nothing of the text is left without level (no hole)."

	self sampleLayoutsDo: [
			| bottom right |
			bottom := smoothing lineCount * 10.
			right := smoothing columnCount * 20.
			-2 to: right + 2 by: 0.5 do: [ :x |
					-2 to: bottom + 2 by: 0.5 do: [ :y |
							| level lastBoundary |
							level := smoothing levelAt: x @ y.
							self
								assert: level = (self referenceLevelAt: x @ y)
								description: 'levelAt: differs at ' , (x @ y) printString.
							level ifNotNil: [
								self assert: (smoothing thicknessOf: level atY: y) > 1.0e-6 ].
							(y between: 0 and: bottom) ifTrue: [
									lastBoundary := smoothing xOf: smoothing columnCount atY: y.
									(x >= 0 and: [
										 x <= lastBoundary and: [ lastBoundary > 1.0e-6 ] ])
										ifTrue: [
											self
												deny: level isNil
												description: 'Hole at ' , (x @ y) printString ] ] ] ] ]
]

{ #category : 'tests - hit' }
MMCFlameSmoothingTest >> testLevelAtOnABoundarySharedByTwoBandsIsTheDeepestOne [
	"A (column 1), c (column 2, lines 3 to 6) and d (column 3, lines 4 to 5) are stacked from the left: at y 40 the boundaries are x 20 (A | c) and x 40 (c | d); on both of them the deeper band wins."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 21 to: 60).
			(self regionNamed: #d from: 31 to: 50) }.
	self assert: (smoothing levelAt: 0 @ 40) equals: 1.
	self assert: (smoothing levelAt: 19 @ 40) equals: 1.
	self assert: (smoothing levelAt: 20 @ 40) equals: 2.
	self assert: (smoothing levelAt: 39 @ 40) equals: 2.
	self assert: (smoothing levelAt: 40 @ 40) equals: 3.
	self assert: (smoothing levelAt: 60 @ 40) equals: 3.
	self assert: (smoothing levelAt: 61 @ 40) isNil.
	"Where the deepest band has a zero thickness, the boundary belongs to the one before: C3 = C2 = 40 at y 10."
	self assert: (smoothing levelAt: 20 @ 10) equals: 1.
	self assert: (smoothing levelAt: 21 @ 10) isNil
]

{ #category : 'tests - polylines' }
MMCFlameSmoothingTest >> testLowerIndexInIsTheLastVertexNotBelowTheOrdinate [
	"The index of the last vertex whose ordinate is not below the one given, 0 when all are below."

	| points |
	points := {
		          (0 @ 0).
		          (10 @ 10).
		          (10 @ 20).
		          (0 @ 40) }.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: -1)
		equals: 0.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: 0)
		equals: 1.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: 9.5)
		equals: 1.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: 10)
		equals: 2.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: 25)
		equals: 3.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: 40)
		equals: 4.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: points for: 100)
		equals: 4.
	self
		assert: (MMCFlameSmoothing new lowerIndexIn: #(  ) for: 3)
		equals: 0
]

{ #category : 'tests - polylines' }
MMCFlameSmoothingTest >> testMiddleOfLineIsHalfwayAndPadsOneUnitBeyondTheEnds [
	"The middle of a line is halfway between its top and its bottom; the line 0 and the one after the last are one unit beyond the first and the last middles (padding of the interpolations)."

	self smoothingOfRegions: { (self regionNamed: #A from: 1 to: 100) }.
	self assert: (smoothing middleOfLine: 1) equals: 5.
	self assert: (smoothing middleOfLine: 10) equals: 95.
	self assert: (smoothing middleOfLine: 0) equals: 4.
	self assert: (smoothing middleOfLine: 11) equals: 96
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testNoVertexIsKeptWhereTheWidthDoesNotChangeFromALineToTheNext [
	"The vertex of the middle of a line is not kept when the width is the same on the line before, on it and on the line after (a flat stretch): one frame on the 10 lines gives straight boundaries of two points, and the boundary C2 of a child in the middle has only the 6 vertices of its two ramps and its flat parts."

	self smoothingOfRegions: { (self regionNamed: #A from: 1 to: 100) }.
	self assert: (smoothing boundaryAt: 0) size equals: 2.
	self assert: (smoothing boundaryAt: 1) size equals: 2.
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	self assert: (smoothing boundaryAt: 2) size equals: 6.
	#( 5 15 45 75 85 95 ) do: [ :y |
			self deny:
				((smoothing boundaryAt: 2) anySatisfy: [ :point | point y = y ]) ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testNoVertexOfABoundaryIsCollinearWithItsNeighbours [
	"Collinear vertices are removed: no vertex of a boundary lies on the segment joining its two neighbours (the slope changes at each vertex), on the nested random layouts as well as on the fabricated ones."

	self sampleLayoutsDo: [
			0 to: smoothing columnCount do: [ :level |
					| points |
					points := smoothing boundaryAt: level.
					2 to: points size - 1 do: [ :i |
							| before here after cross |
							before := points at: i - 1.
							here := points at: i.
							after := points at: i + 1.
							cross := here x - before x * (after y - here y)
							         - (here y - before y * (after x - here x)).
							self
								deny: cross abs < 1.0e-9
								description:
								'Collinear vertex ' , here printString , ' on C'
								, level printString ] ] ]
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testParentCoveringAllTheLinesStaysARectangleWhateverItsChildren [

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	area := self areaOf: #A.
	self assert: area points size equals: 4.
	self assert: area bounds equals: (0 @ 0 corner: 20 @ 100)
]

{ #category : 'tests - layouts' }
MMCFlameSmoothingTest >> testSmoothingWithoutAnyLineHasNoBoundaryPointAndNoHit [
	"No line at all: the boundary is empty, whatever the abscissa asked, and nothing is hit."

	| shape |
	shape := MMCFlameSmoothing
		         frames: #(  )
		         ranges: IdentityDictionary new
		         columnCount: 0
		         lineTops: #(  )
		         lineBottoms: #(  )
		         columnWidth: 20.
	self assert: (shape boundaryAt: 0) isEmpty.
	self assert: (shape xOf: 0 atY: 10) equals: 0.
	self assert: (shape levelAt: 0 @ 0) isNil.
	self assert: (shape frameAt: 0 @ 0) isNil.
	self assert: shape bounds isNil
]

{ #category : 'tests - strokes' }
MMCFlameSmoothingTest >> testStrokesAreTheContourOfTheBandsWhenAllAreThick [
	"The first band covering all the lines has one stroke, its right boundary; an isolated frame has one stroke, its tails and its full width included."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	self assert: (smoothing strokesOf: 1) equals: { {
			(20 @ 0).
			(20 @ 100) } }.
	self assert: (smoothing strokesOf: 2) equals: { {
			(20 @ 25).
			(40 @ 35).
			(40 @ 55).
			(20 @ 65) } }.
	self smoothingOfRegions:
		{ (self regionNamed: #lone from: 41 to: 50) }.
	self assert: (smoothing strokesOf: 1) equals: { {
			(0 @ 35).
			(20 @ 45).
			(0 @ 55) } }
]

{ #category : 'tests - strokes' }
MMCFlameSmoothingTest >> testStrokesBetweenTwoOrdinatesAreTheStrokesCutThere [
	"strokesOf:from:to: keeps the pieces of the strokes between the ordinates (the ends interpolated on the boundary); on the whole height it is strokesOf:, and it has nothing where the strokes are not."

	self sampleLayoutsDo: [
			| bottom |
			bottom := smoothing lineCount * 10.
			1 to: smoothing columnCount do: [ :level |
					self
						assert: (smoothing strokesOf: level from: 0 to: bottom)
						equals: (smoothing strokesOf: level).
					(smoothing strokesOf: level from: 12.5 to: 47.5) do: [ :polyline |
							self assert: polyline first y >= 12.5.
							self assert: polyline last y <= 47.5.
							polyline do: [ :point |
									self assert:
										(self
											 isClose: (smoothing xOf: level atY: point y)
											 to: point x) ] ].
					self
						assert: (smoothing strokesOf: level from: -50 to: -10)
						equals: #(  ).
					self
						assert:
						(smoothing strokesOf: level from: bottom + 10 to: bottom + 50)
						equals: #(  ) ] ].
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	self assert: (smoothing strokesOf: 2 from: 30 to: 50) equals: { {
			(30 @ 30).
			(40 @ 35).
			(40 @ 50) } }
]

{ #category : 'tests - strokes' }
MMCFlameSmoothingTest >> testStrokesOfABandWithAHoleAreCutWhereItsThicknessIsZero [
	"The first column has frames on the lines 1-3 and 8-10 only: its right boundary C1 (x 0 in the middle of the text, between y 35 and y 65) is drawn in two pieces, not along the zero thick part."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 30).
			(self regionNamed: #B from: 71 to: 100) }.
	self assert: (smoothing strokesOf: 1) size equals: 2.
	self assert: (smoothing strokesOf: 1) first first y equals: 0.
	self assert: (smoothing strokesOf: 1) first last y equals: 35.
	self assert: (smoothing strokesOf: 1) last first y equals: 65.
	self assert: (smoothing strokesOf: 1) last last y equals: 100
]

{ #category : 'tests - strokes' }
MMCFlameSmoothingTest >> testStrokesOfALevelAreOnlyWhereItsBandIsThick [
	"Every stroke of the level k lies on the boundary C_k (the vertices as the segments), every segment of it has a band of a non zero thickness, and no ordinate where the band has been zero thick all around (quarter pixels) is inside a stroke."

	self sampleLayoutsDo: [
			1 to: smoothing columnCount do: [ :level |
					(smoothing strokesOf: level) do: [ :polyline |
							self assert: polyline size >= 2.
							polyline do: [ :point |
									self assert:
										(self
											 isClose: (smoothing xOf: level atY: point y)
											 to: point x) ].
							polyline overlappingPairsDo: [ :a :b |
									self assert: a y < b y.
									self assert:
										(smoothing thicknessOf: level atY: a y + b y / 2) > 0 ] ].
					0 to: smoothing lineCount * 10 * 4 do: [ :step |
							| y |
							y := step * 0.25.
							((smoothing thicknessOf: level atY: y - 0.25) < 1.0e-9 and: [
									 (smoothing thicknessOf: level atY: y) < 1.0e-9 and: [
										 (smoothing thicknessOf: level atY: y + 0.25) < 1.0e-9 ] ])
								ifTrue: [
										(smoothing strokesOf: level) do: [ :polyline |
											self deny:
												(polyline first y < y and: [ y < polyline last y ]) ] ] ] ] ]
]

{ #category : 'tests - polygons' }
MMCFlameSmoothingTest >> testTaperIsLinearBetweenTheMiddleOfTwoLines [
	"Between the middle of the line 3 (y 25, c absent: width 0) and the one of the line 4 (y 35: 20), the width grows linearly."

	| area |
	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 100).
			(self regionNamed: #c from: 31 to: 60) }.
	area := self areaOf: #c.
	self assert: (self xOf: area rightPoints at: 30) equals: 30.
	self assert: (self xOf: area rightPoints at: 32.5) equals: 35.
	self assert: (self xOf: area rightPoints at: 35) equals: 40.
	self assert: (self xOf: area rightPoints at: 57.5) equals: 35
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testThicknessIsTheWidthOfTheColumnWhereAFrameIsPresentAndZeroWhereItIsAbsent [
	"A band is 20 thick on the middle of the lines covered by one of its frames, 0 on the middle of the others."

	self sampleLayoutsDo: [
			1 to: smoothing columnCount do: [ :level |
					1 to: smoothing lineCount do: [ :line |
							self
								assert: (smoothing thicknessOf: level atY: line * 10 - 5)
								equals: 20 * (self presenceInColumn: level atLine: line) ] ] ]
]

{ #category : 'tests - boundaries' }
MMCFlameSmoothingTest >> testThicknessesOfTheBandsAreNotNegativeAndSumToTheLastBoundary [
	"No hole and no overlap between the bands: on every ordinate (quarter pixels) the thicknesses are not negative, and their sum is the abscissa of the last boundary C_n (the bands follow each other from x = 0)."

	self sampleLayoutsDo: [
			0 to: smoothing lineCount * 10 * 4 do: [ :step |
					| y sum |
					y := step * 0.25.
					sum := 0.
					1 to: smoothing columnCount do: [ :level |
							| thickness |
							thickness := smoothing thicknessOf: level atY: y.
							self
								assert: thickness >= 0
								description:
									'Negative thickness of the band ' , level printString
									, ' at y = ' , y printString.
							sum := sum + thickness ].
					self
						assert:
						(self
							 isClose: sum
							 to: (smoothing xOf: smoothing columnCount atY: y))
						description: 'Thicknesses do not sum up at y = ' , y printString ] ]
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testTopAndBottomFollowIrregularLines [
	"Lines of 10, 30 and 5 pixels (middles y 5, 25 and 42.5): the stretch of the frame of the lines 2 and 3 goes exactly from y 10 to y 45. Its boundary C1 starts at the top of the text with the value of the first line (0, no spike), reaches 20 at the middle of the line 2 (y 25) and ends at the bottom of the last line with its value (20)."

	| frame ranges shape area |
	frame := MMCFlameFrame new
		         column: 1;
		         firstLine: 2;
		         lastLine: 3;
		         yourself.
	ranges := IdentityDictionary new.
	ranges at: frame put: #( 2 3 ).
	shape := MMCFlameSmoothing
		         frames: { frame }
		         ranges: ranges
		         columnCount: 1
		         lineTops: #( 0 10 40 )
		         lineBottoms: #( 10 40 45 )
		         columnWidth: 20.
	area := shape areaOf: frame.
	self assert: area bounds top equals: 10.
	self assert: area bounds bottom equals: 45.
	self assert: shape lineCount equals: 3.
	self assert: (shape boundaryAt: 1) asArray equals: {
			(0 @ 0).
			(0 @ 5).
			(20 @ 25).
			(20 @ 45) }.
	self assert: (shape boundaryAt: 0) asArray equals: {
			(0 @ 0).
			(0 @ 45) }.
	self assert: (shape extendedTopOf: area) equals: 5.
	self assert: (shape extendedBottomOf: area) equals: 45.
	self assert: area points asArray equals: {
			(0 @ 10).
			(0 @ 45).
			(20 @ 45).
			(20 @ 25).
			(5 @ 10) }
]

{ #category : 'tests' }
MMCFlameSmoothingTest >> testTopAndBottomOfEachPolygonAreExactlyTheTopOfItsFirstLineAndTheBottomOfItsLastOne [
	"The bounds of the stretch of each frame are the top of its first line and the bottom of its last one; the tail of its band towards the middle of the absent line before or after is not in the bounds, but in #extendedTopOf: and #extendedBottomOf: (the first and last lines of the text have no tail)."

	self smoothingOfRegions: {
			(self regionNamed: #A from: 1 to: 90).
			(self regionNamed: #c from: 11 to: 50).
			(self regionNamed: #d from: 21 to: 30).
			(self regionNamed: #e from: 61 to: 70).
			(self regionNamed: #f from: 95 to: 100) }.
	self assert: smoothing areas size equals: layout frames size.
	smoothing areas do: [ :each |
			| top bottom |
			top := each firstLine - 1 * 10.
			bottom := each lastLine * 10.
			self assert: each bounds top equals: top.
			self assert: each bounds bottom equals: bottom.
			self assert: each leftPoints first y equals: top.
			self assert: each leftPoints last y equals: bottom.
			self assert: each rightPoints first y equals: top.
			self assert: each rightPoints last y equals: bottom ].
	self assert: (smoothing extendedTopOf: (self areaOf: #A)) equals: 0.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #A))
		equals: 90.
	self assert: (smoothing extendedTopOf: (self areaOf: #f)) equals: 90.
	self
		assert: (smoothing extendedBottomOf: (self areaOf: #f))
		equals: 100
]

{ #category : 'tests - polylines' }
MMCFlameSmoothingTest >> testXInInterpolatesLinearlyAndHoldsTheEndValuesOutsideThePolyline [
	"The abscissa of a polyline at an ordinate: linear between two vertices, the value of the first or of the last vertex out of it, 0 for an empty polyline."

	| points |
	points := {
		          (0 @ 0).
		          (10 @ 10).
		          (10 @ 20).
		          (0 @ 40) }.
	self assert: (MMCFlameSmoothing new xIn: points at: 5) equals: 5.
	self assert: (MMCFlameSmoothing new xIn: points at: 10) equals: 10.
	self assert: (MMCFlameSmoothing new xIn: points at: 15) equals: 10.
	self assert: (MMCFlameSmoothing new xIn: points at: 30) equals: 5.
	self assert: (MMCFlameSmoothing new xIn: points at: -5) equals: 0.
	self assert: (MMCFlameSmoothing new xIn: points at: 50) equals: 0.
	self assert: (MMCFlameSmoothing new xIn: points at: 40) equals: 0.
	self assert: (MMCFlameSmoothing new xIn: #(  ) at: 3) equals: 0
]

{ #category : 'helpers' }
MMCFlameSmoothingTest >> xOf: aChain at: y [
	"The abscissa of the edge aChain (vertices from top to bottom) at the ordinate y, linear between the vertices; nil when y is not between the top and the bottom."

	aChain overlappingPairsDo: [ :a :b |
			(a y < b y and: [ y between: a y and: b y ]) ifTrue: [
				^ a x + (b x - a x * (y - a y) / (b y - a y)) ] ].
	^ nil
]
