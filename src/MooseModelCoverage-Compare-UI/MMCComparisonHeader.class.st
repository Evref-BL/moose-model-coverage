"
I describe the top of the comparison view as texts: a banner (comparable or not), detail lines (verdict details or global figures) and warning lines. I only read the comparison.
"
Class {
	#name : 'MMCComparisonHeader',
	#superclass : 'Object',
	#instVars : [
		'comparison'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonHeader class >> on: aCoverageComparison [
	"Answer the header of aCoverageComparison."

	^ self new setComparison: aCoverageComparison
]

{ #category : 'accessing' }
MMCComparisonHeader >> bannerText [
	"Short text for the top of the view."

	self isComparable ifFalse: [
		^ 'Comparison impossible: ' , comparison verdict message ].
	^ 'Comparison of ' , comparison labelA , ' (A) and '
	  , comparison labelB , ' (B)'
]

{ #category : 'private' }
MMCComparisonHeader >> comparableLines [
	"Global figures of the files already computed."

	| summary |
	summary := comparison summary.
	^ OrderedCollection new
		  add:
			  'Coverage A: ' , (self percentText: summary percentageA)
			  , ', B: ' , (self percentText: summary percentageB);
		  add:
			  'Jaccard: '
			  , (MMCComparisonFileRow percentTextOf: summary jaccard)
			  , ', divergence: '
			  , (MMCComparisonFileRow percentTextOf: summary divergence);
		  add:
			  'Files: ' , summary commonFileCount printString , ' common, '
			  , summary filesOnlyA printString , ' only in A, '
			  , summary filesOnlyB printString , ' only in B, '
			  , summary excludedFileCount printString , ' excluded, '
			  , summary divergentFileCount printString , ' divergent';
		  yourself
]

{ #category : 'accessing' }
MMCComparisonHeader >> detailLines [
	"Lines detailing the verdict (incomparable) or the global figures (comparable)."

	^ self isComparable
		  ifTrue: [ self comparableLines ]
		  ifFalse: [ self incomparableLines ]
]

{ #category : 'testing' }
MMCComparisonHeader >> hasWarnings [

	^ comparison warnings isNotEmpty
]

{ #category : 'private' }
MMCComparisonHeader >> incomparableLines [
	"Reason, sides, root folders and verdict details."

	| verdict lines |
	verdict := comparison verdict.
	lines := OrderedCollection new.
	lines add: 'Reason: ' , verdict reason asString.
	verdict sides ifNotNil: [ :sides |
		lines add: 'Sides: ' , sides asString ].
	comparison rootFolderA ifNotNil: [ :each |
		lines add: 'Root folder A: ' , each asFileReference path pathString ].
	comparison rootFolderB ifNotNil: [ :each |
		lines add: 'Root folder B: ' , each asFileReference path pathString ].
	lines addAll: (self linesOfDetails: verdict details).
	^ lines
]

{ #category : 'testing' }
MMCComparisonHeader >> isComparable [

	^ comparison isComparable
]

{ #category : 'private' }
MMCComparisonHeader >> lineForWarning: aWarning [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Side ';
				  nextPutAll: aWarning side asString.
			  aWarning file ifNotNil: [ :file |
					  stream
						  nextPutAll: ', file ';
						  nextPutAll: file ].
			  stream
				  nextPutAll: ': ';
				  nextPutAll: aWarning message asString ]
]

{ #category : 'private' }
MMCComparisonHeader >> linesOfDetails: aDictionaryOrNil [

	aDictionaryOrNil ifNil: [ ^ #(  ) ].
	^ (aDictionaryOrNil keys sorted: [ :a :b | a asString <= b asString ])
		  collect: [ :key |
		  key asString , ': ' , (aDictionaryOrNil at: key) asString ]
]

{ #category : 'private' }
MMCComparisonHeader >> percentText: aPercentage [
	"aPercentage is in 0..100 (as in MMCComparisonSummary)."

	^ MMCComparisonFileRow percentTextOf:
		  (aPercentage ifNotNil: [ :each | each / 100 ])
]

{ #category : 'initialization' }
MMCComparisonHeader >> setComparison: aCoverageComparison [

	comparison := aCoverageComparison
]

{ #category : 'accessing' }
MMCComparisonHeader >> warningLines [
	"One text per warning, with its side and its file."

	^ comparison warnings collect: [ :each | self lineForWarning: each ]
]
