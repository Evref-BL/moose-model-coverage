"
UI tests of MMCComparisonPresenter>>clearEntitySelection: a click on the empty area of either flame clears the selection of both sides (reuses the fixtures of MMCComparisonPresenterTestCase).
"
Class {
	#name : 'MMCComparisonPresenterFlameResetTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> assertNothingSelectedIn: aPresenter [
	"The flames do not exist before the window is opened."

	self assert: aPresenter navigationAPresenter selectedEntity isNil.
	self assert: aPresenter navigationBPresenter selectedEntity isNil.
	aPresenter flameRulerA ifNotNil: [ :ruler |
		self assert: ruler emphasizedEntity isNil ].
	aPresenter flameRulerB ifNotNil: [ :ruler |
		self assert: ruler emphasizedEntity isNil ].
	self assert: aPresenter codePanel outlineIntervals isEmpty
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> clickAt: aGlobalPoint [
	"Dispatch through the hand a synthetic press and release of the left button at aGlobalPoint, then let Morphic run."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aGlobalPoint
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue).
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: aGlobalPoint
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue).
	World doOneCycleNow.
	self waitUpTo: 200 until: [ false ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> emptyPointOfRuler: aRuler [
	"A pixel of the flame that is neither on the handle nor on a rectangle."

	| bounds |
	bounds := aRuler bounds.
	bounds top truncated + 2 to: bounds bottom truncated - 2 by: 3 do: [
			:y |
			bounds left truncated + 1 to: bounds right truncated - 1 do: [ :x |
					| point |
					point := x @ y.
					((aRuler isOverResizeHandle: point) not and: [
						 (aRuler frameAtPoint: point) isNil ]) ifTrue: [ ^ point ] ] ].
	^ self fail: 'no empty pixel in the flame'
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> framePointOf: aRuler [
	"Center of the first rectangle of the flame that has an entity."

	^ (aRuler boundsOf:
		   (aRuler frames detect: [ :each | each entity notNil ])) center
		  truncated
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> selectViaNavigationAAndFlameBIn: aPresenter [
	"Select an entity of A in its navigation, then click the first rectangle of the flame B (a real click)."

	| tree |
	tree := aPresenter navigationAPresenter treePresenter.
	tree selectItem: tree roots first.
	openedWindow adapter widget comeToFront.
	self clickAt: (self framePointOf: aPresenter flameRulerB)
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> stateKeptBy: aPresenter [
	"Text, caret and file selection."

	^ {
		  aPresenter textPresenter text asString.
		  aPresenter textPresenter selectionInterval.
		  aPresenter selectedFileNode }
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> testBackgroundClickOnANavigationSelectionOfAClearsBothSides [

	| presenter tree |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			tree := presenter navigationAPresenter treePresenter.
			tree selectItem: tree roots first.
			self assert: presenter flameRulerA emphasizedEntity notNil.
			openedWindow adapter widget comeToFront.
			self clickAt: (self emptyPointOfRuler: presenter flameRulerB).
			self assertNothingSelectedIn: presenter ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> testBackgroundClickOnFlameAClearsBothSides [

	| presenter kept |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self selectViaNavigationAAndFlameBIn: presenter.
			self assert: presenter navigationBPresenter selectedEntity notNil.
			self assert: presenter flameRulerB emphasizedEntity notNil.
			self assert: presenter codePanel outlineIntervals isEmpty not.
			kept := self stateKeptBy: presenter.
			self clickAt: (self emptyPointOfRuler: presenter flameRulerA).
			self assertNothingSelectedIn: presenter.
			self assert: (self stateKeptBy: presenter) equals: kept ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> testBackgroundClickOnFlameBClearsBothSides [

	| presenter kept |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self selectViaNavigationAAndFlameBIn: presenter.
			self assert: presenter flameRulerB emphasizedEntity notNil.
			kept := self stateKeptBy: presenter.
			self clickAt: (self emptyPointOfRuler: presenter flameRulerB).
			self assertNothingSelectedIn: presenter.
			self assert: (self stateKeptBy: presenter) equals: kept ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> testClearEntitySelectionWithNothingSelectedIsANoOp [

	| presenter |
	presenter := self treePresenter.
	self shouldnt: [ presenter clearEntitySelection ] raise: Error.
	self assertNothingSelectedIn: presenter
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> testRectangleClickOfAAfterTheResetSelectsNormally [

	| presenter ruler entity |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self selectViaNavigationAAndFlameBIn: presenter.
			self clickAt: (self emptyPointOfRuler: presenter flameRulerA).
			self assertNothingSelectedIn: presenter.
			ruler := presenter flameRulerA.
			entity := (ruler frames detect: [ :each | each entity notNil ])
				          entity.
			self clickAt: (self framePointOf: ruler).
			self
				assert: presenter navigationAPresenter selectedEntity
				equals: entity.
			self assert: ruler emphasizedEntity equals: entity.
			self assert: presenter flameRulerB emphasizedEntity isNil.
			self assert: presenter navigationBPresenter selectedEntity isNil.
			self assert: presenter codePanel outlineIntervals isEmpty not ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlameResetTest >> testSecondBackgroundClickIsANoOp [

	| presenter kept notifications |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self selectViaNavigationAAndFlameBIn: presenter.
			self clickAt: (self emptyPointOfRuler: presenter flameRulerA).
			self assertNothingSelectedIn: presenter.
			kept := self stateKeptBy: presenter.
			notifications := 0.
			presenter navigationAPresenter treePresenter
				whenSelectionChangedDo: [ notifications := notifications + 1 ].
			self clickAt: (self emptyPointOfRuler: presenter flameRulerB).
			self clickAt: (self emptyPointOfRuler: presenter flameRulerA).
			self assert: notifications equals: 0.
			self assertNothingSelectedIn: presenter.
			self assert: (self stateKeptBy: presenter) equals: kept ]
]
