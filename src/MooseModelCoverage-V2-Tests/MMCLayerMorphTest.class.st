"
UI tests (outside the CI) of MMCLayerMorph on a synthetic geometry: tooltips, clicks, dimming. No window is opened.
"
Class {
	#name : 'MMCLayerMorphTest',
	#superclass : 'TestCase',
	#instVars : [
		'classEntity',
		'methodEntity',
		'innerEntity'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerMorphTest >> assertAlphaOf: aColor isCloseTo: aNumber [
	"Alpha channels are stored on 8 bits."

	self assert: (aColor alpha - aNumber) abs < 0.01
]

{ #category : 'tests' }
MMCLayerMorphTest >> clickAt: aPoint on: aMorph [
	"A mouse down at a point in the morph coordinates."

	aMorph mouseDown: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aMorph topLeft + aPoint
			 which: 4
			 buttons: 4
			 hand: nil
			 stamp: 0)
]

{ #category : 'helpers' }
MMCLayerMorphTest >> newMorph [
	"A morph on the geometry of ClassA 1-100, method 11-60, inner 21-40 (10 lines of 10 characters, line height 10, band width 8), types given by a block, no window."

	| geometry morph |
	classEntity := FamixJavaClass new
		               name: 'ClassA';
		               yourself.
	methodEntity := FamixJavaMethod new
		                name: 'method';
		                yourself.
	innerEntity := FamixJavaMethod new
		               name: 'inner';
		               yourself.
	geometry := MMCLayerGeometry
		            profile: (MMCLayerProfile
				             forRegions: {
						             (self regionOf: classEntity from: 1 to: 100).
						             (self regionOf: methodEntity from: 11 to: 60).
						             (self regionOf: innerEntity from: 21 to: 40) }
				             size: 100
				             text: nil)
		            lineCount: 10
		            lineOf: [ :position | position - 1 // 10 + 1 ]
		            lineHeight: 10
		            bandWidth: 8.
	geometry colorBlock: [ :region :row | Color red ].
	geometry heatColorBlock: [ :depth | Color blue ].
	morph := MMCLayerMorph new.
	morph typeNameBlock: [ :entity |
			entity class == FamixJavaClass
				ifTrue: [ 'Class' ]
				ifFalse: [ 'Method' ] ].
	morph geometry: geometry.
	^ morph
]

{ #category : 'tests' }
MMCLayerMorphTest >> regionOf: anEntity from: first to: last [

	^ MMCEntityRegion
		  entity: anEntity
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests' }
MMCLayerMorphTest >> testDimmedAlphaIsAQuarterByDefaultAndCanBeChanged [

	| morph |
	morph := self newMorph.
	self assert: morph dimmedAlpha equals: 0.25.
	morph dimmedAlpha: 0.5.
	morph emphasizedEntity: classEntity.
	self
		assertAlphaOf:
		(morph colorOf: (morph geometry rectanglesOf: methodEntity) first)
		isCloseTo: 0.5
]

{ #category : 'tests' }
MMCLayerMorphTest >> testDrawingOnAFormCanvasDoesNotRaise [

	| morph form |
	morph := self newMorph.
	morph bounds:
		(0 @ 0 extent:
			 morph geometry totalWidth @ morph geometry totalHeight).
	form := Form extent: morph extent depth: 32.
	morph drawOn: form getCanvas.
	self deny: (form pixelValueAt: 4 @ 4) = 0
]

{ #category : 'tests' }
MMCLayerMorphTest >> testEmphasisDimsTheOtherEntitiesAndKeepsTheEmphasizedOne [

	| morph |
	morph := self newMorph.
	morph emphasizedEntity: methodEntity.
	morph geometry rectangles do: [ :each |
			each entity == methodEntity
				ifTrue: [
						self assert: (morph colorOf: each) equals: each color.
						self assertAlphaOf: (morph accentOf: each) isCloseTo: 0.9 ]
				ifFalse: [
						self
							assertAlphaOf: (morph colorOf: each)
							isCloseTo: morph dimmedAlpha.
						self assertAlphaOf: (morph accentOf: each) isCloseTo: 0.4 ] ]
]

{ #category : 'tests' }
MMCLayerMorphTest >> testMorphHandlesMouseDown [

	self assert: (self newMorph handlesMouseDown: nil)
]

{ #category : 'tests' }
MMCLayerMorphTest >> testMouseDownOnARegionCallsTheSelectionActionWithItsEntity [

	| morph received |
	morph := self newMorph.
	received := OrderedCollection new.
	morph onSelect: [ :entity | received add: entity ].
	self clickAt: 20 @ 25 on: morph.
	self clickAt: 10 @ 15 on: morph.
	self clickAt: 3 @ 95 on: morph.
	self assert: received asArray equals: {
			innerEntity.
			methodEntity.
			classEntity }
]

{ #category : 'tests' }
MMCLayerMorphTest >> testMouseDownOutsideTheRegionsOrOnTheHeatBandSelectsNothing [

	| morph received |
	morph := self newMorph.
	received := OrderedCollection new.
	morph onSelect: [ :entity | received add: entity ].
	self clickAt: 28 @ 25 on: morph.
	self clickAt: 10 @ 95 on: morph.
	self clickAt: 500 @ 500 on: morph.
	self assert: received isEmpty
]

{ #category : 'tests' }
MMCLayerMorphTest >> testMouseDownWithoutActionNorGeometryDoesNothing [

	self clickAt: 3 @ 3 on: self newMorph.
	self clickAt: 3 @ 3 on: MMCLayerMorph new
]

{ #category : 'tests' }
MMCLayerMorphTest >> testNameOfAnEntityNeverRaises [

	self assert:
		((self newMorph nameOfEntity: classEntity) includesSubstring:
			 'ClassA').
	self assert: (self newMorph nameOfEntity: nil) equals: '?'
]

{ #category : 'tests' }
MMCLayerMorphTest >> testNothingEmphasizedKeepsTheColorsOfTheRectangles [

	| morph |
	morph := self newMorph.
	morph geometry rectangles do: [ :each |
			self assert: (morph colorOf: each) equals: each color.
			self assertAlphaOf: (morph accentOf: each) isCloseTo: 0.9 ]
]

{ #category : 'tests' }
MMCLayerMorphTest >> testRemovingTheEmphasisRestoresTheColors [

	| morph |
	morph := self newMorph.
	morph emphasizedEntity: methodEntity.
	morph emphasizedEntity: nil.
	morph geometry rectangles do: [ :each |
		self assert: (morph colorOf: each) equals: each color ]
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTooltipOfANonLeafRegion [

	| tooltip |
	tooltip := self newMorph tooltipAt: 3 @ 25.
	self assert: (tooltip includesSubstring: 'ClassA').
	self assert: (tooltip includesSubstring: '(Class)').
	self assert: (tooltip includesSubstring: 'Interval 1-100').
	self assert: (tooltip includesSubstring: '100 characters').
	self assert: (tooltip includesSubstring: 'Depth 1').
	self assert: (tooltip includesSubstring: 'leaf: no')
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTooltipOfARegionGivesNameTypeIntervalCharactersDepthAndLeaf [

	| tooltip |
	tooltip := self newMorph tooltipAt: 20 @ 25.
	self assert: (tooltip includesSubstring: 'inner').
	self assert: (tooltip includesSubstring: '(Method)').
	self assert: (tooltip includesSubstring: 'Interval 21-40').
	self assert: (tooltip includesSubstring: '20 characters').
	self assert: (tooltip includesSubstring: 'Depth 3').
	self assert: (tooltip includesSubstring: 'leaf: yes')
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTooltipOfTheHeatBandGivesTheDepthAndTheLines [

	self
		assert: (self newMorph tooltipAt: 28 @ 25)
		equals: 'Depth 3, lines 3-4'
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTooltipOfTheMiddleLevel [

	| tooltip |
	tooltip := self newMorph tooltipAt: 10 @ 15.
	self assert: (tooltip includesSubstring: 'method').
	self assert: (tooltip includesSubstring: 'Interval 11-60').
	self assert: (tooltip includesSubstring: '50 characters').
	self assert: (tooltip includesSubstring: 'Depth 2').
	self assert: (tooltip includesSubstring: 'leaf: no')
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTooltipOutsideEveryZoneIsNil [

	self assert: (self newMorph tooltipAt: 10 @ 95) isNil.
	self assert: (self newMorph tooltipAt: 500 @ 500) isNil
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTooltipWithoutGeometryIsNil [

	self assert: (MMCLayerMorph new tooltipAt: 1 @ 1) isNil
]

{ #category : 'tests' }
MMCLayerMorphTest >> testTypeOfAnEntityComesFromTheTypeNameBlock [

	| morph |
	morph := self newMorph.
	self assert: (morph typeNameOfEntity: classEntity) equals: 'Class'.
	self assert: (morph typeNameOfEntity: methodEntity) equals: 'Method'.
	self assert: (morph typeNameOfEntity: nil) equals: '?'
]
