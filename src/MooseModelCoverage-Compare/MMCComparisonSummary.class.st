"
Immutable aggregate of the comparison of two models over the COMMON files whose comparison is computed and comparable (files existing only on one side or excluded are never summed, so they bias nothing).
- commonFileCount: number of files common to both models (relative names); fileCount: number of those aggregated (comparable); excludedFileCount: computed common files that are not comparable (texts differ, unreadable); filesOnlyA / filesOnlyB: numbers of files present in one model only; divergentFileCount: aggregated files whose significant divergence size is not 0; isComplete: every common file is computed.
- size / significantSize; coveredSizeA/B and significantCoveredSizeA/B; bothSize, onlyASize, onlyBSize and significant versions (bare name = raw, 'significant' prefix = significant).
- Metrics: percentageA, percentageB, delta (B - A, points), jaccard, divergence, relativeDivergence in the SIGNIFICANT unit by default and with a 'Raw' suffix in raw characters (percentageARaw...). They are nil when the size is 0 (jaccard is nil when no file is aggregated, 1.0 when the union is empty). Percentages are in 0..100.
The global coverage rate of each model over ALL its files is not part of the summary (it would force the computation of every file): use MMCCoverageComparison>>filesA / filesB globalSummary after computeAll if needed.
"
Class {
	#name : 'MMCComparisonSummary',
	#superclass : 'Object',
	#instVars : [
		'commonFileCount',
		'fileCount',
		'excludedFileCount',
		'filesOnlyA',
		'filesOnlyB',
		'divergentFileCount',
		'size',
		'significantSize',
		'coveredSizeA',
		'coveredSizeB',
		'significantCoveredSizeA',
		'significantCoveredSizeB',
		'bothSize',
		'onlyASize',
		'onlyBSize',
		'significantBothSize',
		'significantOnlyASize',
		'significantOnlyBSize'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCComparisonSummary class >> comparisons: aCollection commonFileCount: aCommonCount filesOnlyA: aCountA filesOnlyB: aCountB [
	"Aggregate the comparable ones of aCollection of MMCFileComparison; the others count as excluded."

	^ self new
		  setComparisons: aCollection
		  commonFileCount: aCommonCount
		  filesOnlyA: aCountA
		  filesOnlyB: aCountB;
		  yourself
]

{ #category : 'instance creation' }
MMCComparisonSummary class >> empty [

	^ self
		  comparisons: #(  )
		  commonFileCount: 0
		  filesOnlyA: 0
		  filesOnlyB: 0
]

{ #category : 'accessing' }
MMCComparisonSummary >> bothSize [

	^ bothSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> commonFileCount [

	^ commonFileCount
]

{ #category : 'accessing' }
MMCComparisonSummary >> coveredSizeA [

	^ coveredSizeA
]

{ #category : 'accessing' }
MMCComparisonSummary >> coveredSizeB [

	^ coveredSizeB
]

{ #category : 'accessing' }
MMCComparisonSummary >> delta [
	"B minus A, in percentage points (significant unit)."

	^ self deltaOf: self percentageA and: self percentageB
]

{ #category : 'private' }
MMCComparisonSummary >> deltaOf: aPercentageA and: aPercentageB [

	(aPercentageA isNil or: [ aPercentageB isNil ]) ifTrue: [ ^ nil ].
	^ aPercentageB - aPercentageA
]

{ #category : 'accessing' }
MMCComparisonSummary >> deltaRaw [

	^ self deltaOf: self percentageARaw and: self percentageBRaw
]

{ #category : 'accessing' }
MMCComparisonSummary >> divergence [
	"Significant unit: (onlyA + onlyB) over significant size, a ratio in 0..1; nil when the size is 0."

	significantSize = 0 ifTrue: [ ^ nil ].
	^ (significantOnlyASize + significantOnlyBSize / significantSize)
		  asFloat
]

{ #category : 'accessing' }
MMCComparisonSummary >> divergenceRaw [

	size = 0 ifTrue: [ ^ nil ].
	^ (onlyASize + onlyBSize / size) asFloat
]

{ #category : 'accessing' }
MMCComparisonSummary >> divergentFileCount [

	^ divergentFileCount
]

{ #category : 'accessing' }
MMCComparisonSummary >> excludedFileCount [

	^ excludedFileCount
]

{ #category : 'accessing' }
MMCComparisonSummary >> fileCount [

	^ fileCount
]

{ #category : 'accessing' }
MMCComparisonSummary >> filesOnlyA [

	^ filesOnlyA
]

{ #category : 'accessing' }
MMCComparisonSummary >> filesOnlyB [

	^ filesOnlyB
]

{ #category : 'testing' }
MMCComparisonSummary >> isComplete [
	"Every common file is computed."

	^ fileCount + excludedFileCount >= commonFileCount
]

{ #category : 'accessing' }
MMCComparisonSummary >> jaccard [

	^ self
		  jaccardBoth: significantBothSize
		  onlyA: significantOnlyASize
		  onlyB: significantOnlyBSize
]

{ #category : 'private' }
MMCComparisonSummary >> jaccardBoth: aBoth onlyA: anOnlyA onlyB: anOnlyB [

	| union |
	fileCount = 0 ifTrue: [ ^ nil ].
	union := aBoth + anOnlyA + anOnlyB.
	union = 0 ifTrue: [ ^ 1.0 ].
	^ (aBoth / union) asFloat
]

{ #category : 'accessing' }
MMCComparisonSummary >> jaccardRaw [

	^ self jaccardBoth: bothSize onlyA: onlyASize onlyB: onlyBSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> onlyASize [

	^ onlyASize
]

{ #category : 'accessing' }
MMCComparisonSummary >> onlyBSize [

	^ onlyBSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> percentageA [

	^ self percentageOf: significantCoveredSizeA over: significantSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> percentageARaw [

	^ self percentageOf: coveredSizeA over: size
]

{ #category : 'accessing' }
MMCComparisonSummary >> percentageB [

	^ self percentageOf: significantCoveredSizeB over: significantSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> percentageBRaw [

	^ self percentageOf: coveredSizeB over: size
]

{ #category : 'private' }
MMCComparisonSummary >> percentageOf: aCoveredSize over: aTotal [

	aTotal = 0 ifTrue: [ ^ nil ].
	^ (aCoveredSize * 100 / aTotal) asFloat
]

{ #category : 'private' }
MMCComparisonSummary >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: fileCount;
		nextPutAll: ' files)'
]

{ #category : 'accessing' }
MMCComparisonSummary >> relativeDivergence [

	^ self jaccard ifNotNil: [ :j | 1.0 - j ]
]

{ #category : 'accessing' }
MMCComparisonSummary >> relativeDivergenceRaw [

	^ self jaccardRaw ifNotNil: [ :j | 1.0 - j ]
]

{ #category : 'private' }
MMCComparisonSummary >> setComparisons: aCollection commonFileCount: aCommonCount filesOnlyA: aCountA filesOnlyB: aCountB [

	| comparable |
	commonFileCount := aCommonCount.
	filesOnlyA := aCountA.
	filesOnlyB := aCountB.
	comparable := aCollection select: [ :each | each isComparable ].
	fileCount := comparable size.
	excludedFileCount := aCollection size - fileCount.
	divergentFileCount := (comparable select: [ :each |
		                       each significantDivergenceSize > 0 ]) size.
	size := comparable sum: [ :each | each size ] ifEmpty: [ 0 ].
	significantSize := comparable
		                   sum: [ :each | each significantSize ]
		                   ifEmpty: [ 0 ].
	bothSize := comparable sum: [ :each | each bothSize ] ifEmpty: [ 0 ].
	onlyASize := comparable
		             sum: [ :each | each onlyASize ]
		             ifEmpty: [ 0 ].
	onlyBSize := comparable
		             sum: [ :each | each onlyBSize ]
		             ifEmpty: [ 0 ].
	significantBothSize := comparable
		                       sum: [ :each | each significantBothSize ]
		                       ifEmpty: [ 0 ].
	significantOnlyASize := comparable
		                        sum: [ :each | each significantOnlyASize ]
		                        ifEmpty: [ 0 ].
	significantOnlyBSize := comparable
		                        sum: [ :each | each significantOnlyBSize ]
		                        ifEmpty: [ 0 ].
	coveredSizeA := bothSize + onlyASize.
	coveredSizeB := bothSize + onlyBSize.
	significantCoveredSizeA := significantBothSize + significantOnlyASize.
	significantCoveredSizeB := significantBothSize + significantOnlyBSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> significantBothSize [

	^ significantBothSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> significantCoveredSizeA [

	^ significantCoveredSizeA
]

{ #category : 'accessing' }
MMCComparisonSummary >> significantCoveredSizeB [

	^ significantCoveredSizeB
]

{ #category : 'accessing' }
MMCComparisonSummary >> significantOnlyASize [

	^ significantOnlyASize
]

{ #category : 'accessing' }
MMCComparisonSummary >> significantOnlyBSize [

	^ significantOnlyBSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> significantSize [

	^ significantSize
]

{ #category : 'accessing' }
MMCComparisonSummary >> size [

	^ size
]
