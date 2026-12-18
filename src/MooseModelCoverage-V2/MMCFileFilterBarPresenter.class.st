"
Reusable filter bar of a list of files: a text input (placeholder 'Filter files') and, when the owner asks for them (useModeList, useTypeList), a mode and a type drop list placed before it on one line. The owner configures the drop lists (items, display, help) through modePresenter and typePresenter, and listens with onChange: (text or mode changed) and onTypeChange: (type changed).
"
Class {
	#name : 'MMCFileFilterBarPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'namePresenter',
		'modePresenter',
		'typePresenter',
		'changeBlock',
		'typeChangeBlock'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'building' }
MMCFileFilterBarPresenter >> connectPresenters [

	namePresenter whenTextChangedDo: [ :text | self notifyChange ]
]

{ #category : 'building' }
MMCFileFilterBarPresenter >> defaultLayout [
	"The mode and type drop lists when they exist, then the name input, on one line."

	| box |
	box := SpBoxLayout newLeftToRight
		       spacing: (MMCFontMetrics scaled: 4);
		       yourself.
	modePresenter ifNotNil: [
		box add: modePresenter width: (MMCFontMetrics scaled: 140) ].
	typePresenter ifNotNil: [
		box add: typePresenter width: (MMCFontMetrics scaled: 220) ].
	box add: namePresenter.
	^ box
]

{ #category : 'building' }
MMCFileFilterBarPresenter >> initializePresenters [

	namePresenter := self newTextInput.
	namePresenter placeholder: 'Filter files'
]

{ #category : 'accessing' }
MMCFileFilterBarPresenter >> modePresenter [
	"The mode drop list, nil unless asked (see #useModeList)."

	^ modePresenter
]

{ #category : 'accessing' }
MMCFileFilterBarPresenter >> namePresenter [

	^ namePresenter
]

{ #category : 'accessing' }
MMCFileFilterBarPresenter >> nameText [
	"The text typed in the name input."

	^ namePresenter text asString
]

{ #category : 'events' }
MMCFileFilterBarPresenter >> notifyChange [

	changeBlock ifNotNil: [ :block | block value ]
]

{ #category : 'events' }
MMCFileFilterBarPresenter >> notifyTypeChange [

	typeChangeBlock ifNotNil: [ :block | block value ]
]

{ #category : 'building' }
MMCFileFilterBarPresenter >> onChange: aBlock [
	"aBlock is evaluated when the text or the mode changed."

	changeBlock := aBlock
]

{ #category : 'building' }
MMCFileFilterBarPresenter >> onTypeChange: aBlock [
	"aBlock is evaluated when the type changed."

	typeChangeBlock := aBlock
]

{ #category : 'accessing' }
MMCFileFilterBarPresenter >> typePresenter [
	"The type drop list, nil unless asked (see #useTypeList)."

	^ typePresenter
]

{ #category : 'building' }
MMCFileFilterBarPresenter >> useModeList [
	"Add the mode drop list (to be configured by the owner) and answer it."

	modePresenter ifNotNil: [ ^ modePresenter ].
	modePresenter := self newDropList.
	modePresenter whenSelectedItemChangedDo: [ :mode | self notifyChange ].
	self layout: self defaultLayout.
	^ modePresenter
]

{ #category : 'building' }
MMCFileFilterBarPresenter >> useTypeList [
	"Add the type drop list (to be configured by the owner) and answer it."

	typePresenter ifNotNil: [ ^ typePresenter ].
	typePresenter := self newDropList.
	typePresenter whenSelectedItemChangedDo: [ :type | self notifyTypeChange ].
	self layout: self defaultLayout.
	^ typePresenter
]
