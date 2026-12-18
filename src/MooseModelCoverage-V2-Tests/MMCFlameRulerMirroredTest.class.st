"
UI-only tests (need a World, skipped otherwise, NOT for CI) of the mirrored mode of MMCFlameRuler on a real RubScrolledTextMorph.
"
Class {
	#name : 'MMCFlameRulerMirroredTest',
	#superclass : 'TestCase',
	#instVars : [
		'morph',
		'windowCountBefore'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCFlameRulerMirroredTest >> boundsOfFrameNamed: aName in: aRuler [

	^ aRuler boundsOf: (self frameNamed: aName in: aRuler)
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> frameNamed: aName in: aRuler [

	^ aRuler layout frames detect: [ :each | each entity = aName ]
]

{ #category : 'helpers' }
MMCFlameRulerMirroredTest >> geometry [

	^ MMCLayerGeometry
		  profile: (MMCLayerProfile
				   forRegions: {
						   (MMCEntityRegion
							    entity: #ClassA
							    anchor: nil
							    interval: (1 to: 90)
							    text: '').
						   (MMCEntityRegion
							    entity: #m1
							    anchor: nil
							    interval: (11 to: 30)
							    text: '') }
				   size: 100
				   text: nil)
		  lineCount: 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
		  lineHeight: 10
		  bandWidth: 8
]

{ #category : 'helpers' }
MMCFlameRulerMirroredTest >> openMorphWith: aCollectionOfRulers [
	"Ten lines of ten characters, the rulers added in order."

	morph := RubScrolledTextMorph new.
	morph updateTextWith: (String streamContents: [ :s |
				 10 timesRepeat: [
						 s
							 nextPutAll: 'abcdefghi';
							 lf ] ]).
	morph extent: 500 @ 200.
	morph openInWorld.
	aCollectionOfRulers do: [ :each | morph withRuler: each ].
	morph manageLayout.
	World doOneCycleNow.
	^ morph
]

{ #category : 'helpers' }
MMCFlameRulerMirroredTest >> rulerMirrored: aBoolean [

	| ruler |
	ruler := MMCFlameRuler new.
	ruler mirrored: aBoolean.
	ruler geometry: self geometry.
	^ ruler
]

{ #category : 'helpers' }
MMCFlameRulerMirroredTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	windowCountBefore := SpWindow allInstances size
]

{ #category : 'helpers' }
MMCFlameRulerMirroredTest >> tearDown [

	morph ifNotNil: [ :m |
			[ m delete ]
				on: Error
				do: [ :e | e return ] ].
	morph := nil.
	super tearDown
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testFrameAtPointAgreesWithBoundsInBothModes [
	"The centre of the box of every frame hits that frame, the point just outside (text side padding, other side) hits nothing."

	#( true false ) do: [ :mirrored |
			| ruler |
			ruler := self rulerMirrored: mirrored.
			self openMorphWith: { ruler }.
			ruler layout frames do: [ :frame |
					| box |
					box := ruler boundsOf: frame.
					self assert: (ruler frameAtPoint: box center) identicalTo: frame.
					self
						assert: (ruler frameAtPoint: box topLeft + (1 @ 1))
						identicalTo: frame.
					self
						assert: (ruler frameAtPoint: box bottomRight - (1 @ 1))
						identicalTo: frame ].
			self assert:
				(ruler frameAtPoint: ruler bounds left @ ruler bounds center y)
					isNil.
			self assert:
				(ruler frameAtPoint:
					 ruler bounds right - 1 @ ruler bounds center y) isNil.
			morph delete.
			morph := nil ]
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testFrameAtPointInsideTheRightColumn [
	"Mirrored: the column next to the text (right) is ClassA, the one further left is m1 (lines 2 to 3); normal: the opposite."

	| ruler a m y |
	ruler := self rulerMirrored: true.
	self openMorphWith: { ruler }.
	a := self boundsOfFrameNamed: #ClassA in: ruler.
	m := self boundsOfFrameNamed: #m1 in: ruler.
	y := m center y.
	self
		assert: (ruler frameAtPoint: a center x @ y) entity
		equals: #ClassA.
	self assert: (ruler frameAtPoint: m center x @ y) entity equals: #m1.
	self assert: (ruler frameAtPoint: a center x @ (a top - 1)) isNil
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testHandleAndSeparatorOnTheTextSideEdge [

	| mirroredRuler normalRuler |
	mirroredRuler := self rulerMirrored: true.
	self openMorphWith: { mirroredRuler }.
	self
		assert: mirroredRuler resizeHandleBounds right
		equals: mirroredRuler bounds right.
	self
		assert: mirroredRuler resizeHandleBounds width
		equals: mirroredRuler handleWidth.
	self
		assert: mirroredRuler resizeHandleBounds height
		equals: mirroredRuler bounds height.
	self
		assert: mirroredRuler verticalSeparatorBounds right
		equals: mirroredRuler bounds right.
	self assert: mirroredRuler verticalSeparatorBounds width equals: 1.
	morph delete.
	normalRuler := self rulerMirrored: false.
	self openMorphWith: { normalRuler }.
	self
		assert: normalRuler resizeHandleBounds left
		equals: normalRuler bounds left.
	self
		assert: normalRuler resizeHandleBounds width
		equals: normalRuler handleWidth.
	self
		assert: normalRuler verticalSeparatorBounds left
		equals: normalRuler bounds left.
	self assert: normalRuler verticalSeparatorBounds width equals: 1
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testMirroredBeforeWithRulerPutsTheRulerOnTheLeft [

	| ruler |
	ruler := MMCFlameRuler new.
	ruler mirrored: true.
	ruler geometry: self geometry.
	self openMorphWith: { ruler }.
	self assert: ruler bounds left equals: morph bounds left.
	self assert: morph scrollPane bounds left equals: ruler bounds right.
	self assert: ruler side equals: #left
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testMirroredColumnsAreOnTheLeftWithColumnOneNextToTheText [

	| ruler a m bounds |
	ruler := self rulerMirrored: true.
	self openMorphWith: { ruler }.
	bounds := ruler bounds.
	a := self boundsOfFrameNamed: #ClassA in: ruler.
	m := self boundsOfFrameNamed: #m1 in: ruler.
	self assert: a right equals: bounds right - ruler horizontalPadding.
	self assert: a width equals: ruler columnWidth.
	self assert: m right equals: a left.
	self assert: m left equals: a left - ruler columnWidth.
	self assert: m left >= bounds left
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testNoSpWindowIsLeftOpen [

	| ruler |
	ruler := self rulerMirrored: true.
	self openMorphWith: { ruler }.
	self assert: SpWindow allInstances size equals: windowCountBefore
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testNormalColumnsAreOnTheRightOfTheRulerStart [

	| ruler a m bounds |
	ruler := self rulerMirrored: false.
	self openMorphWith: { ruler }.
	bounds := ruler bounds.
	a := self boundsOfFrameNamed: #ClassA in: ruler.
	m := self boundsOfFrameNamed: #m1 in: ruler.
	self assert: a left equals: bounds left + ruler horizontalPadding.
	self assert: m left equals: a right.
	self assert: m right <= bounds right
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testSecondRulerOnTheRightAndScrollbarAtTheFarRight [
	"Rubric layout: the mirrored flame is left of the text, the normal one right of it and the scrollbar ruler at the far right."

	| mirroredRuler normalRuler scrollbar |
	mirroredRuler := self rulerMirrored: true.
	normalRuler := MMCFlameRulerMirroredTestSecondRuler new.
	normalRuler geometry: self geometry.
	scrollbar := MMCScrollbarRuler new.
	self openMorphWith: {
			mirroredRuler.
			normalRuler.
			scrollbar }.
	self assert: mirroredRuler bounds left equals: morph bounds left.
	self assert: mirroredRuler bounds right <= normalRuler bounds left.
	self assert: normalRuler bounds right <= scrollbar bounds left.
	self assert: scrollbar bounds right equals: morph bounds right.
	self
		assert: (mirroredRuler frameAtPoint:
				 (mirroredRuler boundsOf: mirroredRuler layout frames first)
					 center)
		identicalTo: mirroredRuler layout frames first.
	self
		assert: (normalRuler frameAtPoint:
				 (normalRuler boundsOf: normalRuler layout frames first) center)
		identicalTo: normalRuler layout frames first
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testSideAndIsMirrored [

	| ruler |
	ruler := MMCFlameRuler new.
	self deny: ruler isMirrored.
	self assert: ruler side equals: #right.
	ruler mirrored: true.
	self assert: ruler isMirrored.
	self assert: ruler side equals: #left.
	ruler mirrored: false.
	self deny: ruler isMirrored.
	self assert: ruler side equals: #right
]

{ #category : 'tests' }
MMCFlameRulerMirroredTest >> testTooltipFollowsTheFrameInMirroredMode [

	| ruler frame box |
	ruler := self rulerMirrored: true.
	self openMorphWith: { ruler }.
	frame := self frameNamed: #m1 in: ruler.
	box := ruler boundsOf: frame.
	self
		assert: (ruler tooltipAt: box center)
		equals: (ruler frameTooltipOf: frame).
	self assert: ((ruler frameTooltipOf: frame) includesSubstring: 'm1')
]
