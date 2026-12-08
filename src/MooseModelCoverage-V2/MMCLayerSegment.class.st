"
I am a value: a run of contiguous characters sharing the same layer depth (the number of entity regions covering each of them). I know the finest region of the run (the active region that starts last, then the shortest) and whether at least one leaf region (a region containing no smaller region) is active on it.
"
Class {
	#name : 'MMCLayerSegment',
	#superclass : 'Object',
	#instVars : [
		'interval',
		'depth',
		'finestRegion',
		'isFine'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLayerSegment class >> interval: anInterval depth: anInteger finestRegion: aRegion isFine: aBoolean [

	^ self new
		  setInterval: anInterval
		  depth: anInteger
		  finestRegion: aRegion
		  isFine: aBoolean;
		  yourself
]

{ #category : 'comparing' }
MMCLayerSegment >> = anObject [

	^ self class = anObject class and: [
			  interval = anObject interval and: [
					  depth = anObject depth and: [
						  isFine = anObject isFine and: [
							  finestRegion == anObject finestRegion ] ] ] ]
]

{ #category : 'accessing' }
MMCLayerSegment >> depth [
	"Answer the number of regions covering each character of the segment."

	^ depth
]

{ #category : 'accessing' }
MMCLayerSegment >> finestRegion [
	"Answer the active region that starts last, then the shortest, then the smallest printString."

	^ finestRegion
]

{ #category : 'comparing' }
MMCLayerSegment >> hash [

	^ (interval first hash bitXor: interval last hash) bitXor: depth hash
]

{ #category : 'accessing' }
MMCLayerSegment >> interval [
	"Answer the characters of the segment, a 1-based inclusive interval."

	^ interval
]

{ #category : 'testing' }
MMCLayerSegment >> isFine [
	"Answer whether at least one leaf region is active on the segment."

	^ isFine
]

{ #category : 'printing' }
MMCLayerSegment >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: interval first;
		nextPut: $-;
		print: interval last;
		nextPutAll: ' depth ';
		print: depth;
		nextPutAll: (isFine
				 ifTrue: [ ' fine)' ]
				 ifFalse: [ ')' ])
]

{ #category : 'private' }
MMCLayerSegment >> setInterval: anInterval depth: anInteger finestRegion: aRegion isFine: aBoolean [

	interval := anInterval.
	depth := anInteger.
	finestRegion := aRegion.
	isFine := aBoolean
]
