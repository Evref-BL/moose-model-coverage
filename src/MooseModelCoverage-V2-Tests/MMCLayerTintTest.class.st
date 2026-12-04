"
Logic tests of MMCLayerTint: accessors and printing.
"
Class {
	#name : 'MMCLayerTintTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerTintTest >> testAccessors [

	| tint |
	tint := MMCLayerTint
		        interval: (3 to: 8)
		        depth: 2
		        isFine: true
		        entity: 'E'.
	self assert: tint interval equals: (3 to: 8).
	self assert: tint depth equals: 2.
	self assert: tint isFine.
	self assert: tint entity equals: 'E'.
	self assert: tint characterCount equals: 6
]

{ #category : 'tests' }
MMCLayerTintTest >> testDepthZeroIsNotCovered [

	| tint |
	tint := MMCLayerTint
		        interval: (1 to: 4)
		        depth: 0
		        isFine: false
		        entity: nil.
	self deny: tint isCovered.
	self deny: tint isFine.
	self assert: tint entity isNil
]

{ #category : 'tests' }
MMCLayerTintTest >> testPositiveDepthIsCovered [

	self assert: (MMCLayerTint
			 interval: (1 to: 1)
			 depth: 1
			 isFine: false
			 entity: nil) isCovered.
	self
		assert: (MMCLayerTint
				 interval: (1 to: 1)
				 depth: 1
				 isFine: false
				 entity: nil) characterCount
		equals: 1
]

{ #category : 'tests' }
MMCLayerTintTest >> testPrintOnFine [

	self
		assert: (MMCLayerTint
				 interval: (3 to: 5)
				 depth: 2
				 isFine: true
				 entity: nil) printString
		equals: 'Tint 3-5 depth 2 fine'
]

{ #category : 'tests' }
MMCLayerTintTest >> testPrintOnNotFine [

	self
		assert: (MMCLayerTint
				 interval: (1 to: 2)
				 depth: 1
				 isFine: false
				 entity: nil) printString
		equals: 'Tint 1-2 depth 1'
]
