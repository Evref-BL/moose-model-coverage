"
Logic tests (no window, no World) of MMCLineSpans: the line of a character position and the lines touched by an interval.
"
Class {
	#name : 'MMCLineSpansTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCLineSpansTest >> spans [
	"Text 'ab LF cd LF LF ef': lines 1-3, 4-6, 7-7 (empty line), 8-9."

	^ MMCLineSpans firstPositions: #( 1 4 7 8 ) size: 9
]

{ #category : 'tests' }
MMCLineSpansTest >> testEmptyLineHoldsOnlyItsLineBreak [

	self assert: (self spans lineOfPosition: 7) equals: 3.
	self
		assert: (self spans lineRangeOfInterval: (7 to: 7))
		equals: (3 to: 3)
]

{ #category : 'tests' }
MMCLineSpansTest >> testEmptyListHasNoLine [

	| spans |
	spans := MMCLineSpans firstPositions: #(  ) size: 0.
	self assert: spans lineCount equals: 0.
	self assert: (spans lineOfPosition: 1) equals: 0.
	self assert: (spans lineOfPosition: 0) equals: 0.
	self assert: (spans lineRangeOfInterval: (1 to: 5)) isNil
]

{ #category : 'tests' }
MMCLineSpansTest >> testFirstCharacterOfEachLine [

	self assert: (self spans lineOfPosition: 4) equals: 2.
	self assert: (self spans lineOfPosition: 7) equals: 3.
	self assert: (self spans lineOfPosition: 8) equals: 4
]

{ #category : 'tests' }
MMCLineSpansTest >> testLastCharacterOfEachLine [

	self assert: (self spans lineOfPosition: 6) equals: 2.
	self assert: (self spans lineOfPosition: 7) equals: 3.
	self assert: (self spans lineOfPosition: 9) equals: 4
]

{ #category : 'tests' }
MMCLineSpansTest >> testLineCount [

	self assert: self spans lineCount equals: 4.
	self assert: self spans size equals: 9
]

{ #category : 'tests' }
MMCLineSpansTest >> testLineOfPositionAgreesWithALinearScan [

	| positions spans |
	positions := #( 1 2 10 11 30 ).
	spans := MMCLineSpans firstPositions: positions size: 40.
	0 to: 45 do: [ :position |
			self
				assert: (spans lineOfPosition: position)
				equals: (1 max: (positions count: [ :each | each <= position ])) ]
]

{ #category : 'tests' }
MMCLineSpansTest >> testLineRangeOfAnEmptyIntervalIsNeverReversed [

	| range |
	range := self spans lineRangeOfInterval: (5 to: 4).
	self assert: range first <= range last
]

{ #category : 'tests' }
MMCLineSpansTest >> testLineRangeOfAnIntervalInOneLine [

	self
		assert: (self spans lineRangeOfInterval: (4 to: 6))
		equals: (2 to: 2).
	self
		assert: (self spans lineRangeOfInterval: (5 to: 5))
		equals: (2 to: 2)
]

{ #category : 'tests' }
MMCLineSpansTest >> testLineRangeOfAnIntervalOnSeveralLines [

	self
		assert: (self spans lineRangeOfInterval: (2 to: 5))
		equals: (1 to: 2).
	self
		assert: (self spans lineRangeOfInterval: (1 to: 9))
		equals: (1 to: 4).
	self
		assert: (self spans lineRangeOfInterval: (6 to: 8))
		equals: (2 to: 4)
]

{ #category : 'tests' }
MMCLineSpansTest >> testLineRangeOfAnIntervalOutsideTheText [

	self
		assert: (self spans lineRangeOfInterval: (-3 to: 2))
		equals: (1 to: 1).
	self
		assert: (self spans lineRangeOfInterval: (8 to: 50))
		equals: (4 to: 4).
	self
		assert: (self spans lineRangeOfInterval: (20 to: 30))
		equals: (4 to: 4)
]

{ #category : 'tests' }
MMCLineSpansTest >> testPositionAfterTheEndIsTheLastLine [

	self assert: (self spans lineOfPosition: 10) equals: 4.
	self assert: (self spans lineOfPosition: 1000) equals: 4
]

{ #category : 'tests' }
MMCLineSpansTest >> testPositionBeforeTheFirstLineIsTheFirstLine [

	self assert: (self spans lineOfPosition: 0) equals: 1.
	self assert: (self spans lineOfPosition: -10) equals: 1
]

{ #category : 'tests' }
MMCLineSpansTest >> testPositionsOfTheFirstLine [

	self assert: (self spans lineOfPosition: 1) equals: 1.
	self assert: (self spans lineOfPosition: 3) equals: 1
]

{ #category : 'tests' }
MMCLineSpansTest >> testTextWithoutLineBreakIsOneLine [

	| spans |
	spans := MMCLineSpans firstPositions: #( 1 ) size: 20.
	self assert: spans lineCount equals: 1.
	self assert: (spans lineOfPosition: 1) equals: 1.
	self assert: (spans lineOfPosition: 20) equals: 1.
	self assert: (spans lineOfPosition: 99) equals: 1.
	self
		assert: (spans lineRangeOfInterval: (3 to: 12))
		equals: (1 to: 1)
]
