"
Logic tests (headless) of MMCFlameFrame: accessors, derived sizes and printing.
"
Class {
	#name : 'MMCFlameFrameTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCFlameFrameTest >> sampleFrame [

	^ MMCFlameFrame new
		  column: 2;
		  firstLine: 3;
		  lastLine: 5;
		  entity: #anEntity;
		  region: #aRegion;
		  isLeaf: true;
		  interval: (21 to: 50);
		  depth: 1;
		  yourself
]

{ #category : 'tests' }
MMCFlameFrameTest >> testAccessorsAnswerWhatWasSet [

	| frame |
	frame := self sampleFrame.
	self assert: frame column equals: 2.
	self assert: frame firstLine equals: 3.
	self assert: frame lastLine equals: 5.
	self assert: frame entity equals: #anEntity.
	self assert: frame region equals: #aRegion.
	self assert: frame isLeaf.
	self assert: frame interval equals: (21 to: 50).
	self assert: frame depth equals: 1
]

{ #category : 'tests' }
MMCFlameFrameTest >> testContainsLineIncludesBothEnds [

	| frame |
	frame := self sampleFrame.
	self assert: (frame containsLine: 3).
	self assert: (frame containsLine: 4).
	self assert: (frame containsLine: 5).
	self deny: (frame containsLine: 2).
	self deny: (frame containsLine: 6)
]

{ #category : 'tests' }
MMCFlameFrameTest >> testDefaultsOfAnEmptyFrame [

	| frame |
	frame := MMCFlameFrame new.
	self deny: frame isLeaf.
	self assert: frame characterCount equals: 0.
	self assert: frame entity isNil.
	self assert: frame region isNil
]

{ #category : 'tests' }
MMCFlameFrameTest >> testDerivedSizes [

	| frame |
	frame := self sampleFrame.
	self assert: frame lineCount equals: 3.
	self assert: frame characterCount equals: 30.
	frame lastLine: 3.
	self assert: frame lineCount equals: 1
]

{ #category : 'tests' }
MMCFlameFrameTest >> testIsLeafIsStrictlyBoolean [

	| frame |
	frame := self sampleFrame.
	frame isLeaf: false.
	self deny: frame isLeaf.
	frame isLeaf: nil.
	self deny: frame isLeaf
]

{ #category : 'tests' }
MMCFlameFrameTest >> testPrintOnShowsColumnAndLines [

	self
		assert: self sampleFrame printString
		equals: 'Frame column 2 lines 3..5'
]
