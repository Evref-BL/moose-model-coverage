"
UI tests of MMCFlameRuler>>onBackgroundClicked: (click on the empty area of the flame). Reuses the fixture of MMCFlameRulerSubSlotTest (its ruler and morph, deleted in tearDown).
"
Class {
	#name : 'MMCFlameRulerBackgroundClickTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'ruler',
		'fired',
		'selected'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> clickAt: aPoint [

	self pressAt: aPoint.
	self releaseAt: aPoint
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> emptyColumnPoint [
	"Second column above every box."

	^ 490 @ 30
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> eventType: aSymbol at: aPoint [

	^ MouseButtonEvent new
		  setType: aSymbol
		  position: aPoint
		  which: MouseButtonEvent redButton
		  buttons: MouseButtonEvent redButton
		  hand: World activeHand
		  stamp: Time millisecondClockValue
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> groupOutlinePoint [
	"A pixel inside the dashed outline of m1/m2 where no box is."

	| outline |
	outline := ruler groupOutlineBoundsOf:
		           (fixture frameNamed: #m1 in: ruler).
	outline top truncated to: outline bottom truncated - 1 do: [ :y |
			| point |
			point := outline center x truncated @ y.
			(ruler frameAtPoint: point) ifNil: [ ^ point ] ].
	^ self fail: 'no empty pixel in the group outline'
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> handlePoint [

	^ 467 @ 100
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> marginPoint [
	"Between the handle and the first column."

	^ 471 @ 100
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> mirroredEmptyPoint [
	"In the mirrored ruler, a pixel of the column area where no box is."

	| box |
	box := fixture boxOf: #m3 in: ruler.
	^ box center x truncated @ (box top truncated - 20)
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> moveTo: aPoint [

	ruler mouseMove: (self eventType: #mouseMove at: aPoint)
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> nilEntityBoxCenter [
	"Replace the geometry by a single region without entity and answer the center of its box."

	| geometry |
	geometry := MMCLayerGeometry
		            profile: (MMCLayerProfile
				             forRegions: { (fixture region: nil from: 11 to: 29) }
				             size: 100
				             text: nil)
		            lineCount: 10
		            lineOf: [ :position | position - 1 // 10 + 1 ]
		            lineHeight: 10
		            bandWidth: 8.
	ruler geometry: geometry.
	ruler owner ifNotNil: [ :owner | owner manageLayout ].
	World doOneCycleNow.
	^ (ruler boundsOf: ruler layout frames first) center truncated
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> openRulerMirrored: aBoolean [
	"Open the fixture ruler and count the background clicks and the selections."

	ruler := fixture openRulerMirrored: aBoolean.
	ruler onBackgroundClicked: [ fired := fired + 1 ].
	ruler onSelect: [ :entity | selected add: entity ].
	^ ruler
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> pressAt: aPoint [

	ruler mouseDown: (self eventType: #mouseDown at: aPoint)
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> rectanglePoint [

	^ (fixture boxOf: #m3 in: ruler) center truncated
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> releaseAt: aPoint [

	ruler mouseUp: (self eventType: #mouseUp at: aPoint)
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	fixture := MMCFlameRulerSubSlotTest new.
	fixture setUp.
	fired := 0.
	selected := OrderedCollection new
]

{ #category : 'helpers' }
MMCFlameRulerBackgroundClickTest >> tearDown [

	fixture ifNotNil: [ :f |
			[ f tearDown ]
				on: Error
				do: [ :e | e return ] ].
	fixture := nil.
	ruler := nil.
	super tearDown
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testClickInTheGroupOutlineAreaFiresOnce [

	ruler := self openRulerMirrored: false.
	self clickAt: self groupOutlinePoint.
	self assert: fired equals: 1.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testClickOnARectangleSelectsAndDoesNotFire [

	ruler := self openRulerMirrored: false.
	self clickAt: self rectanglePoint.
	self assert: fired equals: 0.
	self assert: selected asArray equals: #( #m3 )
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testClickOnAnEmptyColumnFiresOnce [

	ruler := self openRulerMirrored: false.
	self assert: (ruler frameAtPoint: self emptyColumnPoint) isNil.
	self clickAt: self emptyColumnPoint.
	self assert: fired equals: 1
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testClickOnTheHandleDoesNotFire [

	ruler := self openRulerMirrored: false.
	self assert: (ruler isOverResizeHandle: self handlePoint).
	self clickAt: self handlePoint.
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testClickOnTheMarginFiresOnce [

	ruler := self openRulerMirrored: false.
	self assert: (ruler frameAtPoint: self marginPoint) isNil.
	self clickAt: self marginPoint.
	self assert: fired equals: 1.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testDefaultBackgroundActionDoesNothing [
	"No block set: a click on the empty area does not raise."

	ruler := fixture openRulerMirrored: false.
	self shouldnt: [ self clickAt: self marginPoint ] raise: Error
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testDoubleClickOnTheHandleDoesNotFire [

	ruler := self openRulerMirrored: false.
	self clickAt: self handlePoint.
	self clickAt: self handlePoint.
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testDragFromAnEmptySpotDoesNotFire [

	ruler := self openRulerMirrored: false.
	self pressAt: self emptyColumnPoint.
	self moveTo: self emptyColumnPoint + (0 @ 10).
	self releaseAt: self emptyColumnPoint + (0 @ 10).
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testDragThatComesBackNearThePressDoesNotFire [
	"Once the move went beyond the tolerance it is a drag, even if the release is close to the press."

	ruler := self openRulerMirrored: false.
	self pressAt: self emptyColumnPoint.
	self moveTo: self emptyColumnPoint + (0 @ 10).
	self moveTo: self emptyColumnPoint.
	self releaseAt: self emptyColumnPoint.
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testFrameWithoutEntityDoesNotFire [

	| center |
	ruler := self openRulerMirrored: false.
	center := self nilEntityBoxCenter.
	self assert: (ruler frameAtPoint: center) notNil.
	self assert: (ruler frameAtPoint: center) entity isNil.
	self clickAt: center.
	self assert: fired equals: 0.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testHandleDragDoesNotFire [

	ruler := self openRulerMirrored: false.
	self pressAt: self handlePoint.
	self moveTo: self handlePoint - (20 @ 0).
	self releaseAt: self handlePoint - (20 @ 0).
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testMirroredRulerFiresOnEmptyAreasOnly [

	ruler := self openRulerMirrored: true.
	self assert: (ruler frameAtPoint: self mirroredEmptyPoint) isNil.
	self clickAt: self mirroredEmptyPoint.
	self assert: fired equals: 1.
	self clickAt: self rectanglePoint.
	self assert: fired equals: 1.
	self assert: selected asArray equals: #( #m3 ).
	self pressAt: self mirroredEmptyPoint.
	self releaseAt: self mirroredEmptyPoint + (0 @ 5).
	self assert: fired equals: 1
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testMouseMoveWithoutPressIsHarmless [

	ruler := self openRulerMirrored: false.
	self
		shouldnt: [
				self moveTo: self marginPoint.
				self moveTo: self marginPoint + (20 @ 0) ]
		raise: Error.
	self releaseAt: self marginPoint.
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testMouseUpWithoutMouseDownDoesNotFire [

	ruler := self openRulerMirrored: false.
	self releaseAt: self marginPoint.
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testPressAndReleaseWithinTheToleranceFires [

	ruler := self openRulerMirrored: false.
	self pressAt: self emptyColumnPoint.
	self moveTo: self emptyColumnPoint + (2 @ 1).
	self releaseAt: self emptyColumnPoint + (2 @ 1).
	self assert: fired equals: 1
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testPressOnARectangleThenReleaseOnTheEmptyAreaDoesNotFire [

	ruler := self openRulerMirrored: false.
	self pressAt: self rectanglePoint.
	self releaseAt: self rectanglePoint.
	self assert: fired equals: 0.
	self assert: selected size equals: 1
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testPressOnTheEmptyAreaReleasedOnTheHandleDoesNotFire [

	ruler := self openRulerMirrored: false.
	self pressAt: self marginPoint.
	self releaseAt: self handlePoint + (0 @ 2).
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testPressPointIsClearedByTheRelease [

	ruler := self openRulerMirrored: false.
	self clickAt: self marginPoint.
	self releaseAt: self marginPoint.
	self assert: fired equals: 1
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testReleaseAtExactlyTheToleranceFires [

	ruler := self openRulerMirrored: false.
	self assert: ruler clickTolerance equals: 4.
	self pressAt: self emptyColumnPoint.
	self releaseAt: self emptyColumnPoint + (0 @ 4).
	self assert: fired equals: 1
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testReleaseFiveAwayDoesNotFire [

	ruler := self openRulerMirrored: false.
	self pressAt: self emptyColumnPoint.
	self releaseAt: self emptyColumnPoint + (0 @ 5).
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testSettingNilBackgroundActionIsHarmless [

	ruler := self openRulerMirrored: false.
	ruler onBackgroundClicked: nil.
	self shouldnt: [ self clickAt: self marginPoint ] raise: Error.
	self assert: fired equals: 0
]

{ #category : 'tests' }
MMCFlameRulerBackgroundClickTest >> testTwoSuccessiveBackgroundClicksFireTwice [
	"The ruler does not dedupe; the host does."

	ruler := self openRulerMirrored: false.
	self clickAt: self marginPoint.
	self clickAt: self emptyColumnPoint.
	self assert: fired equals: 2
]
