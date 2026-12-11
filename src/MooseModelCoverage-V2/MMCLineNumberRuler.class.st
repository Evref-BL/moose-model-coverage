"
The line numbers of a Rubric text, drawn at the left of the text with the font of the text area (so they follow the zoom). It has its own key: Rubric's global 'Show line numbers' does not interact with it.
"
Class {
	#name : 'MMCLineNumberRuler',
	#superclass : 'RubLineNumberDisplayer',
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCLineNumberRuler class >> key [
	"Own key: the global Rubric line numbers use another key and do not interact with this ruler."

	^ #mmcLineNumbers
]

{ #category : 'accessing' }
MMCLineNumberRuler >> fontToUse [
	"The default font of the text area: the numbers have the size of the code and follow its zoom."

	^ self textStyle defaultFont
]

{ #category : 'accessing' }
MMCLineNumberRuler >> level [
	"Laid out after the flame rulers (level 2): next to the text."

	^ 3
]
