"
Comparison of the coverage of ONE file (identified by its name relative to the common root folder) by two models A and B imported from the same source. Immutable once built; the work is done at construction from two already computed MMCFileCoverage (the text of the file is therefore read once per side, by MMCModelFiles). Only positions are kept: no entity is stored.

State: #comparable, #textsDiffer (the two texts differ, the file is excluded), #unreadableA, #unreadableB, #unreadableBoth. A not comparable state computes no set: sizes are 0, ratios and metrics are nil, segments are empty.

Partition (comparable state): with A and B the covered sets of the two sides, bothSet = A inter B, onlyASet = A minus B, onlyBSet = B minus A, neitherSet = (1 to: size) minus (A union B); the four sets partition the characters 1..size. The significant versions use the covered SIGNIFICANT sets (characters that are not blanks/separators) within significantSet; they partition significantSet.

API conventions (the default unit of the comparison is SIGNIFICANT characters):
- sets and sizes: the bare name is RAW (bothSet, bothSize, size, divergenceSize, divergenceZoneCount); the 'significant' prefix gives the significant version (significantBothSet, significantBothSize, significantSize, significantDivergenceSize, significantDivergenceZoneCount).
- ratios and metrics: the bare name is SIGNIFICANT (jaccard, divergence, relativeDivergence, ratioA, ratioB, ratioDelta); the 'Raw' suffix gives the raw version (jaccardRaw, divergenceRaw, relativeDivergenceRaw, ratioARaw, ratioBRaw, ratioDeltaRaw).
- jaccard = |both| / |A union B| (1.0 when the union is empty); divergence = divergenceSize / size (nil when size is 0); relativeDivergence = 1 - jaccard; ratioA/ratioB are covered over size (0..1, nil when size is 0); ratioDelta = (ratioB - ratioA) * 100, in percentage points. All answers are Floats.
Positions are 1-based and inclusive, in characters. The sets answered are copies.
"
Class {
	#name : 'MMCFileComparison',
	#superclass : 'Object',
	#instVars : [
		'relativeName',
		'coverageA',
		'coverageB',
		'state',
		'size',
		'significantSize',
		'bothSet',
		'onlyASet',
		'onlyBSet',
		'neitherSet',
		'significantBothSet',
		'significantOnlyASet',
		'significantOnlyBSet',
		'significantNeitherSet'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCFileComparison class >> relativeName: aName coverageA: aCoverageA coverageB: aCoverageB [
	"Compare two already computed coverages of the same file."

	^ self new
		  setRelativeName: aName
		  coverageA: aCoverageA
		  coverageB: aCoverageB;
		  yourself
]

{ #category : 'accessing' }
MMCFileComparison >> bothSet [

	^ bothSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> bothSize [

	^ bothSet size
]

{ #category : 'private' }
MMCFileComparison >> computeSets [

	| whole significant parts |
	size := coverageA size.
	whole := size = 0
		         ifTrue: [ MMCIntervalSet new ]
		         ifFalse: [ MMCIntervalSet withAll: { (1 to: size) } ].
	parts := self
		         partitionCovered: coverageA coveredSet
		         and: coverageB coveredSet
		         within: whole.
	bothSet := parts first.
	onlyASet := parts second.
	onlyBSet := parts third.
	neitherSet := parts fourth.
	significant := coverageA significantSet.
	significantSize := significant size.
	parts := self
		         partitionCovered: coverageA coveredSignificantSet
		         and: coverageB coveredSignificantSet
		         within: significant.
	significantBothSet := parts first.
	significantOnlyASet := parts second.
	significantOnlyBSet := parts third.
	significantNeitherSet := parts fourth
]

{ #category : 'private' }
MMCFileComparison >> computeState [

	| readableA readableB |
	readableA := coverageA isReadable.
	readableB := coverageB isReadable.
	(readableA or: [ readableB ]) ifFalse: [ ^ #unreadableBoth ].
	readableA ifFalse: [ ^ #unreadableA ].
	readableB ifFalse: [ ^ #unreadableB ].
	coverageA size = coverageB size ifFalse: [ ^ #textsDiffer ].
	^ coverageA text = coverageB text
		  ifTrue: [ #comparable ]
		  ifFalse: [ #textsDiffer ]
]

{ #category : 'accessing' }
MMCFileComparison >> coverageA [

	^ coverageA
]

{ #category : 'accessing' }
MMCFileComparison >> coverageB [

	^ coverageB
]

{ #category : 'private' }
MMCFileComparison >> deltaOf: aRatioA and: aRatioB [

	(aRatioA isNil or: [ aRatioB isNil ]) ifTrue: [ ^ nil ].
	^ aRatioB - aRatioA * 100
]

{ #category : 'accessing' }
MMCFileComparison >> divergence [
	"Significant unit: divergence size over significant size, nil when it is 0."

	^ self ratioOf: self significantDivergenceSize over: significantSize
]

{ #category : 'accessing' }
MMCFileComparison >> divergenceRaw [

	^ self ratioOf: self divergenceSize over: size
]

{ #category : 'accessing' }
MMCFileComparison >> divergenceSize [
	"Raw characters covered by exactly one of the two models."

	^ self onlyASize + self onlyBSize
]

{ #category : 'accessing' }
MMCFileComparison >> divergenceZoneCount [
	"Number of raw intervals of onlyASet plus the number of those of onlyBSet."

	^ onlyASet intervalCount + onlyBSet intervalCount
]

{ #category : 'testing' }
MMCFileComparison >> isComparable [

	^ state = #comparable
]

{ #category : 'accessing' }
MMCFileComparison >> jaccard [
	"Significant unit: |both| / |A union B|, 1.0 when the union is empty, nil when not comparable."

	^ self
		  jaccardBoth: self significantBothSize
		  onlyA: self significantOnlyASize
		  onlyB: self significantOnlyBSize
]

{ #category : 'private' }
MMCFileComparison >> jaccardBoth: aBothSize onlyA: anOnlyASize onlyB: anOnlyBSize [

	| union |
	self isComparable ifFalse: [ ^ nil ].
	union := aBothSize + anOnlyASize + anOnlyBSize.
	union = 0 ifTrue: [ ^ 1.0 ].
	^ (aBothSize / union) asFloat
]

{ #category : 'accessing' }
MMCFileComparison >> jaccardRaw [

	^ self
		  jaccardBoth: self bothSize
		  onlyA: self onlyASize
		  onlyB: self onlyBSize
]

{ #category : 'accessing' }
MMCFileComparison >> neitherSet [

	^ neitherSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> neitherSize [

	^ neitherSet size
]

{ #category : 'accessing' }
MMCFileComparison >> onlyASet [

	^ onlyASet copy
]

{ #category : 'accessing' }
MMCFileComparison >> onlyASize [

	^ onlyASet size
]

{ #category : 'accessing' }
MMCFileComparison >> onlyBSet [

	^ onlyBSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> onlyBSize [

	^ onlyBSet size
]

{ #category : 'private' }
MMCFileComparison >> partitionCovered: aSetA and: aSetB within: aWholeSet [
	"Answer #(both onlyA onlyB neither) as MMCIntervalSets partitioning aWholeSet."

	| a b |
	a := aSetA intersection: aWholeSet.
	b := aSetB intersection: aWholeSet.
	^ {
		  (a intersection: b).
		  (a difference: b).
		  (b difference: a).
		  (aWholeSet difference: (a union: b)) }
]

{ #category : 'private' }
MMCFileComparison >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: relativeName;
		space;
		print: state;
		nextPut: $)
]

{ #category : 'accessing' }
MMCFileComparison >> ratioA [
	"Significant unit: covered significant characters of A over significant size (0..1), nil when it is 0."

	^ self
		  ratioOf: self significantBothSize + self significantOnlyASize
		  over: significantSize
]

{ #category : 'accessing' }
MMCFileComparison >> ratioARaw [

	^ self ratioOf: self bothSize + self onlyASize over: size
]

{ #category : 'accessing' }
MMCFileComparison >> ratioB [

	^ self
		  ratioOf: self significantBothSize + self significantOnlyBSize
		  over: significantSize
]

{ #category : 'accessing' }
MMCFileComparison >> ratioBRaw [

	^ self ratioOf: self bothSize + self onlyBSize over: size
]

{ #category : 'accessing' }
MMCFileComparison >> ratioDelta [
	"B minus A in percentage points (significant unit), nil when the size is 0."

	^ self deltaOf: self ratioA and: self ratioB
]

{ #category : 'accessing' }
MMCFileComparison >> ratioDeltaRaw [

	^ self deltaOf: self ratioARaw and: self ratioBRaw
]

{ #category : 'private' }
MMCFileComparison >> ratioOf: aCoveredSize over: aTotal [

	aTotal = 0 ifTrue: [ ^ nil ].
	^ (aCoveredSize / aTotal) asFloat
]

{ #category : 'accessing' }
MMCFileComparison >> relativeDivergence [

	^ self jaccard ifNotNil: [ :j | 1.0 - j ]
]

{ #category : 'accessing' }
MMCFileComparison >> relativeDivergenceRaw [

	^ self jaccardRaw ifNotNil: [ :j | 1.0 - j ]
]

{ #category : 'accessing' }
MMCFileComparison >> relativeName [

	^ relativeName
]

{ #category : 'accessing' }
MMCFileComparison >> segments [
	"Answer the ordered MMCComparisonSegments (raw characters) covering 1..size without gap. Derived on each call, not stored; empty when not comparable."

	| result |
	result := OrderedCollection new.
	{
		(#both -> bothSet).
		(#onlyA -> onlyASet).
		(#onlyB -> onlyBSet).
		(#neither -> neitherSet) } do: [ :association |
			association value intervalsDo: [ :interval |
					result add:
						(MMCComparisonSegment interval: interval label: association key) ] ].
	^ result asArray sorted: [ :a :b |
		  a interval first <= b interval first ]
]

{ #category : 'private' }
MMCFileComparison >> setRelativeName: aName coverageA: aCoverageA coverageB: aCoverageB [

	relativeName := aName.
	coverageA := aCoverageA.
	coverageB := aCoverageB.
	state := self computeState.
	size := 0.
	significantSize := 0.
	bothSet := MMCIntervalSet new.
	onlyASet := MMCIntervalSet new.
	onlyBSet := MMCIntervalSet new.
	neitherSet := MMCIntervalSet new.
	significantBothSet := MMCIntervalSet new.
	significantOnlyASet := MMCIntervalSet new.
	significantOnlyBSet := MMCIntervalSet new.
	significantNeitherSet := MMCIntervalSet new.
	self isComparable ifTrue: [ self computeSets ]
]

{ #category : 'accessing' }
MMCFileComparison >> significantBothSet [

	^ significantBothSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> significantBothSize [

	^ significantBothSet size
]

{ #category : 'accessing' }
MMCFileComparison >> significantDivergenceSize [

	^ self significantOnlyASize + self significantOnlyBSize
]

{ #category : 'accessing' }
MMCFileComparison >> significantDivergenceZoneCount [

	^ significantOnlyASet intervalCount
	  + significantOnlyBSet intervalCount
]

{ #category : 'accessing' }
MMCFileComparison >> significantNeitherSet [

	^ significantNeitherSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> significantNeitherSize [

	^ significantNeitherSet size
]

{ #category : 'accessing' }
MMCFileComparison >> significantOnlyASet [

	^ significantOnlyASet copy
]

{ #category : 'accessing' }
MMCFileComparison >> significantOnlyASize [

	^ significantOnlyASet size
]

{ #category : 'accessing' }
MMCFileComparison >> significantOnlyBSet [

	^ significantOnlyBSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> significantOnlyBSize [

	^ significantOnlyBSet size
]

{ #category : 'accessing' }
MMCFileComparison >> significantSize [
	"Number of significant characters of the file; 0 when not comparable."

	^ significantSize
]

{ #category : 'accessing' }
MMCFileComparison >> size [
	"Number of characters of the file (raw unit); 0 when not comparable."

	^ size
]

{ #category : 'accessing' }
MMCFileComparison >> state [
	"#comparable, #textsDiffer, #unreadableA, #unreadableB or #unreadableBoth."

	^ state
]
