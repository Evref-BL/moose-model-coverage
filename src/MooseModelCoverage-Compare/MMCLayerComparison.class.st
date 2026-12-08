"
Immutable value, SECONDARY: comparison of the region layers (see MMCLayerProfile) of ONE comparable file between the two models, built by MMCFileComparison>>layerComparison. Only positions and numbers are kept: no entity is stored.

IMPORTANT: layers depend on the GRANULARITY of the regions that each importer produces (nesting of types, one region per statement or not...). Comparing depths is therefore STRUCTURAL information about the models, not information about what is covered: two models covering exactly the same characters can have very different depths. Use the coverage comparison (MMCFileComparison) first.

- fineBothSet, fineOnlyASet, fineOnlyBSet: the fine sets (union of the leaf regions) of A and B: A inter B, A minus B, B minus A; the 'significant' versions only keep non blank characters. Sizes: fineBothSize, fineOnlyASize, fineOnlyBSize, fineSizeA, fineSizeB (raw) and significantFine... versions. jaccard (significant, 1.0 when the union is empty) and jaccardRaw compare the fine coverages.
- surfaceA / surfaceB (sum of the depths of the characters), surfaceDelta = surfaceB - surfaceA; meanDepthA/B (surface over text size), meanCoveredDepthA/B (surface over covered size), maxDepthA/B, maxDepthDelta = maxDepthB - maxDepthA. Means are nil when undefined.
"
Class {
	#name : 'MMCLayerComparison',
	#superclass : 'Object',
	#instVars : [
		'fineBothSet',
		'fineOnlyASet',
		'fineOnlyBSet',
		'significantFineBothSet',
		'significantFineOnlyASet',
		'significantFineOnlyBSet',
		'size',
		'coveredSizeA',
		'coveredSizeB',
		'surfaceA',
		'surfaceB',
		'maxDepthA',
		'maxDepthB'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCLayerComparison class >> profileA: aLayerProfileA profileB: aLayerProfileB significantSet: aSignificantSet [
	"Compare two layer profiles of the same text; aSignificantSet is the set of the non blank characters of this text."

	^ self new
		  setProfileA: aLayerProfileA
		  profileB: aLayerProfileB
		  significantSet: aSignificantSet;
		  yourself
]

{ #category : 'accessing' }
MMCLayerComparison >> coveredSizeA [
	"Answer the number of characters covered by at least one region of A."

	^ coveredSizeA
]

{ #category : 'accessing' }
MMCLayerComparison >> coveredSizeB [
	"Answer the number of characters covered by at least one region of B."

	^ coveredSizeB
]

{ #category : 'accessing' }
MMCLayerComparison >> fineBothSet [
	"Answer a copy of the characters of the fine set of both models."

	^ fineBothSet copy
]

{ #category : 'accessing' }
MMCLayerComparison >> fineBothSize [
	"Answer the raw size of fineBothSet."

	^ fineBothSet size
]

{ #category : 'accessing' }
MMCLayerComparison >> fineOnlyASet [
	"Answer a copy of the characters of the fine set of A and not of B."

	^ fineOnlyASet copy
]

{ #category : 'accessing' }
MMCLayerComparison >> fineOnlyASize [
	"Answer the raw size of fineOnlyASet."

	^ fineOnlyASet size
]

{ #category : 'accessing' }
MMCLayerComparison >> fineOnlyBSet [
	"Answer a copy of the characters of the fine set of B and not of A."

	^ fineOnlyBSet copy
]

{ #category : 'accessing' }
MMCLayerComparison >> fineOnlyBSize [
	"Answer the raw size of fineOnlyBSet."

	^ fineOnlyBSet size
]

{ #category : 'accessing' }
MMCLayerComparison >> fineSizeA [
	"Answer the raw size of the fine set of A."

	^ self fineBothSize + self fineOnlyASize
]

{ #category : 'accessing' }
MMCLayerComparison >> fineSizeB [
	"Answer the raw size of the fine set of B."

	^ self fineBothSize + self fineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparison >> jaccard [
	"Answer |fineBoth| / |fineA union fineB| in significant characters, 1.0 when the union is empty."

	^ self
		  jaccardBoth: self significantFineBothSize
		  onlyA: self significantFineOnlyASize
		  onlyB: self significantFineOnlyBSize
]

{ #category : 'private' }
MMCLayerComparison >> jaccardBoth: aBothSize onlyA: anOnlyASize onlyB: anOnlyBSize [

	| union |
	union := aBothSize + anOnlyASize + anOnlyBSize.
	union = 0 ifTrue: [ ^ 1.0 ].
	^ (aBothSize / union) asFloat
]

{ #category : 'accessing' }
MMCLayerComparison >> jaccardRaw [
	"Answer the raw version of jaccard."

	^ self
		  jaccardBoth: self fineBothSize
		  onlyA: self fineOnlyASize
		  onlyB: self fineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparison >> maxDepthA [
	"Answer the greatest depth of a character in A."

	^ maxDepthA
]

{ #category : 'accessing' }
MMCLayerComparison >> maxDepthB [
	"Answer the greatest depth of a character in B."

	^ maxDepthB
]

{ #category : 'accessing' }
MMCLayerComparison >> maxDepthDelta [
	"Answer maxDepthB - maxDepthA."

	^ maxDepthB - maxDepthA
]

{ #category : 'accessing' }
MMCLayerComparison >> meanCoveredDepthA [
	"Answer the surface of A over its covered size, nil when nothing is covered."

	coveredSizeA = 0 ifTrue: [ ^ nil ].
	^ surfaceA / coveredSizeA asFloat
]

{ #category : 'accessing' }
MMCLayerComparison >> meanCoveredDepthB [
	"Answer the surface of B over its covered size, nil when nothing is covered."

	coveredSizeB = 0 ifTrue: [ ^ nil ].
	^ surfaceB / coveredSizeB asFloat
]

{ #category : 'accessing' }
MMCLayerComparison >> meanDepthA [
	"Answer the surface of A over the text size, nil for an empty text."

	size = 0 ifTrue: [ ^ nil ].
	^ surfaceA / size asFloat
]

{ #category : 'accessing' }
MMCLayerComparison >> meanDepthB [
	"Answer the surface of B over the text size, nil for an empty text."

	size = 0 ifTrue: [ ^ nil ].
	^ surfaceB / size asFloat
]

{ #category : 'printing' }
MMCLayerComparison >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPutAll: '(fine jaccard ';
		print: self jaccard;
		nextPut: $)
]

{ #category : 'initialization' }
MMCLayerComparison >> setProfileA: profileA profileB: profileB significantSet: aSignificantSet [

	| fineA fineB |
	fineA := profileA fineSet.
	fineB := profileB fineSet.
	fineBothSet := fineA intersection: fineB.
	fineOnlyASet := fineA difference: fineB.
	fineOnlyBSet := fineB difference: fineA.
	significantFineBothSet := fineBothSet intersection: aSignificantSet.
	significantFineOnlyASet := fineOnlyASet intersection: aSignificantSet.
	significantFineOnlyBSet := fineOnlyBSet intersection: aSignificantSet.
	size := profileA size.
	coveredSizeA := profileA coveredSize.
	coveredSizeB := profileB coveredSize.
	surfaceA := profileA totalSurface.
	surfaceB := profileB totalSurface.
	maxDepthA := profileA maxDepth.
	maxDepthB := profileB maxDepth
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineBothSet [
	"Answer a copy of fineBothSet restricted to non blank characters."

	^ significantFineBothSet copy
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineBothSize [
	"Answer the number of non blank characters of the fine set of both models."

	^ significantFineBothSet size
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineOnlyASet [
	"Answer a copy of fineOnlyASet restricted to non blank characters."

	^ significantFineOnlyASet copy
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineOnlyASize [
	"Answer the number of non blank characters of the fine set of A only."

	^ significantFineOnlyASet size
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineOnlyBSet [
	"Answer a copy of fineOnlyBSet restricted to non blank characters."

	^ significantFineOnlyBSet copy
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineOnlyBSize [
	"Answer the number of non blank characters of the fine set of B only."

	^ significantFineOnlyBSet size
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineSizeA [
	"Answer the number of non blank characters of the fine set of A."

	^ self significantFineBothSize + self significantFineOnlyASize
]

{ #category : 'accessing' }
MMCLayerComparison >> significantFineSizeB [
	"Answer the number of non blank characters of the fine set of B."

	^ self significantFineBothSize + self significantFineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparison >> size [
	"Answer the number of characters of the text."

	^ size
]

{ #category : 'accessing' }
MMCLayerComparison >> surfaceA [
	"Answer the total surface (sum of the depths of the characters) of A."

	^ surfaceA
]

{ #category : 'accessing' }
MMCLayerComparison >> surfaceB [
	"Answer the total surface of B."

	^ surfaceB
]

{ #category : 'accessing' }
MMCLayerComparison >> surfaceDelta [
	"Answer surfaceB - surfaceA."

	^ surfaceB - surfaceA
]
