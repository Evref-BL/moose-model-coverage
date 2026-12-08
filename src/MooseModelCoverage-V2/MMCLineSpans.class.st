"
Pure mapping between character positions (1-based) and line indices (1-based) of a text laid out in lines: firstPositions holds, in increasing order, the position of the first character of each line (wrapped lines included). Used to align the bars of the layers gutter with the real lines of the text widget, whatever the font.
"
Class {
	#name : 'MMCLineSpans',
	#superclass : 'Object',
	#instVars : [
		'firstPositions',
		'size'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLineSpans class >> firstPositions: anArray size: anInteger [
	"anArray: increasing positions of the first character of each line; anInteger: number of characters of the text."

	^ self new setFirstPositions: anArray size: anInteger
]

{ #category : 'accessing' }
MMCLineSpans >> lineCount [

	^ firstPositions size
]

{ #category : 'accessing' }
MMCLineSpans >> lineOfPosition: aPosition [
	"Answer the index of the line holding aPosition (binary search); positions before the first line give 1, after the end the last line. 0 without line."

	| low high middle |
	firstPositions isEmpty ifTrue: [ ^ 0 ].
	low := 1.
	high := firstPositions size.
	[ low < high ] whileTrue: [
			middle := low + high + 1 // 2.
			(firstPositions at: middle) <= aPosition
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ low
]

{ #category : 'accessing' }
MMCLineSpans >> lineRangeOfInterval: anInterval [
	"Answer the interval of the indices of the lines touched by the (inclusive) character interval anInterval, or nil without line."

	| first last |
	firstPositions isEmpty ifTrue: [ ^ nil ].
	first := self lineOfPosition: anInterval first.
	last := (self lineOfPosition: anInterval last) max: first.
	^ first to: last
]

{ #category : 'accessing' }
MMCLineSpans >> setFirstPositions: anArray size: anInteger [

	firstPositions := anArray.
	size := anInteger
]

{ #category : 'accessing' }
MMCLineSpans >> size [

	^ size
]
