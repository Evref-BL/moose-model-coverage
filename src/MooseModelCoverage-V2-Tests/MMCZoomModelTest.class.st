"
Pure tests (no World, no Morph, no Spec) of MMCZoomModel: range, steps, clamping, snapping, scaling, label and subscribers.
"
Class {
	#name : 'MMCZoomModelTest',
	#superclass : 'TestCase',
	#instVars : [
		'model'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCZoomModelTest >> changesDuring: aBlock [

	| changes |
	changes := OrderedCollection new.
	model whenChangedDo: [ :each | changes add: each ].
	aBlock value.
	^ changes
]

{ #category : 'tests' }
MMCZoomModelTest >> setUp [

	super setUp.
	model := MMCZoomModel new
]

{ #category : 'tests' }
MMCZoomModelTest >> testCanZoomInAndOutAtTheBounds [

	self assert: model canZoomIn.
	self assert: model canZoomOut.
	model percent: 300.
	self deny: model canZoomIn.
	self assert: model canZoomOut.
	model percent: 60.
	self assert: model canZoomIn.
	self deny: model canZoomOut
]

{ #category : 'tests' }
MMCZoomModelTest >> testClampedValueEqualToTheCurrentOneDoesNotNotify [

	| changes |
	model percent: 300.
	changes := self changesDuring: [ model percent: 1000 ].
	self assert: changes isEmpty
]

{ #category : 'tests' }
MMCZoomModelTest >> testClassSideConstants [

	self assert: MMCZoomModel minimumPercent equals: 60.
	self assert: MMCZoomModel maximumPercent equals: 300.
	self assert: MMCZoomModel step equals: 10
]

{ #category : 'tests' }
MMCZoomModelTest >> testDefaultsAreAt100Percent [

	self assert: model percent equals: 100.
	self assert: model isDefault.
	self assert: model label equals: '100 %'.
	self assert: MMCZoomModel defaultPercent equals: 100
]

{ #category : 'tests' }
MMCZoomModelTest >> testIsDefaultOnlyAt100 [

	self assert: model isDefault.
	model zoomIn.
	self deny: model isDefault.
	model zoomOut.
	self assert: model isDefault.
	model zoomOut.
	self deny: model isDefault
]

{ #category : 'tests' }
MMCZoomModelTest >> testLabelShowsThePercent [

	model percent: 120.
	self assert: model label equals: '120 %'.
	model percent: 60.
	self assert: model label equals: '60 %'.
	model percent: 300.
	self assert: model label equals: '300 %'
]

{ #category : 'tests' }
MMCZoomModelTest >> testPercentIsClampedToTheRange [

	model percent: 0.
	self assert: model percent equals: 60.
	model percent: -50.
	self assert: model percent equals: 60.
	model percent: 1000.
	self assert: model percent equals: 300.
	model percent: 59.
	self assert: model percent equals: 60.
	model percent: 301.
	self assert: model percent equals: 300
]

{ #category : 'tests' }
MMCZoomModelTest >> testPercentIsSnappedToTheNearestStepHalfRoundingUp [
	"The rule: minimum + ((percent - minimum) / step) rounded * step; Pharo rounds a half up, so 105 -> 110 and 104 -> 100."

	model percent: 104.
	self assert: model percent equals: 100.
	model percent: 105.
	self assert: model percent equals: 110.
	model percent: 106.
	self assert: model percent equals: 110.
	model percent: 299.
	self assert: model percent equals: 300.
	model percent: 61.
	self assert: model percent equals: 60.
	model percent: 65.
	self assert: model percent equals: 70
]

{ #category : 'tests' }
MMCZoomModelTest >> testResetGivesBack100 [

	model percent: 200.
	model reset.
	self assert: model percent equals: 100.
	self assert: model isDefault
]

{ #category : 'tests' }
MMCZoomModelTest >> testResetNotifiesOnlyWhenNotDefault [

	| changes |
	model percent: 200.
	changes := self changesDuring: [
			           model reset.
			           model reset ].
	self assert: changes size equals: 1.
	self assert: model percent equals: 100
]

{ #category : 'tests' }
MMCZoomModelTest >> testScaledSizeIsRoundedWithAMinimumOfOne [
	"Rounding is Pharo rounded (half up): n * percent / 100 rounded, at least 1."

	self assert: (model scaledSize: 10) equals: 10.
	model percent: 150.
	self assert: (model scaledSize: 10) equals: 15.
	model percent: 60.
	self assert: (model scaledSize: 10) equals: 6.
	"4.2 rounds down"
	self assert: (model scaledSize: 7) equals: 4.
	"1.8 rounds up"
	self assert: (model scaledSize: 3) equals: 2.
	"0.6 rounds to 1"
	self assert: (model scaledSize: 1) equals: 1.
	"0 and negative sizes answer the minimum"
	self assert: (model scaledSize: 0) equals: 1.
	self assert: (model scaledSize: -4) equals: 1.
	model percent: 110.
	"5.5 rounds up"
	self assert: (model scaledSize: 5) equals: 6.
	model percent: 300.
	self assert: (model scaledSize: 10) equals: 30
]

{ #category : 'tests' }
MMCZoomModelTest >> testSeveralSubscribersAreAllTold [

	| first second |
	first := 0.
	second := 0.
	model whenChangedDo: [ :m | first := first + 1 ].
	model whenChangedDo: [ :m | second := second + 10 ].
	model zoomIn.
	self assert: first equals: 1.
	self assert: second equals: 10
]

{ #category : 'tests' }
MMCZoomModelTest >> testSubscriberIsToldOncePerRealChangeWithTheModel [

	| changes |
	changes := self changesDuring: [
			           model zoomIn.
			           model zoomOut ].
	self assert: changes size equals: 2.
	self assert: (changes allSatisfy: [ :each | each == model ])
]

{ #category : 'tests' }
MMCZoomModelTest >> testSubscriberSeesTheNewPercent [

	| seen |
	model whenChangedDo: [ :m | seen := m percent ].
	model percent: 150.
	self assert: seen equals: 150
]

{ #category : 'tests' }
MMCZoomModelTest >> testSubscribersAreNotToldWhenNothingChanges [

	| changes |
	changes := self changesDuring: [
			           model percent: 100.
			           model percent: 103.
			           model reset ].
	self assert: changes isEmpty
]

{ #category : 'tests' }
MMCZoomModelTest >> testWalkingUpAndDownTheWholeRange [

	24 timesRepeat: [ model zoomIn ].
	self assert: model percent equals: 300.
	self deny: model canZoomIn.
	30 timesRepeat: [ model zoomOut ].
	self assert: model percent equals: 60.
	self deny: model canZoomOut
]

{ #category : 'tests' }
MMCZoomModelTest >> testZoomInAndOutMoveOneStepFrom100 [

	model zoomIn.
	self assert: model percent equals: 110.
	model zoomOut.
	model zoomOut.
	self assert: model percent equals: 90
]

{ #category : 'tests' }
MMCZoomModelTest >> testZoomInAtTheMaximumDoesNotNotify [

	| changes |
	model percent: 300.
	changes := self changesDuring: [ model zoomIn ].
	self assert: changes isEmpty
]

{ #category : 'tests' }
MMCZoomModelTest >> testZoomInStopsAtTheMaximum [

	model percent: 300.
	model zoomIn.
	self assert: model percent equals: 300
]

{ #category : 'tests' }
MMCZoomModelTest >> testZoomOutAtTheMinimumDoesNotNotify [

	| changes |
	model percent: 60.
	changes := self changesDuring: [ model zoomOut ].
	self assert: changes isEmpty
]

{ #category : 'tests' }
MMCZoomModelTest >> testZoomOutStopsAtTheMinimum [

	model percent: 60.
	model zoomOut.
	self assert: model percent equals: 60
]
