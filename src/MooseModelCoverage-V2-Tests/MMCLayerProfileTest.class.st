"
Logic tests of MMCLayerProfile built with forRegions:size:text: (no file, no window): depths, segments and their merging, finest region, leaves, clamp, bounds, empty text, significant figures, band rows, and 200 pseudo-random region sets compared with the naive computation.
"
Class {
	#name : 'MMCLayerProfileTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerProfileTest >> naiveDepthAt: aPosition regions: aCollection size: aSize [

	^ aCollection count: [ :each |
			  (each interval first max: 1) <= aPosition and: [
				  aPosition <= (each interval last min: aSize) ] ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> naiveFinestAt: aPosition regions: aCollection size: aSize [
	"The active region that starts last, then the shortest, then the smallest entity printString, then the first in the collection."

	| best |
	best := nil.
	aCollection do: [ :each |
			| first last |
			first := each interval first max: 1.
			last := each interval last min: aSize.
			(first <= aPosition and: [ aPosition <= last ]) ifTrue: [
					(best isNil or: [
							 | bFirst bLast |
							 bFirst := best interval first max: 1.
							 bLast := best interval last min: aSize.
							 first > bFirst or: [
									 first = bFirst and: [
											 last < bLast or: [
												 last = bLast and: [
													 each entity printString < best entity printString ] ] ] ] ])
						ifTrue: [ best := each ] ] ].
	^ best
]

{ #category : 'tests' }
MMCLayerProfileTest >> naiveLeavesOf: aCollection size: aSize [
	"The regions that cover a character once clamped and contain no other region of a different clamped interval."

	| clamped |
	clamped := aCollection select: [ :each |
		           (each interval first max: 1)
		           <= (each interval last min: aSize) ].
	^ clamped select: [ :r |
			  | rFirst rLast |
			  rFirst := r interval first max: 1.
			  rLast := r interval last min: aSize.
			  (clamped anySatisfy: [ :s |
					   | sFirst sLast |
					   sFirst := s interval first max: 1.
					   sLast := s interval last min: aSize.
					   s ~~ r and: [
							   sFirst >= rFirst and: [
								   sLast <= rLast and: [
									   sFirst ~= rFirst or: [ sLast ~= rLast ] ] ] ] ]) not ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> namesOf: aCollectionOfRegions [

	^ (aCollectionOfRegions collect: [ :each | each entity ]) asArray
		  sort
]

{ #category : 'tests' }
MMCLayerProfileTest >> profileOf: aCollection size: anInteger [

	^ MMCLayerProfile forRegions: aCollection size: anInteger text: nil
]

{ #category : 'tests' }
MMCLayerProfileTest >> randomRegionsFrom: aRandom size: aSize [
	"Between 0 and 9 regions, some partly or entirely outside 1 to: aSize."

	| count |
	count := aRandom nextIntegerBetween: 0 and: 9.
	^ (1 to: count) collect: [ :index |
			  | first |
			  first := aRandom nextIntegerBetween: -4 and: aSize + 6.
			  self
				  regionNamed:
				  'R' , (aRandom nextIntegerBetween: 1 and: 3) printString
				  from: first
				  to: first + (aRandom nextIntegerBetween: 0 and: 25) ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> regionNamed: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests' }
MMCLayerProfileTest >> rowsOf: aProfile [
	"Each segment as { first. last. depth. entity of the finest region. isFine }."

	^ aProfile segments collect: [ :each |
			  {
				  each interval first.
				  each interval last.
				  each depth.
				  each finestRegion entity.
				  each isFine } ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> syntheticRegions [
	"A 1-10, B 3-5, C 3-5, D 4-12, E 20-30."

	^ {
		  (self regionNamed: 'A' from: 1 to: 10).
		  (self regionNamed: 'B' from: 3 to: 5).
		  (self regionNamed: 'C' from: 3 to: 5).
		  (self regionNamed: 'D' from: 4 to: 12).
		  (self regionNamed: 'E' from: 20 to: 30) }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testAClampedRegionContainingNothingElseStaysALeafAndItsContainerIsNot [

	| big inner profile |
	big := self regionNamed: 'Big' from: -5 to: 100.
	inner := self regionNamed: 'Inner' from: 5 to: 20.
	profile := self
		           profileOf: {
				           big.
				           inner }
		           size: 10.
	self assert: profile leafRegions asArray equals: { inner }.
	self assert: profile totalSurface equals: 10 + 6.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 4. 1. 'Big'. false }.
			{ 5. 10. 2. 'Inner'. true } }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testBandRowsByNestingLevelWithoutFileCoverage [

	| rows |
	rows := (self
		         profileOf: {
				         (self regionNamed: 'M2' from: 51 to: 70).
				         (self regionNamed: 'S' from: 15 to: 20).
				         (self regionNamed: 'K' from: 1 to: 100).
				         (self regionNamed: 'M1' from: 11 to: 30) }
		         size: 100) bandRows.
	self assert: rows size equals: 3.
	self
		assert:
			(rows collect: [ :row | row collect: [ :each | each key entity ] ])
				asArray
		equals: {
				{ 'K' }.
				{ 'M1'. 'M2' }.
				{ 'S' } }.
	self
		assert:
		(rows collect: [ :row | row collect: [ :each | each value ] ])
			asArray
		equals: {
				{ (1 to: 100) }.
				{
					(11 to: 30).
					(51 to: 70) }.
				{ (15 to: 20) } }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testBandRowsEdgeCases [

	| rows |
	rows := (self
		         profileOf: {
				         (self regionNamed: 'A' from: 10 to: 20).
				         (self regionNamed: 'B' from: 10 to: 20).
				         (self regionNamed: 'C' from: 50 to: 60).
				         (self regionNamed: 'Out' from: 200 to: 300) }
		         size: 100) bandRows.
	self assert: rows size equals: 2.
	self assert: (rows collect: #size) asArray equals: #( 2 1 ).
	self
		assert: (rows first collect: [ :each | each value ]) asArray
		equals: {
				(10 to: 20).
				(50 to: 60) }.
	self
		assert: (rows second collect: [ :each | each key entity ]) asArray
		equals: #( 'B' )
]

{ #category : 'tests' }
MMCLayerProfileTest >> testBandRowsOfAPartialOverlapAreAllOnTheFirstLevel [

	| rows |
	rows := (self
		         profileOf: {
				         (self regionNamed: 'A' from: 1 to: 10).
				         (self regionNamed: 'B' from: 5 to: 15) }
		         size: 100) bandRows.
	self assert: rows size equals: 1.
	self assert: rows first size equals: 2
]

{ #category : 'tests' }
MMCLayerProfileTest >> testClassMethodAndStatement [

	| klass method statement profile |
	klass := self regionNamed: 'K' from: 1 to: 100.
	method := self regionNamed: 'M' from: 11 to: 30.
	statement := self regionNamed: 'S' from: 15 to: 20.
	profile := self
		           profileOf: {
				           klass.
				           method.
				           statement }
		           size: 100.
	self assert: profile totalSurface equals: 126.
	self assert: profile maxDepth equals: 3.
	self assert: profile leafRegions asArray equals: { statement }.
	self assert: profile finePercentage closeTo: 6.0.
	self assert: (profile depthAt: 15) equals: 3.
	self assert: (profile depthAt: 14) equals: 2.
	self assert: (profile depthAt: 21) equals: 2.
	self assert: (profile depthAt: 40) equals: 1
]

{ #category : 'tests' }
MMCLayerProfileTest >> testClassWithTwoMethods [

	| klass m1 m2 profile |
	klass := self regionNamed: 'K' from: 1 to: 100.
	m1 := self regionNamed: 'M1' from: 11 to: 30.
	m2 := self regionNamed: 'M2' from: 51 to: 70.
	profile := self
		           profileOf: {
				           klass.
				           m1.
				           m2 }
		           size: 100.
	self assert: profile totalSurface equals: 140.
	self assert: profile maxDepth equals: 2.
	self assert: profile meanDepth closeTo: 1.4.
	self assert: profile meanCoveredDepth closeTo: 1.4.
	self assert: profile finePercentage closeTo: 40.0.
	self assert: profile leafRegions asArray equals: {
			m1.
			m2 }.
	self deny: (profile isLeaf: klass).
	self assert: profile coveredPercentage closeTo: 100.0
]

{ #category : 'tests' }
MMCLayerProfileTest >> testDepthAtOutsideTheFileIsZero [

	| profile |
	profile := self
		           profileOf: { (self regionNamed: 'A' from: 1 to: 10) }
		           size: 10.
	self assert: (profile depthAt: 0) equals: 0.
	self assert: (profile depthAt: -4) equals: 0.
	self assert: (profile depthAt: 11) equals: 0.
	self assert: (profile depthAt: 1000) equals: 0
]

{ #category : 'tests' }
MMCLayerProfileTest >> testDepthAtTheBounds [

	| profile |
	profile := self
		           profileOf: {
				           (self regionNamed: 'A' from: 1 to: 3).
				           (self regionNamed: 'B' from: 8 to: 10) }
		           size: 10.
	self assert: (profile depthAt: 1) equals: 1.
	self assert: (profile depthAt: 3) equals: 1.
	self assert: (profile depthAt: 4) equals: 0.
	self assert: (profile depthAt: 7) equals: 0.
	self assert: (profile depthAt: 8) equals: 1.
	self assert: (profile depthAt: 10) equals: 1
]

{ #category : 'tests' }
MMCLayerProfileTest >> testEmptyFile [

	| profile |
	profile := self profileOf: #(  ) size: 0.
	self assert: profile size equals: 0.
	self assert: profile totalSurface equals: 0.
	self assert: profile maxDepth equals: 0.
	self assert: profile coveredSize equals: 0.
	self assert: profile fineCoveredSize equals: 0.
	self assert: profile segments isEmpty.
	self assert: profile leafRegions isEmpty.
	self assert: profile fineSet isEmpty.
	self assert: profile bandRows isEmpty.
	self assert: (profile depthAt: 1) equals: 0
]

{ #category : 'tests' }
MMCLayerProfileTest >> testEmptyFilePercentagesAndMeansAreNil [

	| profile |
	profile := self profileOf: #(  ) size: 0.
	self assert: profile coveredPercentage isNil.
	self assert: profile finePercentage isNil.
	self assert: profile meanDepth isNil.
	self assert: profile meanCoveredDepth isNil.
	self assert: profile fineSignificantPercentage isNil
]

{ #category : 'tests' }
MMCLayerProfileTest >> testFinestRegionIsTheOneThatStartsLast [

	| profile |
	profile := self
		           profileOf: {
				           (self regionNamed: 'A' from: 1 to: 10).
				           (self regionNamed: 'B' from: 5 to: 20) }
		           size: 30.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 4. 1. 'A'. true }.
			{ 5. 10. 2. 'B'. true }.
			{ 11. 20. 1. 'B'. true } }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testFinestRegionOfIdenticalIntervalsAndEntitiesIsTheFirstOne [

	| first second profile |
	first := self regionNamed: 'A' from: 1 to: 10.
	second := self regionNamed: 'A' from: 1 to: 10.
	profile := self
		           profileOf: {
				           first.
				           second }
		           size: 10.
	self assert: profile segments first finestRegion identicalTo: first.
	profile := self
		           profileOf: {
				           second.
				           first }
		           size: 10.
	self assert: profile segments first finestRegion identicalTo: second
]

{ #category : 'tests' }
MMCLayerProfileTest >> testFinestRegionOfIdenticalIntervalsIsTheSmallestPrintString [

	| profile |
	profile := self
		           profileOf: {
				           (self regionNamed: 'Z' from: 1 to: 10).
				           (self regionNamed: 'A' from: 1 to: 10).
				           (self regionNamed: 'M' from: 1 to: 10) }
		           size: 10.
	self
		assert: (self rowsOf: profile)
		equals: { { 1. 10. 3. 'A'. true } }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testFinestRegionWithTheSameStartIsTheShortest [

	| profile |
	profile := self
		           profileOf: {
				           (self regionNamed: 'Long' from: 1 to: 20).
				           (self regionNamed: 'Short' from: 1 to: 10) }
		           size: 30.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 10. 2. 'Short'. true }.
			{ 11. 20. 1. 'Long'. false } }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testIdenticalIntervalsAreTwoLayersAndTwoLeaves [

	| a b profile |
	a := self regionNamed: 'A' from: 10 to: 20.
	b := self regionNamed: 'B' from: 10 to: 20.
	profile := self
		           profileOf: {
				           a.
				           b }
		           size: 100.
	self assert: profile maxDepth equals: 2.
	self assert: profile totalSurface equals: 22.
	self assert: profile leafRegions asArray equals: {
			a.
			b }.
	self assert: (profile isLeaf: a).
	self assert: (profile isLeaf: b).
	self assert: profile fineCoveredSize equals: 11
]

{ #category : 'tests' }
MMCLayerProfileTest >> testLeavesAreComputedAfterTheClamp [

	| a b profile |
	a := self regionNamed: 'A' from: 1 to: 10.
	b := self regionNamed: 'B' from: 1 to: 20.
	profile := self
		           profileOf: {
				           a.
				           b }
		           size: 10.
	self assert: profile leafRegions asArray equals: {
			a.
			b }.
	self assert: profile maxDepth equals: 2.
	self assert: profile totalSurface equals: 20
]

{ #category : 'tests' }
MMCLayerProfileTest >> testLeavesWithTheSameEnd [

	| a b profile |
	a := self regionNamed: 'A' from: 1 to: 10.
	b := self regionNamed: 'B' from: 6 to: 10.
	profile := self
		           profileOf: {
				           a.
				           b }
		           size: 20.
	self assert: profile leafRegions asArray equals: { b }.
	self deny: (profile isLeaf: a)
]

{ #category : 'tests' }
MMCLayerProfileTest >> testLeavesWithTheSameStart [

	| a b c profile |
	a := self regionNamed: 'A' from: 1 to: 10.
	b := self regionNamed: 'B' from: 1 to: 5.
	c := self regionNamed: 'C' from: 1 to: 5.
	profile := self
		           profileOf: {
				           a.
				           b.
				           c }
		           size: 20.
	self assert: profile leafRegions asArray equals: {
			b.
			c }.
	self deny: (profile isLeaf: a).
	self assert: profile maxDepth equals: 3
]

{ #category : 'tests' }
MMCLayerProfileTest >> testPartialOverlapHasNoNonLeaf [

	| a b profile |
	a := self regionNamed: 'A' from: 1 to: 10.
	b := self regionNamed: 'B' from: 5 to: 15.
	profile := self
		           profileOf: {
				           a.
				           b }
		           size: 100.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 4. 1. 'A'. true }.
			{ 5. 10. 2. 'B'. true }.
			{ 11. 15. 1. 'B'. true } }.
	self assert: profile totalSurface equals: 21.
	self assert: profile maxDepth equals: 2.
	self assert: profile leafRegions asArray equals: {
			a.
			b }.
	self assert: profile fineCoveredSize equals: 15
]

{ #category : 'tests' }
MMCLayerProfileTest >> testRandomRegionSetsDepthMatchesTheNaiveComputation [

	| random |
	random := Random seed: 20240611.
	200 timesRepeat: [
			| size regions profile |
			size := random nextIntegerBetween: 1 and: 40.
			regions := self randomRegionsFrom: random size: size.
			profile := self profileOf: regions size: size.
			1 to: size do: [ :position |
					self
						assert: (profile depthAt: position)
						equals:
						(self naiveDepthAt: position regions: regions size: size) ] ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> testRandomRegionSetsLeavesMatchTheNaiveComputation [

	| random |
	random := Random seed: 987654.
	200 timesRepeat: [
			| size regions profile expected |
			size := random nextIntegerBetween: 1 and: 40.
			regions := self randomRegionsFrom: random size: size.
			profile := self profileOf: regions size: size.
			expected := self naiveLeavesOf: regions size: size.
			self assert: profile leafRegions size equals: expected size.
			profile leafRegions
				with: expected
				do: [ :actual :each | self assert: actual identicalTo: each ].
			regions do: [ :each |
					self
						assert: (profile isLeaf: each)
						equals: (expected identityIncludes: each) ] ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> testRandomRegionSetsSegmentsAreExactAndMaximal [

	| random |
	random := Random seed: 271828.
	200 timesRepeat: [
			| size regions profile segments |
			size := random nextIntegerBetween: 1 and: 40.
			regions := self randomRegionsFrom: random size: size.
			profile := self profileOf: regions size: size.
			segments := profile segments.
			segments do: [ :each |
					each interval do: [ :position |
							self
								assert: each depth
								equals:
								(self naiveDepthAt: position regions: regions size: size).
							self
								assert: each finestRegion
								identicalTo:
								(self naiveFinestAt: position regions: regions size: size) ] ].
			self
				assert:
				(segments
					 inject: 0
					 into: [ :sum :each | sum + each interval size ])
				equals: profile coveredSize.
			segments overlappingPairsDo: [ :left :right |
					self assert: left interval last < right interval first.
					self deny: (left interval last + 1 = right interval first and: [
								 left depth = right depth and: [
										 left isFine = right isFine and: [
											 left finestRegion == right finestRegion ] ] ]) ] ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> testRandomRegionSetsSurfaceAndCountsMatchTheNaiveComputation [

	| random |
	random := Random seed: 31415.
	200 timesRepeat: [
			| size regions profile depths fine |
			size := random nextIntegerBetween: 1 and: 40.
			regions := self randomRegionsFrom: random size: size.
			profile := self profileOf: regions size: size.
			depths := (1 to: size) collect: [ :position |
				          self naiveDepthAt: position regions: regions size: size ].
			self
				assert: profile totalSurface
				equals: (depths inject: 0 into: [ :a :b | a + b ]).
			self
				assert: profile maxDepth
				equals: (depths inject: 0 into: [ :a :b | a max: b ]).
			self
				assert: profile coveredSize
				equals: (depths count: [ :each | each > 0 ]).
			fine := self naiveLeavesOf: regions size: size.
			self
				assert: profile fineSet size
				equals: ((1 to: size) count: [ :position |
							 fine anySatisfy: [ :leaf |
									 (leaf interval first max: 1) <= position and: [
										 position <= (leaf interval last min: size) ] ] ]).
			(1 to: size) do: [ :position |
					self
						assert: (profile fineSet includes: position)
						equals: (fine anySatisfy: [ :leaf |
									 (leaf interval first max: 1) <= position and: [
										 position <= (leaf interval last min: size) ] ]) ] ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> testRegionsAreClampedToTheText [

	| profile |
	profile := self
		           profileOf: {
				           (self regionNamed: 'Left' from: -3 to: 5).
				           (self regionNamed: 'Right' from: 8 to: 40) }
		           size: 10.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 5. 1. 'Left'. true }.
			{ 8. 10. 1. 'Right'. true } }.
	self assert: profile totalSurface equals: 8.
	self assert: profile size equals: 10
]

{ #category : 'tests' }
MMCLayerProfileTest >> testRegionsOutsideTheTextAreIgnored [

	| before after inside profile |
	before := self regionNamed: 'Before' from: -9 to: 0.
	after := self regionNamed: 'After' from: 11 to: 30.
	inside := self regionNamed: 'Inside' from: 2 to: 4.
	profile := self
		           profileOf: {
				           before.
				           after.
				           inside }
		           size: 10.
	self assert: profile leafRegions asArray equals: { inside }.
	self deny: (profile isLeaf: before).
	self deny: (profile isLeaf: after).
	self assert: profile totalSurface equals: 3.
	self assert: profile maxDepth equals: 1.
	self assert: profile coveredSize equals: 3
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSegmentAtTheBoundsAndInTheGaps [

	| a b profile |
	a := self regionNamed: 'A' from: 2 to: 4.
	b := self regionNamed: 'B' from: 8 to: 9.
	profile := self
		           profileOf: {
				           a.
				           b }
		           size: 10.
	self assert: (profile segmentAt: 1) isNil.
	self assert: (profile segmentAt: 2) interval equals: (2 to: 4).
	self assert: (profile segmentAt: 4) interval equals: (2 to: 4).
	self assert: (profile segmentAt: 4) finestRegion identicalTo: a.
	self assert: (profile segmentAt: 5) isNil.
	self assert: (profile segmentAt: 7) isNil.
	self assert: (profile segmentAt: 8) finestRegion identicalTo: b.
	self assert: (profile segmentAt: 9) interval equals: (8 to: 9).
	self assert: (profile segmentAt: 10) isNil.
	self assert: (profile segmentAt: 0) isNil.
	self assert: (profile segmentAt: 11) isNil
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSegmentsAnswersACopy [

	| profile first |
	profile := self
		           profileOf: { (self regionNamed: 'A' from: 1 to: 3) }
		           size: 5.
	first := profile segments first.
	profile segments at: 1 put: nil.
	self assert: profile segments first equals: first
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSegmentsAreNotMergedAcrossAGapOrADifferentFinestRegion [

	| profile |
	profile := self
		           profileOf: {
				           (self regionNamed: 'A' from: 1 to: 5).
				           (self regionNamed: 'B' from: 6 to: 10).
				           (self regionNamed: 'C' from: 12 to: 15).
				           (self regionNamed: 'D' from: 16 to: 18) }
		           size: 20.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 5. 1. 'A'. true }.
			{ 6. 10. 1. 'B'. true }.
			{ 12. 15. 1. 'C'. true }.
			{ 16. 18. 1. 'D'. true } }.
	self assert: profile coveredSize equals: 17
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSignificantCharactersOnlyCountInLeaves [

	| profile |
	profile := MMCLayerProfile
		           forRegions: {
				           (self regionNamed: 'Outer' from: 1 to: 6).
				           (self regionNamed: 'Inner' from: 3 to: 4) }
		           size: 6
		           text: 'ab cd '.
	self assert: profile significantSize equals: 4.
	self assert: profile fineSignificantCoveredSize equals: 1.
	self assert: profile fineSignificantPercentage closeTo: 25.0
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSignificantFiguresOfABlankText [

	| profile |
	profile := MMCLayerProfile
		           forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
		           size: 4
		           text: '   ' , (String with: Character tab).
	self assert: profile significantSize equals: 0.
	self assert: profile fineSignificantCoveredSize equals: 0.
	self assert: profile fineSignificantPercentage isNil
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSignificantFiguresWithText [

	| profile |
	profile := MMCLayerProfile
		           forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
		           size: 5
		           text: 'ab cd'.
	self assert: profile significantSize equals: 4.
	self assert: profile fineSignificantCoveredSize equals: 2.
	self assert: profile fineSignificantPercentage closeTo: 50.0
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSignificantFiguresWithoutTextAreNil [

	| profile |
	profile := self
		           profileOf: { (self regionNamed: 'A' from: 1 to: 3) }
		           size: 10.
	self assert: profile significantSize isNil.
	self assert: profile fineSignificantCoveredSize isNil.
	self assert: profile fineSignificantPercentage isNil
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSingleClassIsFlat [

	| klass profile |
	klass := self regionNamed: 'K' from: 1 to: 100.
	profile := self profileOf: { klass } size: 100.
	self
		assert: (self rowsOf: profile)
		equals: { { 1. 100. 1. 'K'. true } }.
	self assert: profile totalSurface equals: 100.
	self assert: profile maxDepth equals: 1.
	self assert: profile finePercentage closeTo: 100.0.
	self assert: profile coveredPercentage closeTo: 100.0.
	self assert: profile meanDepth closeTo: 1.0.
	self assert: profile leafRegions asArray equals: { klass }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSyntheticDepthAt [

	| profile |
	profile := self profileOf: self syntheticRegions size: 25.
	self
		assert: ((1 to: 25) collect: [ :each | profile depthAt: each ])
		equals: #( 1 1 3 4 4 2 2 2 2 2 1 1 0 0 0 0 0 0 0 1 1 1 1 1 1 )
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSyntheticFigures [

	| profile |
	profile := self profileOf: self syntheticRegions size: 25.
	self assert: profile size equals: 25.
	self assert: profile totalSurface equals: 31.
	self assert: profile maxDepth equals: 4.
	self assert: profile coveredSize equals: 18.
	self assert: profile fineCoveredSize equals: 16.
	self assert: profile coveredPercentage closeTo: 72.0.
	self assert: profile finePercentage closeTo: 64.0.
	self assert: profile meanDepth closeTo: 31 / 25.0.
	self assert: profile meanCoveredDepth closeTo: 31 / 18.0
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSyntheticFineSet [

	| profile |
	profile := self profileOf: self syntheticRegions size: 25.
	self assert: profile fineSet intervals asArray equals: {
			(3 to: 12).
			(20 to: 25) }.
	self assert: profile fineSet size equals: 16
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSyntheticLeaves [

	| regions profile |
	regions := self syntheticRegions.
	profile := self profileOf: regions size: 25.
	self
		assert: (self namesOf: profile leafRegions)
		equals: #( 'B' 'C' 'D' 'E' ).
	self deny: (profile isLeaf: regions first).
	regions allButFirst do: [ :each |
		self assert: (profile isLeaf: each) ]
]

{ #category : 'tests' }
MMCLayerProfileTest >> testSyntheticSegments [

	| profile |
	profile := self profileOf: self syntheticRegions size: 25.
	self assert: (self rowsOf: profile) equals: {
			{ 1. 2. 1. 'A'. false }.
			{ 3. 3. 3. 'B'. true }.
			{ 4. 5. 4. 'D'. true }.
			{ 6. 10. 2. 'D'. true }.
			{ 11. 12. 1. 'D'. true }.
			{ 20. 25. 1. 'E'. true } }
]

{ #category : 'tests' }
MMCLayerProfileTest >> testTextWithoutRegion [

	| profile |
	profile := self profileOf: #(  ) size: 10.
	self assert: profile coveredPercentage closeTo: 0.0.
	self assert: profile finePercentage closeTo: 0.0.
	self assert: profile meanDepth closeTo: 0.0.
	self assert: profile meanCoveredDepth isNil.
	self assert: profile maxDepth equals: 0.
	self assert: (profile depthAt: 5) equals: 0.
	self assert: (profile segmentAt: 5) isNil
]
