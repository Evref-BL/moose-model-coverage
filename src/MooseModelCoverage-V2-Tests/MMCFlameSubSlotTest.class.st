"
Pure (headless) tests of the sub-slots of the flame frames: siblings of one column sharing lines are laid side by side (MMCFlameFrame>>subSlot, subSlotCount) and of the pure geometry helpers of MMCFlameLayout class cutting a column box into parts.
"
Class {
	#name : 'MMCFlameSubSlotTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> boxOf: aFrame mirrored: aBoolean [
	"Left -> right of the sub-box of aFrame in a column box 100..160."

	^ (MMCFlameLayout
		   subBoxLeftOf: 100
		   width: 60
		   slot: aFrame subSlot
		   count: aFrame subSlotCount
		   mirrored: aBoolean) -> (MMCFlameLayout
		   subBoxRightOf: 100
		   width: 60
		   slot: aFrame subSlot
		   count: aFrame subSlotCount
		   mirrored: aBoolean)
]

{ #category : 'helpers' }
MMCFlameSubSlotTest >> cellOf: aName in: aLayout [
	"The sub-slot of the frame as a string slot/count."

	| frame |
	frame := self frameNamed: aName in: aLayout.
	^ frame subSlot printString , '/' , frame subSlotCount printString
]

{ #category : 'helpers' }
MMCFlameSubSlotTest >> cellsOf: someNames in: aLayout [

	^ someNames collect: [ :each | self cellOf: each in: aLayout ]
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> clustersOf: aCollectionOfFrames [
	"The connected components (by touching line spans) of the frames, computed by a naive fixed point."

	| clusters |
	clusters := aCollectionOfFrames collect: [ :each |
		            OrderedCollection with: each ].
	[
		| merged |
		merged := false.
		clusters asArray do: [ :a |
				(clusters includes: a) ifTrue: [
						clusters asArray do: [ :b |
								(a ~~ b and: [
										 (clusters includes: b) and: [
												 (clusters includes: a) and: [
													 a anySatisfy: [ :x |
														 b anySatisfy: [ :y | self frame: x touches: y ] ] ] ] ])
									ifTrue: [
											a addAll: b.
											clusters := clusters reject: [ :c | c == b ].
											merged := true ] ] ] ].
		merged ] whileTrue.
	^ clusters
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> frame: a touches: b [
	"Inclusive line spans overlap."

	^ a firstLine <= b lastLine and: [ b firstLine <= a lastLine ]
]

{ #category : 'helpers' }
MMCFlameSubSlotTest >> frameNamed: aName in: aLayout [

	^ aLayout frames detect: [ :each | each entity = aName ]
]

{ #category : 'helpers' }
MMCFlameSubSlotTest >> layoutOfSpecs: someSpecs size: aSize [
	"Each spec is {name. first. last} (character positions); lines of 10 characters (headless: no morph, no font)."

	^ MMCFlameLayout
		  profile: (MMCLayerProfile
				   forRegions: (someSpecs collect: [ :each |
							    MMCEntityRegion
								    entity: each first
								    anchor: nil
								    interval: (each second to: each third)
								    text: '' ])
				   size: aSize
				   text: nil)
		  lineCount: aSize + 9 // 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> leftOfSlot: aSlot count: aCount width: aWidth mirrored: aBoolean [

	^ MMCFlameLayout
		  subBoxLeftOf: 100
		  width: aWidth
		  slot: aSlot
		  count: aCount
		  mirrored: aBoolean
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> randomSpecsFrom: aRandom [
	"Two to nine regions of up to 3 lines (of 10 characters), possibly overlapping or nested."

	^ (1 to: 1 + (aRandom nextInteger: 8)) collect: [ :i |
			  | first |
			  first := aRandom nextInteger: 70.
			  {
				  (#r , i printString) asSymbol.
				  first.
				  (first + (aRandom nextInteger: 25) - 1) } ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> rightOfSlot: aSlot count: aCount width: aWidth mirrored: aBoolean [

	^ MMCFlameLayout
		  subBoxRightOf: 100
		  width: aWidth
		  slot: aSlot
		  count: aCount
		  mirrored: aBoolean
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> slotAtX: anX count: aCount width: aWidth mirrored: aBoolean [

	^ MMCFlameLayout
		  slotAtX: anX
		  columnLeft: 100
		  width: aWidth
		  count: aCount
		  mirrored: aBoolean
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testAChainOfOverlappingLinesIsOneClusterWithTheSameCount [
	"a (1-3), b (3-5), c (5), d (5): a and c can share slot 0 but all four belong to one cluster of 3 slots."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #a. 1. 25 }.
				          { #b. 26. 45 }.
				          { #c. 46. 47 }.
				          { #d. 48. 49 } }
		          size: 50.
	self assert: layout columnCount equals: 1.
	self
		assert: (self cellsOf: #( #a #b #c #d ) in: layout)
		equals: #( '0/3' '1/3' '0/3' '2/3' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testASiblingOnAnotherLineIsNotInTheClusterOfTwoOthers [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #a. 1. 3 }.
				          { #b. 4. 6 }.
				          { #c. 11. 15 }.
				          { #d. 21. 23 }.
				          { #e. 24. 26 }.
				          { #f. 27. 29 } }
		          size: 30.
	self
		assert: (self cellsOf: #( #a #b #c #d #e #f ) in: layout)
		equals: #( '0/2' '1/2' '0/1' '0/3' '1/3' '2/3' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testASingleFrameKeepsZeroOverOne [

	| layout |
	layout := self layoutOfSpecs: { { #only. 1. 25 } } size: 30.
	self assert: (self cellOf: #only in: layout) equals: '0/1'
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testEmptyLayoutHasNoFrame [

	self assert: (self layoutOfSpecs: #(  ) size: 10) frames isEmpty
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testEnclosingFrameInAnotherColumnKeepsTheWholeColumn [
	"m1 (line 2) and m2 (lines 2-3) collide on line 2; the enclosing Class is alone in its column."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #Class. 1. 60 }.
				          { #m1. 11. 19 }.
				          { #m2. 20. 30 } }
		          size: 60.
	self assert: (self frameNamed: #Class in: layout) column equals: 1.
	self assert: (self cellOf: #Class in: layout) equals: '0/1'.
	self
		assert: (self cellsOf: #( #m1 #m2 ) in: layout)
		equals: #( '0/2' '1/2' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testFiveSiblingsOnOneLine [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #s1. 1. 2 }.
				          { #s2. 3. 4 }.
				          { #s3. 5. 6 }.
				          { #s4. 7. 8 }.
				          { #s5. 9. 10 } }
		          size: 10.
	self
		assert: (self cellsOf: #( #s1 #s2 #s3 #s4 #s5 ) in: layout)
		equals: #( '0/5' '1/5' '2/5' '3/5' '4/5' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testFrameDefaultsToTheFirstOfOnePart [

	| frame |
	frame := MMCFlameFrame new.
	self assert: frame subSlot equals: 0.
	self assert: frame subSlotCount equals: 1.
	frame
		subSlot: 2;
		subSlotCount: 5.
	self assert: frame subSlot equals: 2.
	self assert: frame subSlotCount equals: 5
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testFramesTouchingOnOneLineShareIt [
	"m1 ends on line 3 and m2 starts on line 3: line spans are inclusive, so they are side by side (frameAt:column: still answers the last one, see MMCFlameLayoutTest)."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #ClassA. 1. 90 }.
				          { #m1. 11. 29 }.
				          { #m2. 30. 50 } }
		          size: 90.
	self
		assert: (self cellsOf: #( #m1 #m2 ) in: layout)
		equals: #( '0/2' '1/2' ).
	self assert: (self cellOf: #ClassA in: layout) equals: '0/1'
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testIdenticalSpansOfTwoNestedRegionsAreInTwoColumns [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #outer. 11. 30 }.
				          { #inner. 11. 30 } }
		          size: 40.
	self
		assert: (self cellsOf: #( #outer #inner ) in: layout)
		equals: #( '0/1' '0/1' )
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testMirroredSubBoxesAreInReversedOrder [

	#( 13 40 ) do: [ :width |
			1 to: 5 do: [ :count |
					0 to: count - 1 do: [ :slot |
							self
								assert: (self
										 leftOfSlot: slot
										 count: count
										 width: width
										 mirrored: true)
								equals: (self
										 leftOfSlot: count - 1 - slot
										 count: count
										 width: width
										 mirrored: false).
							self
								assert: (self
										 rightOfSlot: slot
										 count: count
										 width: width
										 mirrored: true)
								equals: (self
										 rightOfSlot: count - 1 - slot
										 count: count
										 width: width
										 mirrored: false) ] ] ]
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testNestedRegionsInDifferentColumnsNeverShare [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #Class. 1. 90 }.
				          { #method. 11. 60 }.
				          { #block. 21. 30 } }
		          size: 90.
	self assert: layout columnCount equals: 3.
	self
		assert: (self cellsOf: #( #Class #method #block ) in: layout)
		equals: #( '0/1' '0/1' '0/1' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testOrderOfTheRegionsDoesNotMatter [

	| specs expected |
	specs := {
		         { #P. 21. 33 }.
		         { #A. 34. 36 }.
		         { #B. 37. 45 } }.
	expected := self
		            cellsOf: #( #P #A #B )
		            in: (self layoutOfSpecs: specs size: 60).
	specs permutationsDo: [ :each |
			self
				assert: (self
						 cellsOf: #( #P #A #B )
						 in: (self layoutOfSpecs: each copy size: 60))
				equals: expected ]
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testParentLineSpanAndTwoSiblingsOnItsLastLineShareOneColumn [
	"P covers lines 3-4, A only line 4, B lines 4-5: the three collide on line 4."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #P. 21. 33 }.
				          { #A. 34. 36 }.
				          { #B. 37. 45 } }
		          size: 60.
	self assert: layout columnCount equals: 1.
	self
		assert: (self cellsOf: #( #P #A #B ) in: layout)
		equals: #( '0/3' '1/3' '2/3' )
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> testRandomLayoutsHaveDisjointSubBoxesForTouchingFrames [
	"On a fixed column box of 60 pixels the sub-boxes of touching frames of a column never overlap and stay inside the column, in both modes."

	| random |
	random := Random seed: 7777.
	200 timesRepeat: [
			| layout |
			layout := self
				          layoutOfSpecs: (self randomSpecsFrom: random)
				          size: 100.
			(layout frames groupedBy: [ :each | each column ]) valuesDo: [
					:column |
					column do: [ :a |
							#( false true ) do: [ :mirrored |
									| boxA |
									boxA := self boxOf: a mirrored: mirrored.
									self assert: boxA key >= 100.
									self assert: boxA value <= 160.
									column do: [ :b |
											(a ~~ b and: [ self frame: a touches: b ]) ifTrue: [
													| boxB |
													boxB := self boxOf: b mirrored: mirrored.
													self assert:
														(boxA value <= boxB key or: [ boxB value <= boxA key ]) ] ] ] ] ] ]
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> testRandomLayoutsSatisfyTheSubSlotInvariants [
	"200 seeded random layouts: slot < count, overlapping frames of a column never share a slot, every cluster shares one count, lonely frames are 0/1, touching ones are at least 2 parts."

	| random |
	random := Random seed: 20260610.
	200 timesRepeat: [
			| layout |
			layout := self
				          layoutOfSpecs: (self randomSpecsFrom: random)
				          size: 100.
			(layout frames groupedBy: [ :each | each column ]) valuesDo: [
					:column |
					column do: [ :each |
							| touching |
							self assert: each subSlot >= 0.
							self assert: each subSlot < each subSlotCount.
							touching := column select: [ :other |
								            other ~~ each and: [
									            self frame: each touches: other ] ].
							touching
								ifEmpty: [
										self assert: each subSlot equals: 0.
										self assert: each subSlotCount equals: 1 ]
								ifNotEmpty: [
										self assert: each subSlotCount >= 2.
										touching do: [ :other |
												self deny: other subSlot = each subSlot.
												self assert: other subSlotCount equals: each subSlotCount ] ] ].
					(self clustersOf: column) do: [ :cluster |
							self
								assert:
								(cluster collect: [ :each | each subSlotCount ]) asSet size
								equals: 1 ] ] ]
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testSiblingsOnDifferentLinesKeepTheWholeColumn [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #x. 1. 5 }.
				          { #y. 11. 15 }.
				          { #z. 31. 35 } }
		          size: 40.
	self
		assert: (self cellsOf: #( #x #y #z ) in: layout)
		equals: #( '0/1' '0/1' '0/1' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testSiblingsWithIdenticalLineSpansAreSideBySide [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #p. 11. 14 }.
				          { #q. 15. 19 }.
				          { #r. 21. 22 }.
				          { #s. 23. 24 } }
		          size: 30.
	self
		assert: (self cellsOf: #( #p #q #r #s ) in: layout)
		equals: #( '0/2' '1/2' '0/2' '1/2' )
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSlotAtXHandValues [

	self
		assert: (self
				 slotAtX: 100
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 0.
	self
		assert: (self
				 slotAtX: 109
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 0.
	self
		assert: (self
				 slotAtX: 110
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 1.
	self
		assert: (self
				 slotAtX: 119
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 1.
	self
		assert: (self
				 slotAtX: 100
				 count: 2
				 width: 20
				 mirrored: true)
		equals: 1.
	self
		assert: (self
				 slotAtX: 119
				 count: 2
				 width: 20
				 mirrored: true)
		equals: 0
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSlotAtXIsNilOutsideTheColumn [

	#( false true ) do: [ :mirrored |
			1 to: 5 do: [ :count |
					self assert: (self
							 slotAtX: 99
							 count: count
							 width: 13
							 mirrored: mirrored) isNil.
					self assert: (self
							 slotAtX: 113
							 count: count
							 width: 13
							 mirrored: mirrored) isNil.
					self assert: (self
							 slotAtX: 1000
							 count: count
							 width: 13
							 mirrored: mirrored) isNil.
					self assert: (self
							 slotAtX: -5
							 count: count
							 width: 13
							 mirrored: mirrored) isNil.
					self assert: (self
							 slotAtX: 100
							 count: count
							 width: 13
							 mirrored: mirrored) isNotNil.
					self assert: (self
							 slotAtX: 112
							 count: count
							 width: 13
							 mirrored: mirrored) isNotNil ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSlotAtXRoundTripsOnEveryPixelOfEverySubBox [

	#( 13 40 ) do: [ :width |
			#( false true ) do: [ :mirrored |
					1 to: 5 do: [ :count |
							0 to: count - 1 do: [ :slot |
									(self
										 leftOfSlot: slot
										 count: count
										 width: width
										 mirrored: mirrored)
										to: (self
												 rightOfSlot: slot
												 count: count
												 width: width
												 mirrored: mirrored) - 1
										do: [ :x |
												self
													assert: (self
															 slotAtX: x
															 count: count
															 width: width
															 mirrored: mirrored)
													equals: slot ] ] ] ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSlotAtXWithMoreSlotsThanPixelsAnswersASlotForEveryPixel [
	"When the column is narrower than the count, parts overlap and the last wins, but every pixel of the column still hits a slot."

	#( false true ) do: [ :mirrored |
			100 to: 102 do: [ :x |
					self assert: ((self
							  slotAtX: x
							  count: 5
							  width: 3
							  mirrored: mirrored) between: 0 and: 4) ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSubBoxBoundariesOfWidthForty [

	| expected |
	expected := {
		            #( 100 140 ).
		            #( 100 120 140 ).
		            #( 100 113 126 140 ).
		            #( 100 110 120 130 140 ).
		            #( 100 108 116 124 132 140 ) }.
	expected doWithIndex: [ :boundaries :count |
			1 to: count do: [ :slot |
					self
						assert: (self
								 leftOfSlot: slot - 1
								 count: count
								 width: 40
								 mirrored: false)
						equals: (boundaries at: slot).
					self
						assert: (self
								 rightOfSlot: slot - 1
								 count: count
								 width: 40
								 mirrored: false)
						equals: (boundaries at: slot + 1) ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSubBoxBoundariesOfWidthThirteen [
	"Hand values: the boundaries of a column 100..113 cut into 1 to 5 parts."

	| expected |
	expected := {
		            #( 100 113 ).
		            #( 100 106 113 ).
		            #( 100 104 108 113 ).
		            #( 100 103 106 109 113 ).
		            #( 100 102 105 107 110 113 ) }.
	expected doWithIndex: [ :boundaries :count |
			1 to: count do: [ :slot |
					self
						assert: (self
								 leftOfSlot: slot - 1
								 count: count
								 width: 13
								 mirrored: false)
						equals: (boundaries at: slot).
					self
						assert: (self
								 rightOfSlot: slot - 1
								 count: count
								 width: 13
								 mirrored: false)
						equals: (boundaries at: slot + 1) ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSubBoxesAreAtLeastOnePixelWide [

	#( false true ) do: [ :mirrored |
			1 to: 5 do: [ :count |
					0 to: count - 1 do: [ :slot |
							self assert: (self
									 rightOfSlot: slot
									 count: count
									 width: 2
									 mirrored: mirrored) - (self
									 leftOfSlot: slot
									 count: count
									 width: 2
									 mirrored: mirrored) >= 1 ] ] ].
	"Five parts in three pixels: the first part is empty by maths and gets one pixel."
	self
		assert: (self
				 rightOfSlot: 0
				 count: 5
				 width: 3
				 mirrored: false)
		equals: (self
				 leftOfSlot: 0
				 count: 5
				 width: 3
				 mirrored: false) + 1
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSubBoxesTileTheColumnExactly [
	"Sorted by x, the right of each part is the left of the next one; the first starts at the column left and the last ends at its right (widths >= count)."

	#( 1 2 3 7 13 40 101 ) do: [ :width |
			#( false true ) do: [ :mirrored |
					1 to: 5 do: [ :count |
							width >= count ifTrue: [
									| boxes |
									boxes := ((0 to: count - 1) collect: [ :slot |
											          (self
												           leftOfSlot: slot
												           count: count
												           width: width
												           mirrored: mirrored) -> (self
												           rightOfSlot: slot
												           count: count
												           width: width
												           mirrored: mirrored) ]) sort: [ :a :b |
										         a key <= b key ].
									self assert: boxes first key equals: 100.
									self assert: boxes last value equals: 100 + width.
									boxes allButLast
										with: boxes allButFirst
										do: [ :a :b | self assert: a value equals: b key ] ] ] ] ]
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testTheLongOverlappingFrameKeepsItsSlotWhileShortOnesReuseTheOthers [
	"One long frame (lines 1-6) then, in the same column, no room: the long one is the first of its cluster; the short ones follow on the next lines."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #long. 1. 55 }.
				          { #n1. 56. 57 }.
				          { #n2. 58. 59 }.
				          { #later. 61. 65 } }
		          size: 70.
	self
		assert: (self cellsOf: #( #long #n1 #n2 #later ) in: layout)
		equals: #( '0/3' '1/3' '2/3' '0/1' )
]

{ #category : 'tests - layout' }
MMCFlameSubSlotTest >> testTwoSiblingsOnOneLine [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #inv1. 1. 3 }.
				          { #inv2. 4. 6 } }
		          size: 10.
	self
		assert: (self cellsOf: #( #inv1 #inv2 ) in: layout)
		equals: #( '0/2' '1/2' )
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testTwoSlotsOfAColumnOfTwentyPixels [

	self
		assert: (self
				 leftOfSlot: 0
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 100.
	self
		assert: (self
				 rightOfSlot: 0
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 110.
	self
		assert: (self
				 leftOfSlot: 1
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 110.
	self
		assert: (self
				 rightOfSlot: 1
				 count: 2
				 width: 20
				 mirrored: false)
		equals: 120.
	self
		assert: (self
				 leftOfSlot: 0
				 count: 2
				 width: 20
				 mirrored: true)
		equals: 110.
	self
		assert: (self
				 rightOfSlot: 0
				 count: 2
				 width: 20
				 mirrored: true)
		equals: 120.
	self
		assert: (self
				 leftOfSlot: 1
				 count: 2
				 width: 20
				 mirrored: true)
		equals: 100.
	self
		assert: (self
				 rightOfSlot: 1
				 count: 2
				 width: 20
				 mirrored: true)
		equals: 110
]
