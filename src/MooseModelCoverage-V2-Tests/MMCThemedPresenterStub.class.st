"
A minimal Spec presenter (a text and its titled frame) using the MMCTThemed and MMCTTitledPanels traits, to test them on a real presenter. UI-only: used by MMCThemedPresenterTest.
"
Class {
	#name : 'MMCThemedPresenterStub',
	#superclass : 'SpPresenter',
	#traits : 'MMCTThemed + MMCTTitledPanels',
	#classTraits : 'MMCTThemed classTrait + MMCTTitledPanels classTrait',
	#instVars : [
		'textPresenter',
		'themeChangedCount'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'initialization' }
MMCThemedPresenterStub >> defaultLayout [

	^ self titled: 'Panel' around: textPresenter
]

{ #category : 'initialization' }
MMCThemedPresenterStub >> initializePresenters [

	self initializeTheme.
	textPresenter := self newText.
	textPresenter text: 'hello'
]

{ #category : 'initialization' }
MMCThemedPresenterStub >> textPresenter [

	^ textPresenter
]

{ #category : 'initialization' }
MMCThemedPresenterStub >> themeChanged [
	"The hook of MMCTThemed: only counts the calls."

	themeChangedCount := self themeChangedCount + 1
]

{ #category : 'initialization' }
MMCThemedPresenterStub >> themeChangedCount [

	^ themeChangedCount ifNil: [ 0 ]
]
