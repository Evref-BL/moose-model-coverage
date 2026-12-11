"
Immutable value: a run of consecutive characters of a compared file sharing the same label: #both (covered by the two models), #onlyA, #onlyB or #neither. Positions are 1-based and inclusive, in characters.
"
Class {
	#name : 'MMCComparisonSegment',
	#superclass : 'Object',
	#instVars : [
		'interval',
		'label'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCComparisonSegment class >> interval: anInterval label: aLabel [

	^ self new
		  setInterval: anInterval label: aLabel;
		  yourself
]

{ #category : 'accessing' }
MMCComparisonSegment >> interval [

	^ interval
]

{ #category : 'accessing' }
MMCComparisonSegment >> label [

	^ label
]

{ #category : 'private' }
MMCComparisonSegment >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: interval;
		space;
		print: label;
		nextPut: $)
]

{ #category : 'private' }
MMCComparisonSegment >> setInterval: anInterval label: aLabel [

	interval := anInterval.
	label := aLabel
]

{ #category : 'accessing' }
MMCComparisonSegment >> size [

	^ interval size
]
