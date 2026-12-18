"
Tests of MMCComparisonVerdict.
"
Class {
	#name : 'MMCComparisonVerdictTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'tests' }
MMCComparisonVerdictTest >> testComparableVerdictConcernsBothSides [

	self assert: MMCComparisonVerdict comparable sides equals: #both
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testComparableVerdictHasAMessage [

	self
		assert: MMCComparisonVerdict comparable message
		equals: 'Comparable'
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testComparableVerdictHasNoDetails [

	self assert: MMCComparisonVerdict comparable details isEmpty
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testComparableVerdictHasNoReason [

	self assert: MMCComparisonVerdict comparable reason isNil
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testComparableVerdictIsComparable [

	self assert: MMCComparisonVerdict comparable isComparable
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testDetailsAnsweredAreACopy [
	"Modifying the answered details does not change the verdict."

	| verdict |
	verdict := MMCComparisonVerdict
		           incomparable: #y
		           message: 'msg'
		           sides: #A
		           details: (Dictionary new
				            at: #k put: 1;
				            yourself).
	verdict details at: #k put: 2.
	self assert: (verdict details at: #k) equals: 1
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testDetailsGivenAreCopied [
	"Modifying the dictionary given to the constructor does not change the verdict."

	| given verdict |
	given := Dictionary new
		         at: #k put: 1;
		         yourself.
	verdict := MMCComparisonVerdict
		           incomparable: #y
		           message: 'msg'
		           sides: #A
		           details: given.
	given at: #k put: 2.
	self assert: (verdict details at: #k) equals: 1
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testIncomparableVerdictIsNotComparable [

	self deny:
		(MMCComparisonVerdict incomparable: #x message: 'm') isComparable
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testIncomparableVerdictKeepsItsMessage [

	self
		assert: (MMCComparisonVerdict incomparable: #x message: 'm') message
		equals: 'm'
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testIncomparableVerdictKeepsItsReason [

	self
		assert: (MMCComparisonVerdict incomparable: #x message: 'm') reason
		equals: #x
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testIncomparableVerdictKeepsItsSideAndDetails [

	| verdict |
	verdict := MMCComparisonVerdict
		           incomparable: #y
		           message: 'msg'
		           sides: #A
		           details: (Dictionary new
				            at: #k put: 1;
				            yourself).
	self assert: verdict sides equals: #A.
	self assert: (verdict details at: #k) equals: 1
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testIncomparableVerdictWithoutDetailsHasEmptyDetails [

	self assert:
		(MMCComparisonVerdict incomparable: #x message: 'm') details isEmpty
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testIncomparableVerdictWithoutSidesConcernsBothSides [

	self
		assert: (MMCComparisonVerdict incomparable: #x message: 'm') sides
		equals: #both
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testPrintStringOfComparableVerdictMentionsComparable [

	self assert:
		(MMCComparisonVerdict comparable printString includesSubstring:
			 'comparable')
]

{ #category : 'tests' }
MMCComparisonVerdictTest >> testPrintStringOfIncomparableVerdictMentionsReasonAndMessage [

	| string |
	string := (MMCComparisonVerdict
		           incomparable: #boom
		           message: 'it broke') printString.
	self assert: (string includesSubstring: '#boom').
	self assert: (string includesSubstring: 'it broke')
]
