"
Comparison of the coverage of ONE file (identified by its name relative to the common root folder) by two models A and B imported from the same source. Immutable once built; the work is done at construction from two already computed MMCFileCoverage (the text of the file is therefore read once per side, by MMCModelFiles). Only positions are kept: no entity is stored.

State: #comparable, #textsDiffer (the two texts differ, the file is excluded), #unreadableA, #unreadableB, #unreadableBoth. A not comparable state computes no set: sizes are 0, ratios and metrics are nil, segments are empty.

Partition (comparable state): with A and B the covered sets of the two sides, bothSet = A inter B, onlyASet = A minus B, onlyBSet = B minus A, neitherSet = (1 to: size) minus (A union B); the four sets partition the characters 1..size. The significant versions use the covered SIGNIFICANT sets (characters that are not blanks/separators) within significantSet; they partition significantSet.

API conventions (the default unit of the comparison is SIGNIFICANT characters):
- sets and sizes: the bare name is RAW (bothSet, bothSize, size, divergenceSize, divergenceZoneCount); the 'significant' prefix gives the significant version (significantBothSet, significantBothSize, significantSize, significantDivergenceSize, significantDivergenceZoneCount).
- ratios and metrics: the bare name is SIGNIFICANT (jaccard, divergence, relativeDivergence, ratioA, ratioB, ratioDelta); the 'Raw' suffix gives the raw version (jaccardRaw, divergenceRaw, relativeDivergenceRaw, ratioARaw, ratioBRaw, ratioDeltaRaw).
- jaccard = |both| / |A union B| (1.0 when the union is empty); divergence = divergenceSize / size (nil when size is 0); relativeDivergence = 1 - jaccard; ratioA/ratioB are covered over size (0..1, nil when size is 0); ratioDelta = (ratioB - ratioA) * 100, in percentage points. All answers are Floats.
Positions are 1-based and inclusive, in characters. The sets answered are copies.

PHASE B (lazy, cached, per file; never computed at construction, nothing to compute when the state is not #comparable: empty collections or nil, no error):
- divergence zones (MMCDivergenceZone): divergenceZones (sorted by start then side), onlyAZones, onlyBZones, zoneAt:, zonesInLines:to:, nextZoneAfter:, previousZoneBefore:, significantDivergenceZoneCount (= number of zones). A zone is a raw interval of onlyASet / onlyBSet trimmed of its leading and trailing blanks; intervals made only of blanks are discarded. divergenceZoneCount keeps counting the RAW intervals.
- entity types (MMCTypeComparison): typeComparisons (by decreasing significantDivergenceSize then name), typeComparisonFor:, typeNames (union of the types of both sides).
- layers (MMCLayerComparison, secondary and structural): layerComparison, nil when not comparable.
The caches live in the instance, so MMCCoverageComparison>>invalidate, which drops its file comparisons, drops them too. Result objects keep no model entity: only positions, type names and numbers (and a back reference to this comparison for the zones).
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
		'significantNeitherSet',
		'divergenceZones',
		'typeComparisonsByName',
		'layerComparison',
		'typeMismatchSet',
		'significantTypeMismatchSet'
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
MMCFileComparison >> computeDivergenceZones [
	"Answer the zones of both sides sorted by start (the two sides never overlap)."

	| zones |
	self isComparable ifFalse: [ ^ #(  ) ].
	zones := OrderedCollection new.
	zones addAll:
		(self zonesOf: onlyASet side: #onlyA coverage: coverageA).
	zones addAll:
		(self zonesOf: onlyBSet side: #onlyB coverage: coverageB).
	^ (zones sorted: [ :a :b | a interval first <= b interval first ])
		  asArray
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

{ #category : 'private' }
MMCFileComparison >> computeTypeComparisons [

	| result intervalsA intervalsB |
	result := Dictionary new.
	self isComparable ifFalse: [ ^ result ].
	intervalsA := self regionIntervalsByTypeIn: coverageA.
	intervalsB := self regionIntervalsByTypeIn: coverageB.
	(intervalsA keys asSet
		 addAll: intervalsB keys;
		 yourself) do: [ :name |
			result at: name put: (MMCTypeComparison
					 typeName: name
					 intervalsA: (intervalsA at: name ifAbsent: [ #(  ) ])
					 intervalsB: (intervalsB at: name ifAbsent: [ #(  ) ])
					 in: self) ].
	^ result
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

{ #category : 'divergence zones' }
MMCFileComparison >> divergenceZones [
	"Answer the MMCDivergenceZones of the file (see MMCDivergenceZone), sorted by start then side; no zone when the state is not #comparable. Computed on the first request then cached (the coverages are immutable); the answer is a fresh Array."

	^ (divergenceZones ifNil: [
		   divergenceZones := self computeDivergenceZones ]) copy
]

{ #category : 'type mismatch' }
MMCFileComparison >> ensureTypeMismatchSets [
	"Compute and cache the type mismatch sets (coverages are immutable)."

	| common intervalsA intervalsB whole |
	typeMismatchSet ifNotNil: [ ^ self ].
	typeMismatchSet := MMCIntervalSet new.
	significantTypeMismatchSet := MMCIntervalSet new.
	self isComparable ifFalse: [ ^ self ].
	common := MMCIntervalSet new.
	whole := 1 to: size.
	intervalsA := self regionIntervalsByTypeIn: coverageA.
	intervalsB := self regionIntervalsByTypeIn: coverageB.
	intervalsA keysAndValuesDo: [ :name :each |
			intervalsB at: name ifPresent: [ :other |
					common := common union:
						          (((MMCIntervalSet withAll: each) clampedTo: whole)
							           intersection:
							           ((MMCIntervalSet withAll: other) clampedTo: whole)) ] ].
	typeMismatchSet := bothSet difference: common.
	significantTypeMismatchSet := significantBothSet difference: common
]

{ #category : 'type mismatch' }
MMCFileComparison >> hasTypeMismatch [
	"True when at least one significant character is covered by both models with no common type."

	^ self significantTypeMismatchSize > 0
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

{ #category : 'layers' }
MMCFileComparison >> layerComparison [
	"Answer the MMCLayerComparison of the region layers of both models (SECONDARY and structural: it depends on the granularity of the regions of each importer), nil when the state is not #comparable. Computed on the first request then cached; it uses the layer profiles of the file coverages."

	self isComparable ifFalse: [ ^ nil ].
	^ layerComparison ifNil: [
			  layerComparison := MMCLayerComparison
				                     profileA: coverageA layerProfile
				                     profileB: coverageB layerProfile
				                     significantSet: coverageA significantSet ]
]

{ #category : 'accessing' }
MMCFileComparison >> neitherSet [

	^ neitherSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> neitherSize [

	^ neitherSet size
]

{ #category : 'divergence zones' }
MMCFileComparison >> nextZoneAfter: aPosition [
	"Answer the first divergence zone starting after aPosition, nil when there is none."

	^ self divergenceZones
		  detect: [ :each | each interval first > aPosition ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MMCFileComparison >> onlyASet [

	^ onlyASet copy
]

{ #category : 'accessing' }
MMCFileComparison >> onlyASize [

	^ onlyASet size
]

{ #category : 'divergence zones' }
MMCFileComparison >> onlyAZones [
	"Answer the divergence zones covered by A only, in increasing order."

	^ self divergenceZones select: [ :each | each isOnlyA ]
]

{ #category : 'accessing' }
MMCFileComparison >> onlyBSet [

	^ onlyBSet copy
]

{ #category : 'accessing' }
MMCFileComparison >> onlyBSize [

	^ onlyBSet size
]

{ #category : 'divergence zones' }
MMCFileComparison >> onlyBZones [
	"Answer the divergence zones covered by B only, in increasing order."

	^ self divergenceZones select: [ :each | each isOnlyB ]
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

{ #category : 'divergence zones' }
MMCFileComparison >> previousZoneBefore: aPosition [
	"Answer the last divergence zone ending before aPosition, nil when there is none."

	^ self divergenceZones reverse
		  detect: [ :each | each interval last < aPosition ]
		  ifNone: [ nil ]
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

{ #category : 'private' }
MMCFileComparison >> regionIntervalsByTypeIn: aCoverage [
	"Answer a dictionary typeName -> intervals of the regions of this type in aCoverage."

	| result |
	result := Dictionary new.
	aCoverage regions do: [ :each |
			(result at: each typeName ifAbsentPut: [ OrderedCollection new ])
				add: each interval ].
	^ result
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

{ #category : 'divergence zones' }
MMCFileComparison >> significantDivergenceZoneCount [
	"Answer the number of divergence zones (see divergenceZones: raw intervals trimmed of blanks, those without significant character discarded). divergenceZoneCount keeps the raw count of intervals."

	^ self divergenceZones size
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

{ #category : 'type mismatch' }
MMCFileComparison >> significantTypeMismatchSet [
	"Answer (a copy of) the typeMismatchSet restricted to the significant characters (see significantBothSet)."

	self ensureTypeMismatchSets.
	^ significantTypeMismatchSet copy
]

{ #category : 'type mismatch' }
MMCFileComparison >> significantTypeMismatchSize [

	^ self significantTypeMismatchSet size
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

{ #category : 'entity types' }
MMCFileComparison >> typeComparisonFor: aTypeName [
	"Answer the MMCTypeComparison of aTypeName (without prefix, e.g. 'Method'), nil when no region of this type exists in A or B or when the state is not #comparable."

	^ self typeComparisonsByName at: aTypeName ifAbsent: [ nil ]
]

{ #category : 'entity types' }
MMCFileComparison >> typeComparisons [
	"Answer the MMCTypeComparisons of every type present in A or in B, sorted by decreasing significantDivergenceSize then type name; empty when the state is not #comparable. Computed on the first request then cached."

	^ (self typeComparisonsByName values sorted: [ :a :b |
		   a sortsBefore: b ]) asArray
]

{ #category : 'private' }
MMCFileComparison >> typeComparisonsByName [
	"Answer the cached dictionary typeName -> MMCTypeComparison (do not expose)."

	^ typeComparisonsByName ifNil: [
		  typeComparisonsByName := self computeTypeComparisons ]
]

{ #category : 'type mismatch' }
MMCFileComparison >> typeMismatchIntervals [
	"Answer the maximal intervals (Array of Intervals) of the typeMismatchSet, in ascending order."

	^ self typeMismatchSet intervals asArray
]

{ #category : 'type mismatch' }
MMCFileComparison >> typeMismatchRatio [
	"Significant unit: significantTypeMismatchSize over significantBothSize (0..1), nil when there is no significant 'both' character (as the other ratios)."

	^ self
		  ratioOf: self significantTypeMismatchSize
		  over: self significantBothSize
]

{ #category : 'type mismatch' }
MMCFileComparison >> typeMismatchSet [
	"Answer (a copy of) the characters covered by BOTH models (see bothSet) but for which no single entity type covers them on both sides: bothSet minus the union over every type T of (A_T intersection B_T), where A_T / B_T are the characters covered by regions of type T in A / B. Nesting is not a mismatch: a character covered in A by Class>Method and in B only by Class lies in A_Class intersection B_Class, so it is excluded. Empty when the state is not #comparable. Computed on the first request then cached."

	self ensureTypeMismatchSets.
	^ typeMismatchSet copy
]

{ #category : 'type mismatch' }
MMCFileComparison >> typeMismatchSize [

	^ self typeMismatchSet size
]

{ #category : 'entity types' }
MMCFileComparison >> typeNames [
	"Answer the sorted type names present in A or in B (empty when the state is not #comparable)."

	^ self typeComparisonsByName keys sorted asArray
]

{ #category : 'private' }
MMCFileComparison >> typeNamesIn: aCoverage intersecting: anInterval [
	"Answer the type names of the regions of aCoverage that intersect anInterval."

	^ ((aCoverage regions select: [ :each |
			    each interval first <= anInterval last and: [
				    each interval last >= anInterval first ] ]) collect: [ :each |
		   each typeName ]) asSet
]

{ #category : 'divergence zones' }
MMCFileComparison >> zoneAt: aPosition [
	"Answer the divergence zone containing the character at aPosition, nil when there is none."

	^ self divergenceZones
		  detect: [ :each | each includesPosition: aPosition ]
		  ifNone: [ nil ]
]

{ #category : 'divergence zones' }
MMCFileComparison >> zonesInLines: aFirstLine to: aLastLine [
	"Answer the divergence zones that have at least one line between aFirstLine and aLastLine (inclusive), in increasing order."

	^ self divergenceZones select: [ :each |
		  each firstLine <= aLastLine and: [ each lastLine >= aFirstLine ] ]
]

{ #category : 'private' }
MMCFileComparison >> zonesOf: aSet side: aSide coverage: aCoverage [
	"Answer the zones of the raw intervals of aSet, trimmed of leading and trailing blanks (same rule as MMCFileCoverage>>uncoveredRegions); an interval made only of blanks gives no zone. aCoverage is the one of the covering side."

	| aText result start stop |
	aText := coverageA text.
	result := OrderedCollection new.
	aSet intervalsDo: [ :each |
			start := each first.
			stop := each last.
			[ start <= stop and: [ (aText at: start) isSeparator ] ]
				whileTrue: [ start := start + 1 ].
			[ stop >= start and: [ (aText at: stop) isSeparator ] ] whileTrue: [
				stop := stop - 1 ].
			start <= stop ifTrue: [
					result add: (MMCDivergenceZone
							 interval: (start to: stop)
							 side: aSide
							 fileComparison: self
							 typeNames:
							 (self typeNamesIn: aCoverage intersecting: (start to: stop))) ] ].
	^ result
]
