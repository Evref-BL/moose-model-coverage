"
I am the headless state of the comparison view: the comparison, the file filter, the selected file comparison (lazy, via fileComparisonFor:) and its navigator. I answer rows, header, type rows, layer rows and color plans. No UI.
"
Class {
	#name : 'MMCComparisonViewState',
	#superclass : 'Object',
	#instVars : [
		'comparison',
		'filter',
		'selectedFile',
		'navigator'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonViewState class >> on: aCoverageComparison [
	"Answer the state of the view of aCoverageComparison (computeAll is up to the caller)."

	^ self new setComparison: aCoverageComparison
]

{ #category : 'presentation' }
MMCComparisonViewState >> colorPlanFor: aTheme [
	"Color plan of the selected file (empty plan when none is selected)."

	^ MMCComparisonColorPlan for: selectedFile theme: aTheme
]

{ #category : 'accessing' }
MMCComparisonViewState >> comparison [

	^ comparison
]

{ #category : 'accessing' }
MMCComparisonViewState >> filter [

	^ filter
]

{ #category : 'presentation' }
MMCComparisonViewState >> header [

	^ MMCComparisonHeader on: comparison
]

{ #category : 'presentation' }
MMCComparisonViewState >> layerRows [

	^ (MMCComparisonLayerRows from: comparison) rows
]

{ #category : 'accessing' }
MMCComparisonViewState >> navigator [
	"Navigator on the selected file (without zone when none is selected)."

	^ navigator
]

{ #category : 'presentation' }
MMCComparisonViewState >> rows [
	"Filtered and sorted file rows."

	^ filter rowsFrom: comparison
]

{ #category : 'selection' }
MMCComparisonViewState >> select: aFileRowOrNil [
	"Select the file of aFileRow (nil clears the selection)."

	aFileRowOrNil ifNil: [ ^ self selectFile: nil ].
	self selectFile: aFileRowOrNil fileComparison
]

{ #category : 'selection' }
MMCComparisonViewState >> selectFile: aFileComparisonOrNil [

	selectedFile := aFileComparisonOrNil.
	navigator := MMCComparisonNavigator
		             on: aFileComparisonOrNil
		             typeName: filter typeName
]

{ #category : 'selection' }
MMCComparisonViewState >> selectFileNamed: aRelativeName [
	"Select the common file named aRelativeName (computed on demand); the selection is cleared when there is no such file."

	self selectFile: (comparison fileComparisonFor: aRelativeName)
]

{ #category : 'accessing' }
MMCComparisonViewState >> selectedFile [
	"The selected MMCFileComparison, nil when none."

	^ selectedFile
]

{ #category : 'initialization' }
MMCComparisonViewState >> setComparison: aCoverageComparison [

	comparison := aCoverageComparison.
	filter := MMCComparisonFileFilter new.
	navigator := MMCComparisonNavigator on: nil
]

{ #category : 'selection' }
MMCComparisonViewState >> typeName: aTypeNameOrNil [
	"Filter the files and the zones navigated on a type (nil = all)."

	filter typeName: aTypeNameOrNil.
	navigator typeName: aTypeNameOrNil
]

{ #category : 'presentation' }
MMCComparisonViewState >> typeRows [

	^ MMCComparisonTypeRow rowsFrom: comparison
]
