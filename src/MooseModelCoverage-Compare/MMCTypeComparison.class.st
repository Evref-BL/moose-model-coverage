"
Immutable value: how the coverage of ONE entity type (a type name without prefix, see MMCTypeName: Class, Method, Invocation...) compares between the two models A and B, for a file (MMCFileComparison>>typeComparisons) or summed over several comparable files (MMCCoverageComparison>>typeComparisons, MMCTypeComparison class>>sum: and +). Only counts and sizes are kept: no entity is stored.

- regionCountA / regionCountB: number of regions of this type on each side; isOnlyInA / isOnlyInB: the type has regions on one side only.
- coveredSizeA / coveredSizeB: characters covered by the regions of this type (union of their intervals, clamped to the text); bothSize: characters covered by this type on BOTH sides.
- onlyASize / onlyBSize: characters of the file onlyASet (resp. onlyBSet) covered by a region of this type of the covering side. divergenceSize = onlyASize + onlyBSize is the divergence ATTRIBUTED to this type.
- Every size has a 'significant' version that ignores blanks (significantCoveredSizeA, significantOnlyASize, significantBothSize, significantDivergenceSize...). The bare name is RAW, like in MMCFileComparison.
- share = significantDivergenceSize over the total significant divergence of the same file(s), as a Float in 0..1, nil when that divergence is 0; shareRaw is the raw version. A character can be covered by SEVERAL nested types (a Method inside a Class), so it is attributed to each of them: the shares of the different types may sum to MORE than 1.
"
Class {
	#name : 'MMCTypeComparison',
	#superclass : 'Object',
	#instVars : [
		'typeName',
		'regionCountA',
		'regionCountB',
		'coveredSizeA',
		'coveredSizeB',
		'significantCoveredSizeA',
		'significantCoveredSizeB',
		'onlyASize',
		'onlyBSize',
		'significantOnlyASize',
		'significantOnlyBSize',
		'bothSize',
		'significantBothSize',
		'totalDivergenceSize',
		'totalSignificantDivergenceSize'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCTypeComparison class >> empty: aTypeName [
	"Answer a comparison of aTypeName where everything is 0 (neutral element of +)."

	^ self new
		  setEmpty: aTypeName;
		  yourself
]

{ #category : 'instance creation' }
MMCTypeComparison class >> sum: aCollectionOfTypeComparisons [
	"Answer the comparison whose counts and sizes are the sums of the given comparisons, all of the SAME type name (the totals used by share are summed too). Nil when the collection is empty."

	aCollectionOfTypeComparisons isEmpty ifTrue: [ ^ nil ].
	^ aCollectionOfTypeComparisons
		  inject: (self empty: aCollectionOfTypeComparisons first typeName)
		  into: [ :sum :each | sum + each ]
]

{ #category : 'instance creation' }
MMCTypeComparison class >> typeName: aTypeName intervalsA: aCollectionOfIntervalsA intervalsB: aCollectionOfIntervalsB in: aFileComparison [
	"Answer the comparison of the type aTypeName in aFileComparison, from the intervals of the regions of this type on each side (the regions are not kept)."

	^ self new
		  setTypeName: aTypeName
		  intervalsA: aCollectionOfIntervalsA
		  intervalsB: aCollectionOfIntervalsB
		  in: aFileComparison;
		  yourself
]

{ #category : 'arithmetic' }
MMCTypeComparison >> + anotherTypeComparison [
	"Answer a new comparison, of the same type name, whose counts and sizes (and the totals used by share) are the sums of the receiver's and of the other one's. Meant to aggregate the same type over several files."

	typeName = anotherTypeComparison typeName ifFalse: [
		^ self error: 'Cannot add comparisons of different types' ].
	^ self copy
		  addValuesOf: anotherTypeComparison;
		  yourself
]

{ #category : 'private' }
MMCTypeComparison >> addValuesOf: other [
	"Add the values of other to the receiver (only used on a fresh copy by +)."

	regionCountA := regionCountA + other regionCountA.
	regionCountB := regionCountB + other regionCountB.
	coveredSizeA := coveredSizeA + other coveredSizeA.
	coveredSizeB := coveredSizeB + other coveredSizeB.
	significantCoveredSizeA := significantCoveredSizeA
	                           + other significantCoveredSizeA.
	significantCoveredSizeB := significantCoveredSizeB
	                           + other significantCoveredSizeB.
	onlyASize := onlyASize + other onlyASize.
	onlyBSize := onlyBSize + other onlyBSize.
	significantOnlyASize := significantOnlyASize
	                        + other significantOnlyASize.
	significantOnlyBSize := significantOnlyBSize
	                        + other significantOnlyBSize.
	bothSize := bothSize + other bothSize.
	significantBothSize := significantBothSize
	                       + other significantBothSize.
	totalDivergenceSize := totalDivergenceSize
	                       + other totalDivergenceSize.
	totalSignificantDivergenceSize := totalSignificantDivergenceSize
	                                  +
	                                  other
		                                  totalSignificantDivergenceSize
]

{ #category : 'accessing' }
MMCTypeComparison >> bothSize [
	"Answer the raw characters covered by this type on both sides."

	^ bothSize
]

{ #category : 'accessing' }
MMCTypeComparison >> coveredSizeA [
	"Answer the raw characters covered by the regions of this type in A."

	^ coveredSizeA
]

{ #category : 'accessing' }
MMCTypeComparison >> coveredSizeB [
	"Answer the raw characters covered by the regions of this type in B."

	^ coveredSizeB
]

{ #category : 'accessing' }
MMCTypeComparison >> divergenceSize [
	"Answer the raw divergence attributed to this type: onlyASize + onlyBSize."

	^ onlyASize + onlyBSize
]

{ #category : 'testing' }
MMCTypeComparison >> isOnlyInA [
	"Answer whether the type has regions in A and none in B."

	^ regionCountA > 0 and: [ regionCountB = 0 ]
]

{ #category : 'testing' }
MMCTypeComparison >> isOnlyInB [
	"Answer whether the type has regions in B and none in A."

	^ regionCountB > 0 and: [ regionCountA = 0 ]
]

{ #category : 'accessing' }
MMCTypeComparison >> onlyASize [
	"Answer the raw characters covered by A only and by a region of this type of A."

	^ onlyASize
]

{ #category : 'accessing' }
MMCTypeComparison >> onlyBSize [
	"Answer the raw characters covered by B only and by a region of this type of B."

	^ onlyBSize
]

{ #category : 'printing' }
MMCTypeComparison >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: typeName;
		space;
		print: regionCountA;
		nextPutAll: '/';
		print: regionCountB;
		nextPutAll: ' div ';
		print: self significantDivergenceSize;
		nextPut: $)
]

{ #category : 'accessing' }
MMCTypeComparison >> regionCountA [
	"Answer the number of regions of this type in the model A."

	^ regionCountA
]

{ #category : 'accessing' }
MMCTypeComparison >> regionCountB [
	"Answer the number of regions of this type in the model B."

	^ regionCountB
]

{ #category : 'initialization' }
MMCTypeComparison >> setEmpty: aTypeName [

	typeName := aTypeName.
	regionCountA := regionCountB := 0.
	coveredSizeA := coveredSizeB := 0.
	significantCoveredSizeA := significantCoveredSizeB := 0.
	onlyASize := onlyBSize := 0.
	significantOnlyASize := significantOnlyBSize := 0.
	bothSize := significantBothSize := 0.
	totalDivergenceSize := totalSignificantDivergenceSize := 0
]

{ #category : 'initialization' }
MMCTypeComparison >> setTypeName: aTypeName intervalsA: intervalsA intervalsB: intervalsB in: aFileComparison [

	| whole significant unionA unionB |
	self setEmpty: aTypeName.
	whole := 1 to: aFileComparison size.
	significant := aFileComparison coverageA significantSet.
	unionA := (MMCIntervalSet withAll: intervalsA) clampedTo: whole.
	unionB := (MMCIntervalSet withAll: intervalsB) clampedTo: whole.
	regionCountA := intervalsA size.
	regionCountB := intervalsB size.
	coveredSizeA := unionA size.
	coveredSizeB := unionB size.
	significantCoveredSizeA := (unionA intersection: significant) size.
	significantCoveredSizeB := (unionB intersection: significant) size.
	onlyASize := (unionA intersection: aFileComparison onlyASet) size.
	onlyBSize := (unionB intersection: aFileComparison onlyBSet) size.
	significantOnlyASize := (unionA intersection:
		                         aFileComparison significantOnlyASet) size.
	significantOnlyBSize := (unionB intersection:
		                         aFileComparison significantOnlyBSet) size.
	bothSize := (unionA intersection: unionB) size.
	significantBothSize := ((unionA intersection: unionB) intersection:
		                        significant) size.
	totalDivergenceSize := aFileComparison divergenceSize.
	totalSignificantDivergenceSize := aFileComparison
		                                  significantDivergenceSize
]

{ #category : 'accessing' }
MMCTypeComparison >> share [
	"Answer significantDivergenceSize over the total significant divergence, as a Float, nil when that total is 0. A character covered by several nested types counts for each of them: the shares of all the types can sum to more than 1."

	totalSignificantDivergenceSize = 0 ifTrue: [ ^ nil ].
	^ (self significantDivergenceSize / totalSignificantDivergenceSize)
		  asFloat
]

{ #category : 'accessing' }
MMCTypeComparison >> shareRaw [
	"Answer divergenceSize over the total raw divergence, as a Float, nil when that total is 0 (see share for the overlap of nested types)."

	totalDivergenceSize = 0 ifTrue: [ ^ nil ].
	^ (self divergenceSize / totalDivergenceSize) asFloat
]

{ #category : 'accessing' }
MMCTypeComparison >> significantBothSize [
	"Answer the non blank characters covered by this type on both sides."

	^ significantBothSize
]

{ #category : 'accessing' }
MMCTypeComparison >> significantCoveredSizeA [
	"Answer the non blank characters covered by the regions of this type in A."

	^ significantCoveredSizeA
]

{ #category : 'accessing' }
MMCTypeComparison >> significantCoveredSizeB [
	"Answer the non blank characters covered by the regions of this type in B."

	^ significantCoveredSizeB
]

{ #category : 'accessing' }
MMCTypeComparison >> significantDivergenceSize [
	"Answer the significant divergence attributed to this type."

	^ significantOnlyASize + significantOnlyBSize
]

{ #category : 'accessing' }
MMCTypeComparison >> significantOnlyASize [
	"Answer the non blank characters of onlyASize."

	^ significantOnlyASize
]

{ #category : 'accessing' }
MMCTypeComparison >> significantOnlyBSize [
	"Answer the non blank characters of onlyBSize."

	^ significantOnlyBSize
]

{ #category : 'testing' }
MMCTypeComparison >> sortsBefore: anotherTypeComparison [
	"Answer whether the receiver comes before the other one in the standard order: decreasing significantDivergenceSize, then increasing type name."

	^ self significantDivergenceSize
	  ~= anotherTypeComparison significantDivergenceSize
		  ifTrue: [
				  self significantDivergenceSize
				  > anotherTypeComparison significantDivergenceSize ]
		  ifFalse: [ typeName <= anotherTypeComparison typeName ]
]

{ #category : 'accessing' }
MMCTypeComparison >> totalDivergenceSize [
	"Answer the raw divergence of the whole file(s) the share is measured against."

	^ totalDivergenceSize
]

{ #category : 'accessing' }
MMCTypeComparison >> totalSignificantDivergenceSize [
	"Answer the significant divergence of the whole file(s) the share is measured against."

	^ totalSignificantDivergenceSize
]

{ #category : 'accessing' }
MMCTypeComparison >> typeName [
	"Answer the type name, without prefix (see MMCTypeName)."

	^ typeName
]
