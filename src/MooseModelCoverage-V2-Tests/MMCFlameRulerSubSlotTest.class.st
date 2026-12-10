"
UI tests (need a World, skipped headless) of the sub-slots of the flame ruler: sibling frames of a column that share lines are drawn side by side, found by the mouse (box, hit test, tooltip, click, emphasis) and named only when their box is wide enough. Each test opens at most one morph in the world (not a window), deleted in tearDown.
"
Class {
	#name : 'MMCFlameRulerSubSlotTest',
	#superclass : 'TestCase',
	#instVars : [
		'morph',
		'windowCountBefore'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> boxOf: aName in: aRuler [

	^ aRuler boundsOf: (self frameNamed: aName in: aRuler)
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> clickAt: aPoint on: aRuler [

	aRuler mouseDown: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aPoint
			 which: MouseButtonEvent redButton
			 buttons: MouseButtonEvent redButton
			 hand: World activeHand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> frameNamed: aName in: aRuler [

	^ aRuler layout frames detect: [ :each | each entity = aName ]
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> geometry [
	"Ten lines of ten characters. Class (column 1), m1 and m2 side by side on line 2, m3 alone on line 5, n1 n2 n3 sharing line 7 (column 2)."

	^ MMCLayerGeometry
		  profile: (MMCLayerProfile
				   forRegions: {
						   (self region: #Class from: 1 to: 100).
						   (self region: #m1 from: 11 to: 15).
						   (self region: #m2 from: 16 to: 19).
						   (self region: #m3 from: 41 to: 45).
						   (self region: #n1 from: 61 to: 65).
						   (self region: #n2 from: 66 to: 69).
						   (self region: #n3 from: 70 to: 75) }
				   size: 100
				   text: nil)
		  lineCount: 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
		  lineHeight: 10
		  bandWidth: 8
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> openRulerMirrored: aBoolean [
	"The ruler in a text morph of ten lines of ten characters, laid out."

	| ruler |
	ruler := MMCFlameRuler new.
	ruler mirrored: aBoolean.
	ruler geometry: self geometry.
	morph := RubScrolledTextMorph new.
	morph updateTextWith: (String streamContents: [ :s |
				 10 timesRepeat: [
						 s
							 nextPutAll: 'abcdefghi';
							 lf ] ]).
	morph extent: 500 @ 200.
	morph openInWorld.
	morph withRuler: ruler.
	morph manageLayout.
	World doOneCycleNow.
	^ ruler
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> pixelsDrawnForName: aFrame width: aWidth in: aRuler [
	"The number of pixels changed on a blank form by the drawing of the name of aFrame in a box of aWidth pixels at the top of the ruler."

	| form box blank |
	form := Form extent: World extent depth: 32.
	form fillWhite.
	blank := form bits copy.
	box := aRuler bounds left @ (aRuler bounds top + 5) extent:
		       aWidth @ 150.
	aRuler
		drawNameOf: aFrame
		fill: Color red
		in: box
		on: form getCanvas.
	^ (1 to: blank size) count: [ :i |
		  (form bits at: i) ~= (blank at: i) ]
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> region: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	windowCountBefore := SpWindow allInstances size
]

{ #category : 'helpers' }
MMCFlameRulerSubSlotTest >> tearDown [

	morph ifNotNil: [ :m |
			[ m delete ]
				on: Error
				do: [ :e | e return ] ].
	morph := nil.
	super tearDown
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testAFrameWithoutCollisionHasTheWholeColumnBox [

	| ruler box |
	ruler := self openRulerMirrored: false.
	box := self boxOf: #m3 in: ruler.
	self assert: box left equals: (ruler columnLeftOf: 2).
	self assert: box width equals: ruler columnWidth.
	box := self boxOf: #Class in: ruler.
	self assert: box left equals: (ruler columnLeftOf: 1).
	self assert: box width equals: ruler columnWidth
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testClickingEachSiblingSelectsItsOwnEntity [

	| ruler selected |
	ruler := self openRulerMirrored: false.
	selected := OrderedCollection new.
	ruler onSelect: [ :entity | selected add: entity ].
	#( #n1 #n2 #n3 #m2 #m1 ) do: [ :name |
		self clickAt: (self boxOf: name in: ruler) center on: ruler ].
	self assert: selected asArray equals: #( #n1 #n2 #n3 #m2 #m1 )
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testClickingOutsideEverySubBoxSelectsNothing [

	| ruler selected box |
	ruler := self openRulerMirrored: false.
	selected := OrderedCollection new.
	ruler onSelect: [ :entity | selected add: entity ].
	box := self boxOf: #m2 in: ruler.
	self clickAt: box right @ box center y on: ruler.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testEmphasisAccentsOnlyTheEmphasizedSibling [

	| ruler |
	ruler := self openRulerMirrored: false.
	ruler emphasizedEntity: #m1.
	self assert: (ruler isAccented: (self frameNamed: #m1 in: ruler)).
	self deny: (ruler isAccented: (self frameNamed: #m2 in: ruler)).
	self
		assert: (ruler alphaOf: (self frameNamed: #m1 in: ruler))
		equals: 1.
	self assert: (ruler alphaOf: (self frameNamed: #m2 in: ruler)) < 1.
	ruler emphasizedEntity: #m2.
	self deny: (ruler isAccented: (self frameNamed: #m1 in: ruler)).
	self assert: (ruler isAccented: (self frameNamed: #m2 in: ruler))
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testFixtureHasTheExpectedSubSlots [

	| ruler |
	ruler := self openRulerMirrored: false.
	self assert: (self frameNamed: #m1 in: ruler) subSlot equals: 0.
	self assert: (self frameNamed: #m1 in: ruler) subSlotCount equals: 2.
	self assert: (self frameNamed: #m2 in: ruler) subSlot equals: 1.
	self assert: (self frameNamed: #m2 in: ruler) subSlotCount equals: 2.
	self assert: (self frameNamed: #m3 in: ruler) subSlotCount equals: 1.
	self
		assert: (self frameNamed: #Class in: ruler) subSlotCount
		equals: 1.
	#( #n1 #n2 #n3 ) doWithIndex: [ :name :index |
			self
				assert: (self frameNamed: name in: ruler) subSlot
				equals: index - 1.
			self
				assert: (self frameNamed: name in: ruler) subSlotCount
				equals: 3 ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testFrameAtPointAnswersTheFrameOnTheFirstPixelRowOfItsBox [
	"Regression: a line is [top, bottom), top inclusive. The first pixel row of a box lying on a line top answers its frame (it used to answer nil), in both modes. Expectations are computed from the laid out fixture."

	#( false true ) do: [ :mirrored |
			| ruler m1 m3 lastBottom |
			ruler := self openRulerMirrored: mirrored.
			m1 := self boxOf: #m1 in: ruler.
			m3 := self boxOf: #m3 in: ruler.
			#( #m1 #m2 #m3 #n1 #n2 #n3 #Class ) do: [ :name |
					| box |
					box := self boxOf: name in: ruler.
					self
						assert: (ruler frameAtPoint: box topLeft)
						identicalTo: (self frameNamed: name in: ruler).
					self
						assert: (ruler frameAtPoint: box center x @ box top)
						identicalTo: (self frameNamed: name in: ruler).
					self
						assert: (ruler frameAtPoint: box bottomRight - 1)
						identicalTo: (self frameNamed: name in: ruler).
					{
						(box center x @ (box top - 1)).
						(box center x @ box bottom) } do: [ :point |
							| expected |
							expected := ruler layout frames
								            detect: [ :each |
								            (ruler boundsOf: each) containsPoint: point ]
								            ifNone: [ nil ].
							self assert: (ruler frameAtPoint: point) identicalTo: expected ] ].
			self assert: (ruler frameAtPoint: m1 center x @ (m1 top - 1)) isNil.
			self assert: (ruler frameAtPoint: m3 center x @ (m3 top - 1)) isNil.
			self assert: (ruler frameAtPoint: m3 center x @ m3 bottom) isNil.
			lastBottom := ruler scrollShift y
			              + (ruler instVarNamed: 'spansLines') last bottom.
			self assert: (ruler frameAtPoint: m3 center x @ lastBottom) isNil.
			self assert:
				(ruler frameAtPoint: m3 center x @ (lastBottom + 5)) isNil.
			morph delete.
			morph := nil ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testGroupOutlineEnclosesTheBoxesAndIsNeverAHitTarget [
	"The dashed outline of m1/m2 and of n1/n2/n3 encloses their boxes and spans the column; lone frames have none. Whatever the pixel of the outline (its first row included), the hit test answers the frame whose box contains it, or nil: never something for the outline itself."

	#( false true ) do: [ :mirrored |
			| ruler |
			ruler := self openRulerMirrored: mirrored.
			self assert:
				(ruler groupOutlineBoundsOf: (self frameNamed: #m3 in: ruler))
					isNil.
			self assert:
				(ruler groupOutlineBoundsOf: (self frameNamed: #Class in: ruler))
					isNil.
			#( #( #m1 #m2 ) #( #n1 #n2 #n3 ) ) do: [ :names |
					| outline frames |
					frames := names collect: [ :each |
						          self frameNamed: each in: ruler ].
					outline := ruler groupOutlineBoundsOf: frames first.
					self
						assert: outline
						equals: (ruler groupOutlineBoundsOf: frames last).
					self assert: outline left equals: (ruler columnLeftOf: 2).
					self assert: outline width equals: ruler columnWidth.
					names do: [ :each |
						self assert:
							(outline containsRect: (self boxOf: each in: ruler)) ].
					outline top to: outline bottom - 1 do: [ :y |
							| point expected |
							point := outline center x @ y.
							expected := names
								            detect: [ :each |
								            (self boxOf: each in: ruler) containsPoint: point ]
								            ifNone: [ nil ].
							self
								assert: (ruler frameAtPoint: point)
								identicalTo:
								(expected ifNotNil: [ :name | self frameNamed: name in: ruler ]) ] ].
			morph delete.
			morph := nil ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testHitTestOnTheLoneFrameIsTheSameAcrossTheWholeColumn [

	| ruler box |
	ruler := self openRulerMirrored: false.
	box := self boxOf: #m3 in: ruler.
	box left to: box right - 1 do: [ :x |
			self
				assert: (ruler frameAtPoint: x @ box center y)
				identicalTo: (self frameNamed: #m3 in: ruler) ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testHitTestsOfSiblingsInBothModes [
	"The centre of each box answers its frame in both modes, the margin of the line above a lone frame, the gap between stacked siblings and the outer side of the diagram answer nil."

	#( false true ) do: [ :mirrored |
			| ruler a b lone outside |
			ruler := self openRulerMirrored: mirrored.
			a := self boxOf: #m1 in: ruler.
			b := self boxOf: #m2 in: ruler.
			lone := self boxOf: #m3 in: ruler.
			#( #m1 #m2 #m3 #n1 #n2 #n3 #Class ) do: [ :name |
					self
						assert:
						(ruler frameAtPoint: (self boxOf: name in: ruler) center)
						identicalTo: (self frameNamed: name in: ruler) ].
			"The corners of a stacked box, its very first row (topLeft) included: a line is [top, bottom), top inclusive."
			self
				assert: (ruler frameAtPoint: a topLeft)
				identicalTo: (self frameNamed: #m1 in: ruler).
			self
				assert: (ruler frameAtPoint: a bottomRight - 1)
				identicalTo: (self frameNamed: #m1 in: ruler).
			self
				assert: (ruler frameAtPoint: b topLeft)
				identicalTo: (self frameNamed: #m2 in: ruler).
			self
				assert: (ruler frameAtPoint: b bottomRight - 1)
				identicalTo: (self frameNamed: #m2 in: ruler).
			self
				assert: (ruler frameAtPoint: lone topLeft)
				identicalTo: (self frameNamed: #m3 in: ruler).
			"The margin freed by the 10 % thinner boxes."
			a bottom < b top ifTrue: [
				self assert: (ruler frameAtPoint: a center x @ a bottom) isNil ].
			self assert:
				(ruler frameAtPoint: lone center x @ (lone top - 1)) isNil.
			self assert:
				(ruler frameAtPoint: lone center x @ lone bottom) isNil.
			"The outer side of the diagram."
		outside := mirrored
			           ifTrue: [ (ruler columnLeftOf: ruler layout columnCount) - 1 ]
			           ifFalse: [ (ruler columnLeftOf: ruler layout columnCount) + ruler columnWidth ].
		self assert: (ruler frameAtPoint: outside @ a center y) isNil.
		morph delete.
			morph := nil ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testHitTestsOfThreeSiblingsOnEveryPixel [

	| ruler |
	ruler := self openRulerMirrored: false.
	#( #n1 #n2 #n3 ) do: [ :name |
			| box |
			box := self boxOf: name in: ruler.
			box left to: box right - 1 do: [ :x |
					self
						assert: (ruler frameAtPoint: x @ box center y)
						identicalTo: (self frameNamed: name in: ruler) ] ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testLineIndexBelowResolvesLineBoundariesTopInclusiveBottomExclusive [
	"UI only (needs the laid out spans of a ruler): lineIndexBelow: answers the first line whose bottom is strictly greater than the number: the top of a line and its last pixel are that line, its bottom is the next line, past the last bottom it is the count + 1."

	#( false true ) do: [ :mirrored |
			| ruler lines |
			ruler := self openRulerMirrored: mirrored.
			self assert: ruler currentSpans isNotNil.
			lines := ruler instVarNamed: 'spansLines'.
			self assert: lines size > 1.
			lines doWithIndex: [ :line :index |
					self assert: (ruler lineIndexBelow: line top) equals: index.
					self
						assert: (ruler lineIndexBelow: line bottom - 1)
						equals: index.
					self
						assert: (ruler lineIndexBelow: line bottom)
						equals: index + 1 ].
			self
				assert: (ruler lineIndexBelow: lines last bottom + 10)
				equals: lines size + 1.
			morph delete.
			morph := nil ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testMirroredSiblingBoxesKeepTheSameVerticalNumbersAndOnlyTheColumnMoves [
	"Stacking is along the line axis: the mirroring changes only x (the columns), never the order or the y of the boxes."

	| normal mirrored |
	normal := Dictionary new.
	mirrored := Dictionary new.
	#( false true ) do: [ :isMirrored |
			| ruler dictionary |
			ruler := self openRulerMirrored: isMirrored.
			dictionary := isMirrored
				              ifTrue: [ mirrored ]
				              ifFalse: [ normal ].
			#( #m1 #m2 #m3 #n1 #n2 #n3 #Class ) do: [ :each |
				dictionary at: each put: (self boxOf: each in: ruler) ].
			self
				assert: (dictionary at: #m1) left
				equals: (dictionary at: #m2) left.
			self assert: (dictionary at: #m1) top < (dictionary at: #m2) top.
			self assert: (dictionary at: #n1) top < (dictionary at: #n2) top.
			self assert: (dictionary at: #n2) top < (dictionary at: #n3) top.
			self
				assert: (dictionary at: #n1) left
				equals: (ruler columnLeftOf: 2).
			morph delete.
			morph := nil ].
	normal keysAndValuesDo: [ :name :box |
			self assert: (mirrored at: name) top equals: box top.
			self assert: (mirrored at: name) bottom equals: box bottom.
			self assert: (mirrored at: name) width equals: box width ].
	self assert: (mirrored at: #m1) left < (normal at: #m1) left
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testNamesAreOmittedInTooNarrowBoxesAndDrawnInWideEnoughOnes [
	"The rule (width >= font height + 2) is applied to the box given: drawn on a form, a name leaves pixels in a wide box and none in a narrow one."

	| ruler minimum frame |
	ruler := self openRulerMirrored: false.
	minimum := MMCFlameLayout minimumNameColumnWidthForFontHeight:
		           ruler labelFont height.
	frame := self frameNamed: #n1 in: ruler.
	self
		assert:
		(self pixelsDrawnForName: frame width: minimum - 1 in: ruler)
		equals: 0.
	self
		assert: (self pixelsDrawnForName: frame width: 1 in: ruler)
		equals: 0.
	self assert:
		(self pixelsDrawnForName: frame width: minimum in: ruler) > 0.
	self assert:
		(self pixelsDrawnForName: frame width: minimum * 2 in: ruler) > 0
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testNoSpWindowIsLeftOpen [

	self openRulerMirrored: false.
	self assert: SpWindow allInstances size equals: windowCountBefore
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testSiblingBoxesAreStackedTopToBottomInTheTextOrder [
	"m1 and m2 share line 2: same column, same x extent (the whole column), m1 on top, m2 below, never overlapping, each at least one pixel high."

	| ruler a b |
	ruler := self openRulerMirrored: false.
	a := self boxOf: #m1 in: ruler.
	b := self boxOf: #m2 in: ruler.
	self assert: a left equals: b left.
	self assert: a right equals: b right.
	self assert: a left equals: (ruler columnLeftOf: 2).
	self assert: a width equals: ruler columnWidth.
	self assert: a top < b top.
	self assert: a bottom <= b top.
	self assert: a height >= 1.
	self assert: b height >= 1.
	self assert: (a height - b height) abs <= 1.
	self deny: (a intersects: b)
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testStackedSiblingsHaveTheFullColumnWidthForTheirNames [
	"The name rule (width >= font height + 2) is applied to the real box of each frame: stacked siblings keep the whole column width, like a lone frame, so they are all drawn or all omitted together."

	| ruler minimum |
	ruler := self openRulerMirrored: false.
	minimum := MMCFlameLayout minimumNameColumnWidthForFontHeight:
		           ruler labelFont height.
	#( #n1 #m1 #m3 #Class ) do: [ :name |
			| box drawn |
			box := self boxOf: name in: ruler.
			drawn := self
				         pixelsDrawnForName: (self frameNamed: name in: ruler)
				         width: box width
				         in: ruler.
			self assert: drawn > 0 equals: box width >= minimum ].
	self
		assert: (self boxOf: #n1 in: ruler) width
		equals: (self boxOf: #m3 in: ruler) width
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testThreeSiblingBoxesAreStackedAndShareTheColumnExtent [
	"n1 n2 n3 share line 7: three boxes of the column 2, top to bottom in the text order, the same x extent, none overlapping, all inside the line band of the group."

	| ruler boxes outline |
	ruler := self openRulerMirrored: false.
	boxes := #( #n1 #n2 #n3 ) collect: [ :each |
		         self boxOf: each in: ruler ].
	boxes do: [ :each |
			self assert: each left equals: (ruler columnLeftOf: 2).
			self assert: each width equals: ruler columnWidth.
			self assert: each height >= 1 ].
	boxes allButLast with: boxes allButFirst do: [ :a :b |
			self assert: a top < b top.
			self assert: a bottom <= b top ].
	outline := ruler groupOutlineBoundsOf:
		           (self frameNamed: #n1 in: ruler).
	boxes do: [ :each | self assert: (outline containsRect: each) ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testTooltipNamesTheSiblingUnderThePoint [

	#( false true ) do: [ :mirrored |
			| ruler a b |
			ruler := self openRulerMirrored: mirrored.
			#( #m1 #m2 #n1 #n2 #n3 ) do: [ :name |
					| frame tooltip |
					frame := self frameNamed: name in: ruler.
					tooltip := ruler tooltipAt: (self boxOf: name in: ruler) center.
					self assert: tooltip equals: (ruler frameTooltipOf: frame).
					self assert: (tooltip includesSubstring: name asString) ].
			a := self boxOf: #m1 in: ruler.
			b := self boxOf: #m2 in: ruler.
			self
				assert: (ruler tooltipAt: (mirrored
							  ifTrue: [ (a left min: b left) - 1 @ a center y ]
							  ifFalse: [ (a right max: b right) @ a center y ]))
				equals: nil.
			morph delete.
			morph := nil ]
]
