"
I am a value: the aggregate of the layer profiles of several files. Sizes and surfaces are summed in characters, so the mean depth and the fine percentage are weighted by the number of characters; the maximum depth is the greatest of the files. Percentages and means are nil when there is no character.
"
Class {
	#name : 'MMCLayerSummary',
	#superclass : 'Object',
	#instVars : [
		'fileCount',
		'size',
		'coveredSize',
		'totalSurface',
		'maxDepth',
		'fineCoveredSize',
		'significantSize',
		'fineSignificantCoveredSize'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLayerSummary class >> fromProfiles: aCollectionOfLayerProfiles [
	"Answer the aggregate of aCollectionOfLayerProfiles."

	| summary |
	summary := self new.
	aCollectionOfLayerProfiles do: [ :each | summary addProfile: each ].
	^ summary
]

{ #category : 'private' }
MMCLayerSummary >> addProfile: aLayerProfile [
	"Add the figures of aLayerProfile to the receiver."

	fileCount := fileCount + 1.
	size := size + aLayerProfile size.
	coveredSize := coveredSize + aLayerProfile coveredSize.
	totalSurface := totalSurface + aLayerProfile totalSurface.
	maxDepth := maxDepth max: aLayerProfile maxDepth.
	fineCoveredSize := fineCoveredSize + aLayerProfile fineCoveredSize.
	significantSize := significantSize
	                   + (aLayerProfile significantSize ifNil: [ 0 ]).
	fineSignificantCoveredSize := fineSignificantCoveredSize
	                              +
	                              (aLayerProfile
		                               fineSignificantCoveredSize ifNil: [
		                               0 ])
]

{ #category : 'accessing' }
MMCLayerSummary >> coveredSize [
	"Answer the total number of characters covered by at least one region."

	^ coveredSize
]

{ #category : 'accessing' }
MMCLayerSummary >> fileCount [
	"Answer the number of aggregated files."

	^ fileCount
]

{ #category : 'accessing' }
MMCLayerSummary >> fineCoveredSize [
	"Answer the total number of characters covered by a leaf region."

	^ fineCoveredSize
]

{ #category : 'metrics' }
MMCLayerSummary >> finePercentage [
	"Answer the fine covered characters as a Float percentage, nil when there is no character."

	size = 0 ifTrue: [ ^ nil ].
	^ fineCoveredSize * 100.0 / size
]

{ #category : 'accessing' }
MMCLayerSummary >> fineSignificantCoveredSize [
	"Answer the total number of non-blank characters covered by a leaf region."

	^ fineSignificantCoveredSize
]

{ #category : 'metrics' }
MMCLayerSummary >> fineSignificantPercentage [
	"Answer the fine covered significant characters as a Float percentage, nil when there is no significant character."

	significantSize = 0 ifTrue: [ ^ nil ].
	^ fineSignificantCoveredSize * 100.0 / significantSize
]

{ #category : 'initialization' }
MMCLayerSummary >> initialize [

	super initialize.
	fileCount := 0.
	size := 0.
	coveredSize := 0.
	totalSurface := 0.
	maxDepth := 0.
	fineCoveredSize := 0.
	significantSize := 0.
	fineSignificantCoveredSize := 0
]

{ #category : 'accessing' }
MMCLayerSummary >> maxDepth [
	"Answer the greatest depth of the files."

	^ maxDepth
]

{ #category : 'metrics' }
MMCLayerSummary >> meanDepth [
	"Answer the total surface over the total number of characters, nil when there is none."

	size = 0 ifTrue: [ ^ nil ].
	^ totalSurface / size asFloat
]

{ #category : 'accessing' }
MMCLayerSummary >> significantSize [
	"Answer the total number of characters that are not blank."

	^ significantSize
]

{ #category : 'accessing' }
MMCLayerSummary >> size [
	"Answer the total number of characters."

	^ size
]

{ #category : 'accessing' }
MMCLayerSummary >> totalSurface [
	"Answer the sum of the surfaces of the files."

	^ totalSurface
]
