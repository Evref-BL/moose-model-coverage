"
Logic tests of MMCLayerTintPlan: exact partition of 1 to: size, gaps of depth 0, merge of identical neighbours, lookups, and a seeded property against MMCLayerProfile.
"
Class {
	#name : 'MMCLayerTintPlanTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCLayerTintPlanTest >> assertExactPartitionOf: aPlan size: aSize [
	"The tints cover 1 to: aSize exactly once, in increasing order, without hole or overlap."

	| next total |
	next := 1.
	total := 0.
	aPlan tints do: [ :each |
			self assert: each interval first equals: next.
			self assert: each interval last >= each interval first.
			next := each interval last + 1.
			total := total + each interval size ].
	self assert: total equals: aSize.
	self assert: next equals: aSize + 1
]

{ #category : 'helpers' }
MMCLayerTintPlanTest >> planOf: aCollection size: anInteger [

	^ MMCLayerTintPlan for:
		  (MMCLayerProfile forRegions: aCollection size: anInteger text: nil)
]

{ #category : 'helpers' }
MMCLayerTintPlanTest >> randomRegionsFrom: aRandom size: aSize [
	"Between 0 and 9 regions, some partly or entirely outside 1 to: aSize; entities are symbols, so that they compare by identity."

	| count |
	count := aRandom nextIntegerBetween: 0 and: 9.
	^ (1 to: count) collect: [ :index |
			  | first |
			  first := aRandom nextIntegerBetween: -4 and: aSize + 6.
			  self
				  regionNamed:
				  (#( #R1 #R2 #R3 ) at: (aRandom nextIntegerBetween: 1 and: 3))
				  from: first
				  to: first + (aRandom nextIntegerBetween: 0 and: 25) ]
]

{ #category : 'helpers' }
MMCLayerTintPlanTest >> regionNamed: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'helpers' }
MMCLayerTintPlanTest >> rowsOf: aPlan [
	"Each tint as { interval. depth. isFine. entity }."

	^ aPlan tints collect: [ :each |
			  {
				  each interval.
				  each depth.
				  each isFine.
				  each entity } ]
]

{ #category : 'helpers' }
MMCLayerTintPlanTest >> syntheticRegions [
	"A 1-10, B 3-5, C 3-5, D 4-12, E 20-30."

	^ {
		  (self regionNamed: #A from: 1 to: 10).
		  (self regionNamed: #B from: 3 to: 5).
		  (self regionNamed: #C from: 3 to: 5).
		  (self regionNamed: #D from: 4 to: 12).
		  (self regionNamed: #E from: 20 to: 30) }
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testDifferentEntitiesAtTheSameDepthAreNotMerged [

	| plan |
	plan := self
		        planOf: {
				        (self regionNamed: 'A' copy from: 1 to: 5).
				        (self regionNamed: 'B' copy from: 6 to: 10) }
		        size: 10.
	self assert: plan tints size equals: 2.
	self assert: plan tints first interval equals: (1 to: 5).
	self assert: plan tints last interval equals: (6 to: 10)
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testFileWithoutRegionIsOneTintOfDepthZero [

	| plan |
	plan := self planOf: #(  ) size: 25.
	self assert: plan tints size equals: 1.
	self assert: plan tints first interval equals: (1 to: 25).
	self assert: plan tints first depth equals: 0.
	self assert: plan tints first entity isNil
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testGapsAreDepthZeroWithoutEntity [

	| plan gaps |
	plan := self planOf: self syntheticRegions size: 40.
	gaps := plan tints reject: [ :each | each isCovered ].
	self
		assert: (gaps collect: [ :each | each interval ]) asArray
		equals: {
				(13 to: 19).
				(31 to: 40) }.
	gaps do: [ :each |
			self assert: each depth equals: 0.
			self deny: each isFine.
			self assert: each entity isNil ]
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testIdenticalNeighboursAreMerged [

	| plan entity |
	"Two adjacent regions of the same entity (identical object) at the same depth give one tint."
	entity := 'A' copy.
	plan := self
		        planOf: {
				        (self regionNamed: entity from: 1 to: 5).
				        (self regionNamed: entity from: 6 to: 10) }
		        size: 10.
	self assert: plan tints size equals: 1.
	self assert: plan tints first interval equals: (1 to: 10).
	self assert: plan tints first entity identicalTo: entity
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testRandomPlansAreExactPartitionsAgreeingWithTheProfile [
	"200 pseudo-random inputs (fixed seed): exact partition of 1 to: size, the depth of the tint at every position is the depth of the profile, and no two neighbours could have been merged."

	| random |
	random := Random seed: 20240611.
	200 timesRepeat: [
			| size regions profile plan |
			size := random nextIntegerBetween: 1 and: 80.
			regions := self randomRegionsFrom: random size: size.
			profile := MMCLayerProfile forRegions: regions size: size text: nil.
			plan := MMCLayerTintPlan for: profile.
			self assertExactPartitionOf: plan size: size.
			1 to: size do: [ :position |
					self
						assert: (plan tintAt: position) depth
						equals: (profile depthAt: position).
					self assert:
						((plan tintAt: position) interval includes: position) ].
			plan tints overlappingPairsDo: [ :a :b |
					self deny: (a depth = b depth and: [
							 a isFine = b isFine and: [ a entity == b entity ] ]) ].
			plan tints do: [ :each |
					each isCovered ifFalse: [
							self assert: each entity isNil.
							self deny: each isFine ] ] ]
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testSyntheticPlanIsAnExactPartition [

	| plan |
	plan := self planOf: self syntheticRegions size: 40.
	self assertExactPartitionOf: plan size: 40.
	self assert: plan size equals: 40
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testSyntheticPlanTints [

	| plan |
	plan := self planOf: self syntheticRegions size: 40.
	self assert: (self rowsOf: plan) equals: {
			{
				(1 to: 2).
				1.
				false.
				#A }.
			{
				(3 to: 3).
				3.
				true.
				#B }.
			{
				(4 to: 5).
				4.
				true.
				#D }.
			{
				(6 to: 10).
				2.
				true.
				#D }.
			{
				(11 to: 12).
				1.
				true.
				#D }.
			{
				(13 to: 19).
				0.
				false.
				nil }.
			{
				(20 to: 30).
				1.
				true.
				#E }.
			{
				(31 to: 40).
				0.
				false.
				nil } }
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testTintAtOutsideTheTextIsNil [

	| plan |
	plan := self planOf: self syntheticRegions size: 40.
	self assert: (plan tintAt: 0) isNil.
	self assert: (plan tintAt: -5) isNil.
	self assert: (plan tintAt: 41) isNil.
	self assert: (plan tintAt: 1000) isNil
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testTintAtTheBounds [

	| plan |
	plan := self planOf: self syntheticRegions size: 40.
	self assert: (plan tintAt: 1) interval equals: (1 to: 2).
	self assert: (plan tintAt: 40) interval equals: (31 to: 40).
	self assert: (plan tintAt: 3) interval equals: (3 to: 3).
	self assert: (plan tintAt: 13) interval equals: (13 to: 19).
	self assert: (plan tintAt: 19) interval equals: (13 to: 19).
	self assert: (plan tintAt: 20) interval equals: (20 to: 30)
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testTintsCoverageDoesNotDependOnRegionsOutsideTheText [

	| plan |
	plan := self
		        planOf: {
				        (self regionNamed: #X from: -10 to: 3).
				        (self regionNamed: #Y from: 18 to: 50) }
		        size: 20.
	self assertExactPartitionOf: plan size: 20.
	self assert: (plan tintAt: 1) depth equals: 1.
	self assert: (plan tintAt: 10) depth equals: 0.
	self assert: (plan tintAt: 20) depth equals: 1
]

{ #category : 'tests' }
MMCLayerTintPlanTest >> testTintsOfAnEntity [

	| plan |
	plan := self planOf: self syntheticRegions size: 40.
	self
		assert:
		((plan tintsOf: #D) collect: [ :each | each interval ]) asArray
		equals: {
				(4 to: 5).
				(6 to: 10).
				(11 to: 12) }.
	self assert: (plan tintsOf: #E) size equals: 1.
	self assert: (plan tintsOf: #A) size equals: 1
]
