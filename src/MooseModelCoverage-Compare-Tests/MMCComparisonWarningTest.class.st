"
Tests of MMCComparisonWarning.
"
Class {
	#name : 'MMCComparisonWarningTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'tests' }
MMCComparisonWarningTest >> testPrintStringMentionsKindSideAndFile [

	| string |
	string := (MMCComparisonWarning
		           kind: #kk
		           side: #B
		           file: 'dir/f.txt'
		           message: 'm') printString.
	self assert: (string includesSubstring: '#kk').
	self assert: (string includesSubstring: '#B').
	self assert: (string includesSubstring: 'dir/f.txt')
]

{ #category : 'tests' }
MMCComparisonWarningTest >> testPrintStringWithoutFileDoesNotFail [

	self assert: (MMCComparisonWarning
			 kind: #kk
			 side: #both
			 file: nil
			 message: 'm') printString notEmpty
]

{ #category : 'tests' }
MMCComparisonWarningTest >> testWarningKeepsItsFile [

	self
		assert: (MMCComparisonWarning
				 kind: #k
				 side: #A
				 file: 'f'
				 message: 'm') file
		equals: 'f'
]

{ #category : 'tests' }
MMCComparisonWarningTest >> testWarningKeepsItsKind [

	self
		assert: (MMCComparisonWarning
				 kind: #k
				 side: #A
				 file: 'f'
				 message: 'm') kind
		equals: #k
]

{ #category : 'tests' }
MMCComparisonWarningTest >> testWarningKeepsItsMessage [

	self
		assert: (MMCComparisonWarning
				 kind: #k
				 side: #A
				 file: 'f'
				 message: 'm') message
		equals: 'm'
]

{ #category : 'tests' }
MMCComparisonWarningTest >> testWarningKeepsItsSide [

	self
		assert: (MMCComparisonWarning
				 kind: #k
				 side: #A
				 file: 'f'
				 message: 'm') side
		equals: #A
]

{ #category : 'tests' }
MMCComparisonWarningTest >> testWarningWithoutFileAnswersNilFile [

	self assert: (MMCComparisonWarning
			 kind: #k
			 side: #both
			 file: nil
			 message: 'm') file isNil
]
