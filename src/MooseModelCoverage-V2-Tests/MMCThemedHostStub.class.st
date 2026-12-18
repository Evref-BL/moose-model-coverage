"
A plain object (no Spec, no Morph) using the MMCTThemed trait, to test the theme state machine: counts the #themeChanged hook calls and answers a given background as the one of its text widget.
"
Class {
	#name : 'MMCThemedHostStub',
	#superclass : 'Object',
	#traits : 'MMCTThemed',
	#classTraits : 'MMCTThemed classTrait',
	#instVars : [
		'themeChangedCount',
		'backgroundColor'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'accessing' }
MMCThemedHostStub >> backgroundColor: aColor [

	backgroundColor := aColor
]

{ #category : 'accessing' }
MMCThemedHostStub >> initialize [

	super initialize.
	self initializeTheme
]

{ #category : 'accessing' }
MMCThemedHostStub >> themeChanged [
	"The hook of MMCTThemed: only counts the calls."

	themeChangedCount := self themeChangedCount + 1
]

{ #category : 'accessing' }
MMCThemedHostStub >> themeChangedCount [

	^ themeChangedCount ifNil: [ 0 ]
]

{ #category : 'accessing' }
MMCThemedHostStub >> widgetBackgroundColor [
	"No text widget: the given background stands for its color."

	^ backgroundColor
]
