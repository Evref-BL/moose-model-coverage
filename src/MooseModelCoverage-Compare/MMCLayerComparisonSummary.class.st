"
Immutable aggregate, SECONDARY, of the MMCLayerComparisons of several comparable files (MMCCoverageComparison>>layerSummary): surfaces, text sizes, covered sizes and fine sizes are summed per side; maxDepth is the greatest of the files.

- meanDepthA/B = total surface over total text size of the aggregated files; meanCoveredDepthA/B = total surface over total covered size (nil when the denominator is 0).
- fineJaccard (significant, 1.0 when the fine union is empty) = sum of |fineBoth| over sum of |fineA union fineB|; fineJaccardRaw is the raw version.
As for MMCLayerComparison, depths depend on the granularity of the regions of each importer: this is structural information, not coverage, and it is SECONDARY.
"
Class {
	#name : 'MMCLayerComparisonSummary',
	#superclass : 'Object',
	#instVars : [
		'fileCount',
		'size',
		'coveredSizeA',
		'coveredSizeB',
		'surfaceA',
		'surfaceB',
		'maxDepthA',
		'maxDepthB',
		'fineSizeA',
		'fineSizeB',
		'fineBothSize',
		'fineOnlyASize',
		'fineOnlyBSize',
		'significantFineSizeA',
		'significantFineSizeB',
		'significantFineBothSize',
		'significantFineOnlyASize',
		'significantFineOnlyBSize'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCLayerComparisonSummary class >> comparisons: aCollectionOfLayerComparisons [
	"Answer the aggregate of the given MMCLayerComparisons."

	^ self new
		  setComparisons: aCollectionOfLayerComparisons;
		  yourself
]

{ #category : 'instance creation' }
MMCLayerComparisonSummary class >> empty [
	"Answer the aggregate of no file (everything 0)."

	^ self comparisons: #(  )
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> coveredSizeA [
	"Answer the total number of characters covered by at least one region of A."

	^ coveredSizeA
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> coveredSizeB [
	"Answer the total number of characters covered by at least one region of B."

	^ coveredSizeB
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fileCount [
	"Answer the number of aggregated (comparable) files."

	^ fileCount
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineBothSize [
	"Answer the summed raw size of the fine sets common to A and B."

	^ fineBothSize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineJaccard [
	"Answer the global fine Jaccard index in significant characters: sum of |fineBoth| over sum of |fineA union fineB|, 1.0 when that union is empty."

	^ self jaccardBoth: significantFineBothSize onlyA: significantFineOnlyASize onlyB: significantFineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineJaccardRaw [
	"Answer the raw version of fineJaccard."

	^ self jaccardBoth: fineBothSize onlyA: fineOnlyASize onlyB: fineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineOnlyASize [
	"Answer the summed raw size of the fine sets of A only."

	^ fineOnlyASize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineOnlyBSize [
	"Answer the summed raw size of the fine sets of B only."

	^ fineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineSizeA [
	"Answer the summed raw size of the fine sets of A."

	^ fineSizeA
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> fineSizeB [
	"Answer the summed raw size of the fine sets of B."

	^ fineSizeB
]

{ #category : 'private' }
MMCLayerComparisonSummary >> jaccardBoth: aBothSize onlyA: anOnlyASize onlyB: anOnlyBSize [

	| union |
	union := aBothSize + anOnlyASize + anOnlyBSize.
	union = 0 ifTrue: [ ^ 1.0 ].
	^ (aBothSize / union) asFloat
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> maxDepthA [
	"Answer the greatest depth of A over the files, 0 without file."

	^ maxDepthA
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> maxDepthB [
	"Answer the greatest depth of B over the files, 0 without file."

	^ maxDepthB
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> maxDepthDelta [
	"Answer maxDepthB - maxDepthA."

	^ maxDepthB - maxDepthA
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> meanCoveredDepthA [
	"Answer surfaceA over coveredSizeA, nil when nothing is covered."

	coveredSizeA = 0 ifTrue: [ ^ nil ].
	^ surfaceA / coveredSizeA asFloat
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> meanCoveredDepthB [
	"Answer surfaceB over coveredSizeB, nil when nothing is covered."

	coveredSizeB = 0 ifTrue: [ ^ nil ].
	^ surfaceB / coveredSizeB asFloat
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> meanDepthA [
	"Answer surfaceA over size, nil when size is 0."

	size = 0 ifTrue: [ ^ nil ].
	^ surfaceA / size asFloat
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> meanDepthB [
	"Answer surfaceB over size, nil when size is 0."

	size = 0 ifTrue: [ ^ nil ].
	^ surfaceB / size asFloat
]

{ #category : 'printing' }
MMCLayerComparisonSummary >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: fileCount;
		nextPutAll: ' files, fine jaccard ';
		print: self fineJaccard;
		nextPut: $)
]

{ #category : 'initialization' }
MMCLayerComparisonSummary >> setComparisons: aCollection [

	fileCount := aCollection size.
	size := aCollection inject: 0 into: [ :sum :each | sum + each size ].
	coveredSizeA := aCollection
		                inject: 0
		                into: [ :sum :each | sum + each coveredSizeA ].
	coveredSizeB := aCollection
		                inject: 0
		                into: [ :sum :each | sum + each coveredSizeB ].
	surfaceA := aCollection
		            inject: 0
		            into: [ :sum :each | sum + each surfaceA ].
	surfaceB := aCollection
		            inject: 0
		            into: [ :sum :each | sum + each surfaceB ].
	maxDepthA := aCollection
		             inject: 0
		             into: [ :max :each | max max: each maxDepthA ].
	maxDepthB := aCollection
		             inject: 0
		             into: [ :max :each | max max: each maxDepthB ].
	fineSizeA := aCollection
		             inject: 0
		             into: [ :sum :each | sum + each fineSizeA ].
	fineSizeB := aCollection
		             inject: 0
		             into: [ :sum :each | sum + each fineSizeB ].
	fineBothSize := aCollection
		                inject: 0
		                into: [ :sum :each | sum + each fineBothSize ].
	fineOnlyASize := aCollection
		                 inject: 0
		                 into: [ :sum :each | sum + each fineOnlyASize ].
	fineOnlyBSize := aCollection
		                 inject: 0
		                 into: [ :sum :each | sum + each fineOnlyBSize ].
	significantFineSizeA := aCollection
		                        inject: 0
		                        into: [ :sum :each |
		                        sum + each significantFineSizeA ].
	significantFineSizeB := aCollection
		                        inject: 0
		                        into: [ :sum :each |
		                        sum + each significantFineSizeB ].
	significantFineBothSize := aCollection
		                           inject: 0
		                           into: [ :sum :each |
		                           sum + each significantFineBothSize ].
	significantFineOnlyASize := aCollection
		                            inject: 0
		                            into: [ :sum :each |
		                            sum + each significantFineOnlyASize ].
	significantFineOnlyBSize := aCollection
		                            inject: 0
		                            into: [ :sum :each |
		                            sum + each significantFineOnlyBSize ]
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> significantFineBothSize [
	"Answer the summed non blank size of the fine sets common to A and B."

	^ significantFineBothSize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> significantFineOnlyASize [
	"Answer the summed non blank size of the fine sets of A only."

	^ significantFineOnlyASize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> significantFineOnlyBSize [
	"Answer the summed non blank size of the fine sets of B only."

	^ significantFineOnlyBSize
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> significantFineSizeA [
	"Answer the summed non blank size of the fine sets of A."

	^ significantFineSizeA
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> significantFineSizeB [
	"Answer the summed non blank size of the fine sets of B."

	^ significantFineSizeB
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> size [
	"Answer the total number of characters of the aggregated texts."

	^ size
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> surfaceA [
	"Answer the sum of the surfaces (sum of depths) of A."

	^ surfaceA
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> surfaceB [
	"Answer the sum of the surfaces of B."

	^ surfaceB
]

{ #category : 'accessing' }
MMCLayerComparisonSummary >> surfaceDelta [
	"Answer surfaceB - surfaceA."

	^ surfaceB - surfaceA
]
