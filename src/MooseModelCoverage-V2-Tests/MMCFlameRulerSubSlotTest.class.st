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
	"Centre, edges of the sibling boxes, the neighbour column and the outer side of the diagram: the right frame or nil."

	#( false true ) do: [ :mirrored |
			| ruler a b y outside |
			ruler := self openRulerMirrored: mirrored.
			a := self boxOf: #m1 in: ruler.
			b := self boxOf: #m2 in: ruler.
			y := a center y.
			self
				assert: (ruler frameAtPoint: a center)
				identicalTo: (self frameNamed: #m1 in: ruler).
			self
				assert: (ruler frameAtPoint: b center)
				identicalTo: (self frameNamed: #m2 in: ruler).
			self
				assert: (ruler frameAtPoint: a left @ y)
				identicalTo: (self frameNamed: #m1 in: ruler).
			self
				assert: (ruler frameAtPoint: a right - 1 @ y)
				identicalTo: (self frameNamed: #m1 in: ruler).
			self
				assert: (ruler frameAtPoint: b left @ y)
				identicalTo: (self frameNamed: #m2 in: ruler).
			self
				assert: (ruler frameAtPoint: b right - 1 @ y)
				identicalTo: (self frameNamed: #m2 in: ruler).
			"Column 1 (the enclosing Class) is the neighbour on the text side of column 2: outside the siblings' boxes the hit is the Class, and past the diagram nothing."
			outside := mirrored
				           ifTrue: [ (a left min: b left) - 1 @ y ]
				           ifFalse: [ (a right max: b right) @ y ].
			self assert: (ruler frameAtPoint: outside) isNil.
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
MMCFlameRulerSubSlotTest >> testMirroredSiblingBoxesAreInReversedOrder [

	| ruler a b |
	ruler := self openRulerMirrored: true.
	a := self boxOf: #m1 in: ruler.
	b := self boxOf: #m2 in: ruler.
	self assert: b right equals: a left.
	self deny: (a intersects: b).
	self
		assert: (self boxOf: #m3 in: ruler) width
		equals: ruler columnWidth.
	self
		assert: (self boxOf: #n3 in: ruler) left
		equals: (ruler columnLeftOf: 2)
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testNamesAreOmittedInTooNarrowSubBoxesAndDrawnInWideEnoughOnes [
	"The rule (width >= font height + 2) is applied to the sub-box, not to the column: drawn on a form, a name leaves pixels in a wide box and none in a narrow one."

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
MMCFlameRulerSubSlotTest >> testSiblingBoxesAreDisjointAndSideBySideInTheTextOrder [

	| ruler a b |
	ruler := self openRulerMirrored: false.
	a := self boxOf: #m1 in: ruler.
	b := self boxOf: #m2 in: ruler.
	self assert: a right equals: b left.
	self assert: a left < b left.
	self assert: a top equals: b top.
	self assert: a bottom equals: b bottom.
	self deny: (a intersects: b)
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testSiblingBoxesTileTheColumnBox [

	| ruler left boxes |
	ruler := self openRulerMirrored: false.
	left := ruler columnLeftOf: 2.
	boxes := #( #n1 #n2 #n3 ) collect: [ :each |
		         self boxOf: each in: ruler ].
	self assert: boxes first left equals: left.
	self assert: boxes last right equals: left + ruler columnWidth.
	boxes allButLast
		with: boxes allButFirst
		do: [ :a :b | self assert: a right equals: b left ].
	boxes doWithIndex: [ :box :index |
			self assert: box left equals: (MMCFlameLayout
					 subBoxLeftOf: left
					 width: ruler columnWidth
					 slot: index - 1
					 count: 3
					 mirrored: false) ]
]

{ #category : 'tests' }
MMCFlameRulerSubSlotTest >> testSubBoxesOfTheNarrowColumnAreTooNarrowForANameButTheLoneFrameIsNot [
	"The name rule is applied to the real box of each frame: the drawing of the name in the sub-box of a sibling leaves pixels exactly when that sub-box is wide enough."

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
	self assert:
		(self boxOf: #n1 in: ruler) width
		< (self boxOf: #m3 in: ruler) width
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
