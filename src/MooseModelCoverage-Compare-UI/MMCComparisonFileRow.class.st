"
I am a presentation row wrapping one MMCFileComparison for a table of files: raw values (ratios, delta, jaccard, divergence, state), their text variants ('-' when not available, never an error) and sort keys per column.
"
Class {
	#name : 'MMCComparisonFileRow',
	#superclass : 'Object',
	#instVars : [
		'fileComparison'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonFileRow class >> on: aFileComparison [
	"Answer a row wrapping aFileComparison."

	^ self new setFileComparison: aFileComparison
]

{ #category : 'texts' }
MMCComparisonFileRow class >> percentTextOf: aRatio [
	"Text of a ratio (0..1) as a percent, '-' when nil."

	aRatio ifNil: [ ^ '-' ].
	^ ((aRatio * 100) asFloat printShowingDecimalPlaces: 1) , ' %'
]

{ #category : 'texts' }
MMCComparisonFileRow class >> pointsTextOf: aNumber [
	"Signed text of a difference in percentage points, '-' when nil."

	| text |
	aNumber ifNil: [ ^ '-' ].
	text := aNumber abs asFloat printShowingDecimalPlaces: 1.
	^ (aNumber < 0
		   ifTrue: [ '-' ]
		   ifFalse: [ '+' ]) , text , ' pt'
]

{ #category : 'texts' }
MMCComparisonFileRow class >> stateTextFor: aState [
	"Short readable text of a file comparison state."

	aState = #comparable ifTrue: [ ^ 'comparable' ].
	aState = #textsDiffer ifTrue: [ ^ 'texts differ' ].
	aState = #unreadableA ifTrue: [ ^ 'unreadable in A' ].
	aState = #unreadableB ifTrue: [ ^ 'unreadable in B' ].
	aState = #unreadableBoth ifTrue: [ ^ 'unreadable in A and B' ].
	^ aState asString
]

{ #category : 'private' }
MMCComparisonFileRow >> comparableValue: aBlock [
	"Answer the value of aBlock, nil when the file is excluded or the value cannot be computed."

	fileComparison isComparable ifFalse: [ ^ nil ].
	^ [ aBlock value ]
		  on: ZeroDivide
		  do: [ :error | nil ]
]

{ #category : 'accessing' }
MMCComparisonFileRow >> delta [
	"B minus A in percentage points, nil when not available."

	^ self comparableValue: [ fileComparison ratioDelta ]
]

{ #category : 'texts' }
MMCComparisonFileRow >> deltaText [

	^ self class pointsTextOf: self delta
]

{ #category : 'depth' }
MMCComparisonFileRow >> depthA [
	"Max Depth of the layers of the file in A, nil when not available (excluded or unreadable file, no layer comparison)."

	^ self layerDepthOf: [ :layers | layers maxDepthA ]
]

{ #category : 'depth' }
MMCComparisonFileRow >> depthAText [
	"Depth in A as text, '-' when not available."

	^ self depthA ifNil: [ '-' ] ifNotNil: [ :depth | depth printString ]
]

{ #category : 'depth' }
MMCComparisonFileRow >> depthB [
	"Max Depth of the layers of the file in B, nil when not available."

	^ self layerDepthOf: [ :layers | layers maxDepthB ]
]

{ #category : 'depth' }
MMCComparisonFileRow >> depthBText [
	"Depth in B as text, '-' when not available."

	^ self depthB ifNil: [ '-' ] ifNotNil: [ :depth | depth printString ]
]

{ #category : 'accessing' }
MMCComparisonFileRow >> divergence [

	^ self comparableValue: [ fileComparison divergence ]
]

{ #category : 'texts' }
MMCComparisonFileRow >> divergenceText [

	^ self class percentTextOf: self divergence
]

{ #category : 'accessing' }
MMCComparisonFileRow >> fileComparison [

	^ fileComparison
]

{ #category : 'testing' }
MMCComparisonFileRow >> isDivergent [

	^ fileComparison isComparable and: [
		  fileComparison significantDivergenceSize > 0 ]
]

{ #category : 'testing' }
MMCComparisonFileRow >> isExcluded [

	^ fileComparison isComparable not
]

{ #category : 'testing' }
MMCComparisonFileRow >> isIdentical [

	^ fileComparison isComparable and: [
		  fileComparison significantDivergenceSize = 0 ]
]

{ #category : 'accessing' }
MMCComparisonFileRow >> jaccard [

	^ self comparableValue: [ fileComparison jaccard ]
]

{ #category : 'texts' }
MMCComparisonFileRow >> jaccardText [

	^ self class percentTextOf: self jaccard
]

{ #category : 'depth' }
MMCComparisonFileRow >> layerDepthOf: aBlock [
	"Answer the value of aBlock on the layer comparison of the file, nil when there is none."

	^ fileComparison isComparable
		  ifFalse: [ nil ]
		  ifTrue: [
				  fileComparison layerComparison ifNotNil: [ :layers |
					  aBlock value: layers ] ]
]

{ #category : 'printing' }
MMCComparisonFileRow >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self relativeName;
		nextPut: $)
]

{ #category : 'accessing' }
MMCComparisonFileRow >> ratioA [
	"Ratio 0..1 of A, nil when not available."

	^ self comparableValue: [ fileComparison ratioA ]
]

{ #category : 'texts' }
MMCComparisonFileRow >> ratioAText [

	^ self class percentTextOf: self ratioA
]

{ #category : 'accessing' }
MMCComparisonFileRow >> ratioB [
	"Ratio 0..1 of B, nil when not available."

	^ self comparableValue: [ fileComparison ratioB ]
]

{ #category : 'texts' }
MMCComparisonFileRow >> ratioBText [

	^ self class percentTextOf: self ratioB
]

{ #category : 'accessing' }
MMCComparisonFileRow >> relativeName [

	^ fileComparison relativeName
]

{ #category : 'initialization' }
MMCComparisonFileRow >> setFileComparison: aFileComparison [

	fileComparison := aFileComparison
]

{ #category : 'sorting' }
MMCComparisonFileRow >> sortKeyFor: aColumnSymbol [
	"Answer the key used to sort on aColumnSymbol (#file #ratioA #ratioB #delta #jaccard #divergence #state #depthA #depthB). Numeric keys are nil when not available (to be sorted last)."

	aColumnSymbol = #file ifTrue: [ ^ self relativeName asLowercase ].
	aColumnSymbol = #ratioA ifTrue: [ ^ self ratioA ].
	aColumnSymbol = #ratioB ifTrue: [ ^ self ratioB ].
	aColumnSymbol = #delta ifTrue: [ ^ self delta ].
	aColumnSymbol = #jaccard ifTrue: [ ^ self jaccard ].
	aColumnSymbol = #divergence ifTrue: [ ^ self divergence ].
	aColumnSymbol = #state ifTrue: [ ^ self state asString ].
	aColumnSymbol = #depthA ifTrue: [ ^ self depthA ].
	aColumnSymbol = #depthB ifTrue: [ ^ self depthB ].
	^ nil
]

{ #category : 'accessing' }
MMCComparisonFileRow >> state [

	^ fileComparison state
]

{ #category : 'texts' }
MMCComparisonFileRow >> stateText [

	^ self class stateTextFor: self state
]

{ #category : 'texts' }
MMCComparisonFileRow >> textFor: aColumnSymbol [
	"Text shown in the column aColumnSymbol."

	aColumnSymbol = #file ifTrue: [ ^ self relativeName ].
	aColumnSymbol = #ratioA ifTrue: [ ^ self ratioAText ].
	aColumnSymbol = #ratioB ifTrue: [ ^ self ratioBText ].
	aColumnSymbol = #delta ifTrue: [ ^ self deltaText ].
	aColumnSymbol = #jaccard ifTrue: [ ^ self jaccardText ].
	aColumnSymbol = #divergence ifTrue: [ ^ self divergenceText ].
	aColumnSymbol = #state ifTrue: [ ^ self stateText ].
	aColumnSymbol = #depthA ifTrue: [ ^ self depthAText ].
	aColumnSymbol = #depthB ifTrue: [ ^ self depthBText ].
	^ '-'
]
