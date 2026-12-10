"
UI-only tests (Spec presenter, nothing opened in a window) of the traits MMCTThemed and MMCTTitledPanels on the minimal presenter MMCThemedPresenterStub: theme state machine with a real hook, detection from the real text widget, titled frames.
"
Class {
	#name : 'MMCThemedPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'builtMorphs'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCThemedPresenterTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	builtMorphs := OrderedCollection new.
	presenter := MMCThemedPresenterStub new
]

{ #category : 'tests' }
MMCThemedPresenterTest >> tearDown [

	(builtMorphs ifNil: [ #(  ) ]) do: [ :each |
			[ each delete ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testApplyThemeCallsTheHookOncePerRealChange [

	presenter applyTheme: #light.
	presenter applyTheme: #light.
	self assert: presenter theme equals: #light.
	self assert: presenter themeChangedCount equals: 1.
	presenter applyTheme: #dark.
	self assert: presenter theme equals: #dark.
	self assert: presenter themeChangedCount equals: 2
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testApplyThemeWithTheCurrentThemeIsANoOp [

	presenter applyTheme: #dark.
	self assert: presenter themeChangedCount equals: 0
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testApplyUnknownThemeRaisesAndKeepsTheState [

	| error |
	error := [
		         presenter applyTheme: #pink.
		         nil ]
		         on: Error
		         do: [ :e | e ].
	self
		assert: error messageText
		equals: 'Unknown theme #pink (expected #dark or #light)'.
	self assert: presenter theme equals: #dark.
	self assert: presenter themeChangedCount equals: 0
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testDefaultThemeIsDarkAndNotForced [

	self assert: presenter theme equals: #dark.
	self assert: presenter themeChangedCount equals: 0
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testDetectedThemeForTransparentOrNilBackgroundIsDarkOrLight [

	self assert:
		({ #dark. #light } includes: (presenter detectedThemeFor: nil)).
	self assert: ({ #dark. #light } includes:
			 (presenter detectedThemeFor: Color transparent))
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testDetectionTakesTheThemeOfTheTextWidgetBackground [

	| background expected |
	builtMorphs add: presenter build.
	background := presenter widgetBackgroundColor.
	expected := presenter detectedThemeFor: background.
	self
		assert: presenter detectThemeFromTextWidget
		equals: expected ~= #dark.
	self assert: presenter theme equals: expected
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testForcedThemeIsNotDetectedFromTheWidget [

	| detected other |
	builtMorphs add: presenter build.
	detected := presenter detectedThemeFor:
		            presenter widgetBackgroundColor.
	other := detected == #dark
		         ifTrue: [ #light ]
		         ifFalse: [ #dark ].
	presenter applyTheme: other.
	self deny: presenter detectThemeFromTextWidget.
	self assert: presenter theme equals: other
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testPresenterUsesBothTraits [

	self assert: (MMCThemedPresenterStub includesTrait: MMCTThemed).
	self assert: (MMCThemedPresenterStub includesTrait: MMCTTitledPanels)
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testSetInitialThemeThenApply [

	presenter setInitialTheme: #light.
	self assert: presenter theme equals: #light.
	self assert: presenter themeChangedCount equals: 0.
	presenter applyTheme: #dark.
	self assert: presenter themeChangedCount equals: 1
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testTitledAroundAnswersAFrameWithTheLabelAndTheChild [

	| frame |
	frame := presenter titled: 'My title' around: presenter textPresenter.
	self assert: frame class identicalTo: SpFrameLayout.
	self assert: frame label equals: 'My title'.
	self assert: (presenter presenters includes: presenter textPresenter)
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testTitledPanelAppearsInTheDefaultLayout [

	self assert: presenter layout class identicalTo: SpFrameLayout.
	self assert: presenter layout label equals: 'Panel'
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testWidgetBackgroundIsAColorOnceBuilt [

	builtMorphs add: presenter build.
	self assert: presenter widgetBackgroundColor isColor
]

{ #category : 'tests' }
MMCThemedPresenterTest >> testWidgetBackgroundIsNilWithoutWidget [

	self assert: presenter widgetBackgroundColor isNil
]
