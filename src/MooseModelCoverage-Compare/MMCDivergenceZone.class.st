"
Immutable value: a zone of divergence of a compared file, that is a run of characters covered by only ONE of the two models (side #onlyA or #onlyB). Positions are 1-based and inclusive, in characters.

A zone is a raw interval of MMCFileComparison>>onlyASet or onlyBSet from which the leading and trailing blanks are trimmed (like MMCUncoveredRegion); the intervals made only of blanks are discarded. A zone therefore always starts and ends on a significant character, and the sum of the zone sizes never exceeds the raw divergence size of the file.

- interval / side / isOnlyA / isOnlyB: where the zone is and which model covers it.
- size: number of raw characters; significantSize: number of non blank characters; text: the characters of the zone read from the text of the file coverage (no additional read).
- firstLine / lastLine / lineCount: lines of the file (see MMCFileCoverage>>lineOf:).
- typeNames: informative, the sorted type names (see MMCTypeName, no duplicate) of the entity regions of the COVERING side that intersect the zone.
- fileComparison: back reference to the MMCFileComparison that built the zone (like MMCUncoveredRegion keeps its file coverage). Only positions, side and type names are stored: no model entity is kept.
"
Class {
	#name : 'MMCDivergenceZone',
	#superclass : 'Object',
	#instVars : [
		'interval',
		'side',
		'fileComparison',
		'typeNames'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCDivergenceZone class >> interval: anInterval side: aSide fileComparison: aFileComparison typeNames: aCollectionOfTypeNames [
	"Answer a zone of the given side (#onlyA or #onlyB) of aFileComparison; the type names are the covering types, copied sorted without duplicate."

	^ self new
		  setInterval: anInterval
		  side: aSide
		  fileComparison: aFileComparison
		  typeNames: aCollectionOfTypeNames;
		  yourself
]

{ #category : 'comparing' }
MMCDivergenceZone >> = other [

	^ self == other or: [
			  other class == self class and: [
					  interval = other interval and: [
						  side = other side and: [
							  self relativeName = other relativeName ] ] ] ]
]

{ #category : 'accessing' }
MMCDivergenceZone >> fileComparison [
	"Answer the MMCFileComparison the zone belongs to."

	^ fileComparison
]

{ #category : 'accessing' }
MMCDivergenceZone >> firstLine [
	"Answer the line of the first character."

	^ fileComparison coverageA lineOf: interval first
]

{ #category : 'comparing' }
MMCDivergenceZone >> hash [

	^ (interval hash bitXor: side hash) bitXor: self relativeName hash
]

{ #category : 'testing' }
MMCDivergenceZone >> includesPosition: aPosition [
	"Answer whether the character at aPosition belongs to the zone."

	^ aPosition isInteger and: [
		  aPosition between: interval first and: interval last ]
]

{ #category : 'accessing' }
MMCDivergenceZone >> interval [
	"Answer the 1-based inclusive interval of characters, trimmed of leading and trailing blanks."

	^ interval
]

{ #category : 'testing' }
MMCDivergenceZone >> isOnlyA [
	"Answer whether only the model A covers the zone."

	^ side = #onlyA
]

{ #category : 'testing' }
MMCDivergenceZone >> isOnlyB [
	"Answer whether only the model B covers the zone."

	^ side = #onlyB
]

{ #category : 'accessing' }
MMCDivergenceZone >> lastLine [
	"Answer the line of the last character."

	^ fileComparison coverageA lineOf: interval last
]

{ #category : 'accessing' }
MMCDivergenceZone >> lineCount [
	"Answer the number of lines the zone spans."

	^ self lastLine - self firstLine + 1
]

{ #category : 'printing' }
MMCDivergenceZone >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: side;
		space;
		print: interval first;
		nextPut: $-;
		print: interval last;
		nextPut: $)
]

{ #category : 'accessing' }
MMCDivergenceZone >> relativeName [
	"Answer the relative name of the file of the zone."

	^ fileComparison relativeName
]

{ #category : 'initialization' }
MMCDivergenceZone >> setInterval: anInterval side: aSide fileComparison: aFileComparison typeNames: aCollection [

	interval := anInterval first to: anInterval last.
	side := aSide.
	fileComparison := aFileComparison.
	typeNames := aCollection asSet sorted asArray
]

{ #category : 'accessing' }
MMCDivergenceZone >> side [
	"Answer #onlyA (covered by the model A only) or #onlyB."

	^ side
]

{ #category : 'accessing' }
MMCDivergenceZone >> significantSize [
	"Answer the number of characters of the zone that are not blanks."

	^ self text count: [ :each | each isSeparator not ]
]

{ #category : 'accessing' }
MMCDivergenceZone >> size [
	"Answer the number of raw characters of the zone."

	^ interval size
]

{ #category : 'accessing' }
MMCDivergenceZone >> text [
	"Answer the characters of the zone, read from the text of the file coverage."

	^ fileComparison coverageA text
		  copyFrom: interval first
		  to: interval last
]

{ #category : 'accessing' }
MMCDivergenceZone >> typeNames [
	"Answer the sorted type names, without duplicate, of the entity regions of the covering side that intersect the zone (informative). A copy."

	^ typeNames copy
]
