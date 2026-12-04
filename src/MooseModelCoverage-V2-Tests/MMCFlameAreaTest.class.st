"
Pure tests (no Morph, no World) of MMCFlameArea: the polygon of a frame of the smoothed flame diagram (vertices, edges, bounds, hit test with the even-odd rule, translation and inset).
"
Class {
	#name : 'MMCFlameAreaTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'fixture' }
MMCFlameAreaTest >> hexagon [
	"Straight left edge x = 20, the right one is oblique at the top (30 at 30, 40 at 35) and at the bottom (40 at 55, 30 at 60): a child in the middle of its parent."

	^ MMCFlameArea new
		  points: {
				  (20 @ 30).
				  (20 @ 60).
				  (30 @ 60).
				  (40 @ 55).
				  (40 @ 35).
				  (30 @ 30) }
		  leftCount: 2
		  firstLine: 4
		  lastLine: 6;
		  yourself
]

{ #category : 'fixture' }
MMCFlameAreaTest >> pentagram [
	"The five pointed star drawn in one stroke (a self crossing polygon centred on 100 @ 100): with the even-odd rule its central pentagon is a hole."

	| vertices |
	vertices := #( 0 2 4 1 3 ) collect: [ :k |
			            | angle |
			            angle := (k * 72 - 90) degreesToRadians.
			            100 + (90 * angle cos) @ (100 + (90 * angle sin)) ].
	^ MMCFlameArea new
		  points: vertices
		  leftCount: 2
		  firstLine: 1
		  lastLine: 1;
		  yourself
]

{ #category : 'fixture' }
MMCFlameAreaTest >> rectangle [
	"20 wide, 100 high, lines 1 to 10: 2 vertices on the left edge (top to bottom), 2 on the right one."

	^ MMCFlameArea new
		  points: {
				  (0 @ 0).
				  (0 @ 100).
				  (20 @ 100).
				  (20 @ 0) }
		  leftCount: 2
		  firstLine: 1
		  lastLine: 10;
		  yourself
]

{ #category : 'tests' }
MMCFlameAreaTest >> testAccessorsAnswerWhatWasSet [
	"The frame, the vertices, the number of left vertices and the lines."

	| area frame |
	frame := MMCFlameFrame new.
	area := self rectangle
		        frame: frame;
		        yourself.
	self assert: area frame identicalTo: frame.
	self assert: area leftCount equals: 2.
	self assert: area firstLine equals: 1.
	self assert: area lastLine equals: 10.
	self assert: area points size equals: 4
]

{ #category : 'tests' }
MMCFlameAreaTest >> testBoundsAreTheSmallestRectangleOfTheVertices [

	self assert: self rectangle bounds equals: (0 @ 0 corner: 20 @ 100).
	self assert: self hexagon bounds equals: (20 @ 30 corner: 40 @ 60).
	self assert: self uShape bounds equals: (0 @ 0 corner: 30 @ 10)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testEvenOddRuleMakesTheCentreOfASelfCrossingPolygonAHole [
	"Even-odd: a point covered by two layers of the outline is outside (the non zero rule would say inside)."

	| area |
	area := self pentagram.
	self deny: (area containsPoint: 100 @ 100).
	self deny: (area containsPoint: 105 @ 95).
	"In a tip of the star: inside."
	self assert: (area containsPoint: 100 @ 20).
	self assert: (area containsPoint: 100 @ 12).
	"Outside the star but inside its bounds."
	self deny:
		(area containsPoint: area bounds left + 1 @ area bounds bottom - 1)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testEvenOddRuleOnAConcavePolygon [

	| area |
	area := self uShape.
	"In the arms and in the bottom of the U."
	self assert: (area containsPoint: 5 @ 2).
	self assert: (area containsPoint: 25 @ 2).
	self assert: (area containsPoint: 15 @ 8).
	"In the notch (inside the bounds, outside the polygon)."
	self deny: (area containsPoint: 15 @ 2).
	self deny: (area containsPoint: 12 @ 4).
	"On the edges of the notch."
	self assert: (area containsPoint: 10 @ 2).
	self assert: (area containsPoint: 15 @ 5).
	self assert: (area containsPoint: 20 @ 3)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testHexagonContainsItsVerticesAndItsObliqueBorders [

	| area |
	area := self hexagon.
	area points do: [ :each | self assert: (area containsPoint: each) ].
	"The middle of the oblique edges."
	self assert: (area containsPoint: 35 @ 32.5).
	self assert: (area containsPoint: 35 @ 57.5).
	"On the straight edges and inside."
	self assert: (area containsPoint: 20 @ 45).
	self assert: (area containsPoint: 40 @ 45).
	self assert: (area containsPoint: 30 @ 45).
	self assert: (area containsPoint: 25 @ 31)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testHexagonDoesNotContainTheTaperedCornersNorWhatIsOutside [

	| area |
	area := self hexagon.
	"The corners of the bounds cut by the oblique edges."
	self deny: (area containsPoint: 40 @ 30).
	self deny: (area containsPoint: 40 @ 60).
	self deny: (area containsPoint: 39 @ 31).
	self deny: (area containsPoint: 39 @ 59).
	"Just outside an oblique edge, and outside the bounds."
	self deny: (area containsPoint: 35.5 @ 32.5).
	self assert: (area containsPoint: 34.5 @ 32.5).
	self deny: (area containsPoint: 19 @ 45).
	self deny: (area containsPoint: 41 @ 45).
	self deny: (area containsPoint: 30 @ 29).
	self deny: (area containsPoint: 30 @ 61)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testInsetPointsByBringsTheEdgesCloserAndKeepsTheTopAndBottomInside [
	"Left vertices to the right, right ones to the left, top ones down and bottom ones up."

	| area inset |
	area := self rectangle.
	inset := area insetPointsBy: 1.
	self assert: inset asArray equals: {
			(1 @ 1).
			(1 @ 99).
			(19 @ 99).
			(19 @ 1) }.
	"The area itself is not changed."
	self assert: area points first equals: 0 @ 0.
	self assert: area bounds equals: (0 @ 0 corner: 20 @ 100)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testInsetPointsByOnAnObliqueAreaOnlyMovesTheEdgesAndTheEndVertices [

	| inset |
	inset := self hexagon insetPointsBy: 2.
	self assert: inset size equals: 6.
	"Left edge: 2 pixels to the right, the top vertex down, the bottom one up."
	self assert: (inset at: 1) equals: 22 @ 32.
	self assert: (inset at: 2) equals: 22 @ 58.
	"Right edge: 2 pixels to the left, the bottom vertex up, the top one down."
	self assert: (inset at: 3) equals: 28 @ 58.
	self assert: (inset at: 4) equals: 38 @ 55.
	self assert: (inset at: 5) equals: 38 @ 35.
	self assert: (inset at: 6) equals: 28 @ 32
]

{ #category : 'tests' }
MMCFlameAreaTest >> testLeftPointsAreTheLeftEdgeFromTopToBottom [

	self assert: self hexagon leftPoints asArray equals: {
			(20 @ 30).
			(20 @ 60) }.
	self assert: self rectangle leftPoints asArray equals: {
			(0 @ 0).
			(0 @ 100) }
]

{ #category : 'tests' }
MMCFlameAreaTest >> testPointsTranslatedByMovesEachVertexAndKeepsTheArea [

	| area moved |
	area := self hexagon.
	moved := area pointsTranslatedBy: 100 @ -20.
	self assert: moved asArray equals: {
			(120 @ 10).
			(120 @ 40).
			(130 @ 40).
			(140 @ 35).
			(140 @ 15).
			(130 @ 10) }.
	self assert: area points first equals: 20 @ 30.
	self assert: area bounds equals: (20 @ 30 corner: 40 @ 60)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testPointsTranslatedByZeroAreTheVertices [

	self
		assert: (self hexagon pointsTranslatedBy: 0 @ 0) asArray
		equals: self hexagon points asArray
]

{ #category : 'tests' }
MMCFlameAreaTest >> testRectangleContainsItsInsideAndItsBorder [

	| area |
	area := self rectangle.
	self assert: (area containsPoint: 10 @ 50).
	self assert: (area containsPoint: 0.5 @ 0.5).
	"Borders and vertices are inside."
	self assert: (area containsPoint: 0 @ 50).
	self assert: (area containsPoint: 20 @ 50).
	self assert: (area containsPoint: 10 @ 0).
	self assert: (area containsPoint: 10 @ 100).
	area points do: [ :each | self assert: (area containsPoint: each) ]
]

{ #category : 'tests' }
MMCFlameAreaTest >> testRectangleDoesNotContainWhatIsOutside [

	| area |
	area := self rectangle.
	self deny: (area containsPoint: -1 @ 50).
	self deny: (area containsPoint: 21 @ 50).
	self deny: (area containsPoint: 10 @ -1).
	self deny: (area containsPoint: 10 @ 101).
	self deny: (area containsPoint: 20.5 @ 100.5).
	self deny: (area containsPoint: 1000 @ 1000)
]

{ #category : 'tests' }
MMCFlameAreaTest >> testRightPointsAreTheRightEdgeFromTopToBottom [

	self assert: self hexagon rightPoints asArray equals: {
			(30 @ 30).
			(40 @ 35).
			(40 @ 55).
			(30 @ 60) }.
	self assert: self rectangle rightPoints asArray equals: {
			(20 @ 0).
			(20 @ 100) }
]

{ #category : 'fixture' }
MMCFlameAreaTest >> uShape [
	"A concave polygon: a U opened at the top, the notch being x in 10 to 20 and y in 0 to 5."

	^ MMCFlameArea new
		  points: {
				  (0 @ 0).
				  (0 @ 10).
				  (30 @ 10).
				  (30 @ 0).
				  (20 @ 0).
				  (20 @ 5).
				  (10 @ 5).
				  (10 @ 0) }
		  leftCount: 2
		  firstLine: 1
		  lastLine: 1;
		  yourself
]
