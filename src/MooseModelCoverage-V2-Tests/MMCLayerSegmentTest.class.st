"
Logic tests of MMCLayerSegment: accessors, equality (finest region by identity), hash and printString.
"
Class {
	#name : 'MMCLayerSegmentTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerSegmentTest >> regionNamed: aName [

	^ MMCEntityRegion
		  entity: aName
		  anchor: nil
		  interval: (1 to: 2)
		  text: 'xx'
]

{ #category : 'tests' }
MMCLayerSegmentTest >> segmentFrom: first to: last depth: aDepth region: aRegion fine: aBoolean [

	^ MMCLayerSegment
		  interval: (first to: last)
		  depth: aDepth
		  finestRegion: aRegion
		  isFine: aBoolean
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testAccessors [

	| region segment |
	region := self regionNamed: 'A'.
	segment := self
		           segmentFrom: 5
		           to: 9
		           depth: 3
		           region: region
		           fine: true.
	self assert: segment interval equals: (5 to: 9).
	self assert: segment depth equals: 3.
	self assert: segment finestRegion identicalTo: region.
	self assert: segment isFine
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testDifferentDepthIsNotEqual [

	| region |
	region := self regionNamed: 'A'.
	self deny: (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: region
			 fine: true) = (self
			 segmentFrom: 1
			 to: 4
			 depth: 3
			 region: region
			 fine: true)
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testDifferentFinenessIsNotEqual [

	| region |
	region := self regionNamed: 'A'.
	self deny: (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: region
			 fine: true) = (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: region
			 fine: false)
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testDifferentIntervalIsNotEqual [

	| region |
	region := self regionNamed: 'A'.
	self deny: (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: region
			 fine: true) = (self
			 segmentFrom: 1
			 to: 5
			 depth: 2
			 region: region
			 fine: true).
	self deny: (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: region
			 fine: true) = (self
			 segmentFrom: 2
			 to: 4
			 depth: 2
			 region: region
			 fine: true)
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testEqualSegmentsHaveTheSameHash [

	| region a b |
	region := self regionNamed: 'A'.
	a := self
		     segmentFrom: 1
		     to: 4
		     depth: 2
		     region: region
		     fine: false.
	b := self
		     segmentFrom: 1
		     to: 4
		     depth: 2
		     region: region
		     fine: false.
	self assert: a equals: b.
	self assert: a hash equals: b hash
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testFinestRegionIsComparedByIdentity [

	| first second |
	first := self regionNamed: 'A'.
	second := self regionNamed: 'A'.
	self deny: (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: first
			 fine: true) = (self
			 segmentFrom: 1
			 to: 4
			 depth: 2
			 region: second
			 fine: true)
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testNotEqualToAnotherClassOrNil [

	| segment |
	segment := self
		           segmentFrom: 1
		           to: 4
		           depth: 2
		           region: (self regionNamed: 'A')
		           fine: true.
	self deny: segment = (1 to: 4).
	self deny: segment = nil
]

{ #category : 'tests' }
MMCLayerSegmentTest >> testPrintString [

	| region |
	region := self regionNamed: 'A'.
	self
		assert: (self
				 segmentFrom: 1
				 to: 49
				 depth: 1
				 region: region
				 fine: false) printString
		equals: 'MMCLayerSegment(1-49 depth 1)'.
	self
		assert: (self
				 segmentFrom: 50
				 to: 100
				 depth: 2
				 region: region
				 fine: true) printString
		equals: 'MMCLayerSegment(50-100 depth 2 fine)'
]
