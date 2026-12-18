"
UI tests of MMCZoomControlsPresenter (never opened in a window; one test builds the widgets and deletes them). Skipped without World.
"
Class {
	#name : 'MMCZoomControlsPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'zoom',
		'controls',
		'builtMorphs'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> inButton [

	^ controls instVarNamed: #inButton
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> labelButton [

	^ controls instVarNamed: #labelButton
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> outButton [

	^ controls instVarNamed: #outButton
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	builtMorphs := OrderedCollection new.
	zoom := MMCZoomModel new.
	controls := MMCZoomControlsPresenter on: zoom
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> tearDown [

	(builtMorphs ifNil: [ #(  ) ]) do: [ :each |
			[ each delete ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testAllButtonsAreEnabledInTheMiddleOfTheRange [

	self assert: self outButton isEnabled.
	self assert: self labelButton isEnabled.
	self assert: self inButton isEnabled
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testBuildingTheWidgetsOpensNoWindowAndKeepsTheModel [

	| windows |
	windows := World submorphs count: [ :each | each isKindOf: SpWindow ].
	builtMorphs add: controls build.
	self
		assert: (World submorphs count: [ :each | each isKindOf: SpWindow ])
		equals: windows.
	self assert: controls zoomModel == zoom
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testButtonsAreEnabledAgainWhenLeavingTheBounds [

	zoom percent: 300.
	zoom zoomOut.
	self assert: self inButton isEnabled.
	zoom percent: 60.
	zoom zoomIn.
	self assert: self outButton isEnabled
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testButtonsLabels [

	self assert: self outButton label equals: '-'.
	self assert: self inButton label equals: '+'.
	self assert: self labelButton label equals: '100 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testClickingMinusZoomsOut [

	self outButton click.
	self assert: zoom percent equals: 90.
	self assert: self labelButton label equals: '90 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testClickingPlusZoomsIn [

	self inButton click.
	self assert: zoom percent equals: 110.
	self assert: self labelButton label equals: '110 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testClickingTheLabelResetsTheZoom [

	zoom percent: 200.
	self assert: self labelButton label equals: '200 %'.
	self labelButton click.
	self assert: zoom percent equals: 100.
	self assert: self labelButton label equals: '100 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testControlsFollowAnExternalChangeOfTheModel [

	zoom percent: 150.
	self assert: self labelButton label equals: '150 %'.
	zoom reset.
	self assert: self labelButton label equals: '100 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testDefaultModelExistsWhenNoneIsGiven [

	self
		assert: MMCZoomControlsPresenter new zoomModel percent
		equals: 100
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testOnAnswersControlsDrivingTheModel [

	self assert: controls zoomModel == zoom
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testPreferredHeightIsOneLinePlusScaledPadding [

	self
		assert: controls preferredHeight
		equals: MMCFontMetrics lineHeight + (MMCFontMetrics scaled: 8)
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testPreferredWidthFitsThreeButtonsAndTheirSpacing [

	self
		assert: controls preferredWidth
		equals: (MMCFontMetrics buttonWidthFor: '-' minimum: 24)
			+ (MMCFontMetrics buttonWidthFor: '300 %' minimum: 48)
			+ (MMCFontMetrics buttonWidthFor: '+' minimum: 24) + 4
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testRefreshShowsTheCurrentState [

	zoom percent: 300.
	self inButton enabled: true.
	controls refresh.
	self deny: self inButton isEnabled
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testZoomInButtonIsDisabledAtTheMaximum [

	zoom percent: 300.
	self deny: self inButton isEnabled.
	self assert: self outButton isEnabled.
	self assert: self labelButton label equals: '300 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testZoomOutButtonIsDisabledAtTheMinimum [

	zoom percent: 60.
	self deny: self outButton isEnabled.
	self assert: self inButton isEnabled.
	self assert: self labelButton label equals: '60 %'
]

{ #category : 'tests' }
MMCZoomControlsPresenterTest >> testZoomingInRepeatedlyStopsAtTheMaximum [

	30 timesRepeat: [
		self inButton isEnabled ifTrue: [ self inButton click ] ].
	self assert: zoom percent equals: 300.
	self deny: self inButton isEnabled
]
