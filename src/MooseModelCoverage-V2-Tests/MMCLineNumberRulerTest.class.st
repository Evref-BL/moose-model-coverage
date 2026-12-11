"
UI tests of MMCLineNumberRuler in a RubScrolledTextMorph owned (and deleted) by each test. Skipped without World.
"
Class {
	#name : 'MMCLineNumberRulerTest',
	#superclass : 'TestCase',
	#instVars : [
		'morph'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLineNumberRulerTest >> numberRulers [

	^ morph rulers select: [ :each | each key = #mmcLineNumbers ]
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> setUp [
	"UI-only: a text morph opened in the World (no window), deleted in tearDown."

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	morph := RubScrolledTextMorph new.
	morph updateTextWith: (String streamContents: [ :s |
				 20 timesRepeat: [
						 s
							 nextPutAll: 'abc';
							 lf ] ]).
	morph extent: 300 @ 200.
	morph openInWorld.
	World doOneCycleNow
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> tearDown [

	morph ifNotNil: [ :m |
			[ m delete ]
				on: Error
				do: [ :e | e return ] ].
	morph := nil.
	super tearDown
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testFontToUseFollowsTheFontOfTheTextArea [

	| ruler |
	ruler := MMCLineNumberRuler new.
	morph withRuler: ruler.
	morph textArea font:
		(LogicalFont
			 familyName: morph textArea font familyName
			 pointSize: 15).
	World doOneCycleNow.
	self assert: ruler fontToUse pointSize equals: 15.
	self assert: ruler fontToUse == morph textArea textStyle defaultFont
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testFontToUseIsTheDefaultFontOfTheTextArea [

	| ruler |
	ruler := MMCLineNumberRuler new.
	morph withRuler: ruler.
	self assert: ruler fontToUse == morph textArea textStyle defaultFont
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testIsARubricLineNumberDisplayer [

	self assert:
		(MMCLineNumberRuler inheritsFrom: RubLineNumberDisplayer)
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testKeyIsOwnAndDifferentFromTheRubricOne [

	self assert: MMCLineNumberRuler key equals: #mmcLineNumbers.
	self assert: MMCLineNumberRuler new key equals: #mmcLineNumbers.
	self deny: MMCLineNumberRuler key = RubLineNumberDisplayer key
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testLevelIsThreeAndSideIsLeft [

	| ruler |
	ruler := MMCLineNumberRuler new.
	self assert: ruler level equals: 3.
	self assert: ruler side equals: #left
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testRulerCanBeRemovedByItsKey [

	morph withRuler: MMCLineNumberRuler new.
	morph withoutRulerNamed: MMCLineNumberRuler key.
	self assert: self numberRulers isEmpty
]

{ #category : 'tests' }
MMCLineNumberRulerTest >> testRulerIsInstalledOnceInTheMorph [

	morph withRuler: MMCLineNumberRuler new.
	morph withRuler: MMCLineNumberRuler new.
	self assert: self numberRulers size equals: 1.
	self assert: self numberRulers first class equals: MMCLineNumberRuler
]
