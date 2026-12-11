"
Tests of MMCComparisonSegment.
"
Class {
	#name : 'MMCComparisonSegmentTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'tests' }
MMCComparisonSegmentTest >> testPrintStringMentionsIntervalAndLabel [

	| string |
	string := (MMCComparisonSegment interval: (3 to: 7) label: #onlyB)
		          printString.
	self assert: (string includesSubstring: '#onlyB').
	self assert: (string includesSubstring: '3')
]

{ #category : 'tests' }
MMCComparisonSegmentTest >> testSegmentKeepsItsInterval [

	self
		assert:
		(MMCComparisonSegment interval: (3 to: 7) label: #both) interval
		equals: (3 to: 7)
]

{ #category : 'tests' }
MMCComparisonSegmentTest >> testSegmentKeepsItsLabel [

	self
		assert:
		(MMCComparisonSegment interval: (3 to: 7) label: #onlyA) label
		equals: #onlyA
]

{ #category : 'tests' }
MMCComparisonSegmentTest >> testSizeIsTheNumberOfCharactersOfTheInterval [

	self
		assert: (MMCComparisonSegment interval: (3 to: 7) label: #both) size
		equals: 5
]

{ #category : 'tests' }
MMCComparisonSegmentTest >> testSizeOfASingleCharacterSegmentIsOne [

	self
		assert:
		(MMCComparisonSegment interval: (4 to: 4) label: #neither) size
		equals: 1
]
