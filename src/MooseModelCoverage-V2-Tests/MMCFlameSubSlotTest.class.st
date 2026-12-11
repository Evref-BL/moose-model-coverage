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
MMCFlameSubSlotTest >> bottomOfFrame: aFrame height: aHeight [
	"Bottom y (excluded) of the box of the frame: its slice on its last line."

	^ MMCFlameLayout
		  subBoxBottomOf: aFrame lastLine - 1 * aHeight
		  height: aHeight
		  slot: aFrame lastLineSlot
		  count: aFrame lastLineCount
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> bottomOfSlot: aSlot count: aCount height: aHeight [
	"Bottom y (excluded) of the box of a slice of a line [100, 100 + aHeight)."

	^ MMCFlameLayout
		  subBoxBottomOf: 100
		  height: aHeight
		  slot: aSlot
		  count: aCount
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> boxesOfCount: aCount height: aHeight [
	"The boxes (top -> bottom) of the slices of a line [100, 100 + aHeight), as an array of associations."

	^ (0 to: aCount - 1) collect: [ :slot |
			  (self topOfSlot: slot count: aCount height: aHeight)
			  -> (self bottomOfSlot: slot count: aCount height: aHeight) ]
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> groupOf: aName in: aLayout [
	"The lines of the group of the frame as 'first-last', or 'alone' when it is not grouped."

	| frame |
	frame := self frameNamed: aName in: aLayout.
	^ frame isGrouped
		  ifTrue: [
				  frame groupFirstLine printString , '-'
				  , frame groupLastLine printString ]
		  ifFalse: [ 'alone' ]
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> lineSlotsOf: aName in: aLayout [
	"The slices of the frame as 'firstSlot/firstCount-lastSlot/lastCount'."

	| frame |
	frame := self frameNamed: aName in: aLayout.
	^ frame firstLineSlot printString , '/'
	  , frame firstLineCount printString , '-'
	  , frame lastLineSlot printString , '/'
	  , frame lastLineCount printString
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> randomSpecsFrom: aRandom [
	"A random forest of regions as {name. first. last} (character positions, lines of 10 characters): one to four top regions, each with up to three disjoint children strictly inside it, each of them with up to two. The intervals of the regions of one level are DISJOINT, like the real layout: the regions of one column never overlap by characters (they can share a line)."

	| specs |
	specs := OrderedCollection new.
	self
		split: (1 to: 100)
		into: 1 + (aRandom nextInteger: 4)
		depth: 3
		random: aRandom
		do: [ :first :last |
				specs add: {
						(#r , (specs size + 1) printString) asSymbol.
						first.
						last } ].
	^ specs asArray
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> split: anInterval into: aCount depth: aDepth random: aRandom do: aBlock [
	"Cut anInterval into aCount disjoint pieces (with gaps of 0 to 2 characters); evaluate aBlock on the first and last character of each piece, then, with a depth left and room enough, on up to three disjoint children strictly inside it."

	| cut position |
	aCount < 1 ifTrue: [ ^ self ].
	cut := anInterval size // aCount.
	cut < 1 ifTrue: [ ^ self ].
	position := anInterval first.
	1 to: aCount do: [ :i |
			| first last |
			first := position + (aRandom nextInteger: 3) - 1 max: position.
			last := (position + cut - 1 - (aRandom nextInteger: 2) + 1 min:
				         anInterval last) max: first.
			aBlock value: first value: last.
			(aDepth > 1 and: [ last - first >= 4 ]) ifTrue: [
					self
						split: (first + 1 to: last - 1)
						into: (aRandom nextInteger: 4) - 1
						depth: aDepth - 1
						random: aRandom
						do: aBlock ].
			position := position + cut ]
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> split: anInterval into: aCount depth: aDepth random: aRandom do: aBlock counter: ignored [
	"Cut anInterval into aCount disjoint pieces separated by gaps of 0 to 2 characters; evaluate aBlock on each piece; each piece strictly larger than 3 characters gets, with a depth left, up to three disjoint children strictly inside it (the first and the last character of the piece stay free)."

	| size cut position |
	aCount < 1 ifTrue: [ ^ self ].
	size := anInterval size.
	cut := size // aCount.
	cut < 1 ifTrue: [ ^ self ].
	position := anInterval first.
	1 to: aCount do: [ :i |
			| first last |
			first := position + (aRandom nextInteger: 3) - 1 max: position.
			last := position + cut - 1 - (aRandom nextInteger: 2) + 1.
			last := (last min: anInterval last) max: first.
			aBlock value: first value: last.
			(aDepth > 1 and: [ last - first >= 4 ]) ifTrue: [
					self
						split: (first + 1 to: last - 1)
						into: (aRandom nextInteger: 4) - 1
						depth: aDepth - 1
						random: aRandom
						do: aBlock
						counter: nil ].
			position := position + cut ]
]

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testAChainOfFramesSharingBoundaryLinesIsOneGroup [
	"A lines 1-4, B lines 4-5, C lines 5-9: A and B share line 4, B and C share line 5."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #A. 1. 35 }.
				          { #B. 36. 45 }.
				          { #C. 46. 85 } }
		          size: 90.
	self assert: (self lineSlotsOf: #A in: layout) equals: '0/1-0/2'.
	self assert: (self lineSlotsOf: #B in: layout) equals: '1/2-0/2'.
	self assert: (self lineSlotsOf: #C in: layout) equals: '1/2-0/1'.
	#( #A #B #C ) do: [ :each |
		self assert: (self groupOf: each in: layout) equals: '1-9' ].
	self deny: (self frameNamed: #A in: layout) sharesFirstLine.
	self assert: (self frameNamed: #A in: layout) sharesLastLine.
	self assert: (self frameNamed: #B in: layout) sharesFirstLine.
	self assert: (self frameNamed: #B in: layout) sharesLastLine.
	self assert: (self frameNamed: #C in: layout) sharesFirstLine.
	self deny: (self frameNamed: #C in: layout) sharesLastLine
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testALoneFrameIsNotGroupedAndHasCountOne [

	| layout frame |
	layout := self layoutOfSpecs: { { #only. 1. 25 } } size: 30.
	frame := self frameNamed: #only in: layout.
	self deny: frame isGrouped.
	self deny: frame sharesFirstLine.
	self deny: frame sharesLastLine.
	self assert: (self lineSlotsOf: #only in: layout) equals: '0/1-0/1'.
	self assert: frame groupFirstLine equals: 1.
	self assert: frame groupLastLine equals: 3
]

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testAMultiLineFrameSharingOnlyItsLastLine [
	"M lines 1-3 and N lines 3-4 share line 3 only: M is whole on lines 1-2 and in the top slice of line 3, N in the bottom one."

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #M. 1. 25 }.
				          { #N. 26. 40 } }
		          size: 40.
	self assert: (self lineSlotsOf: #M in: layout) equals: '0/1-0/2'.
	self assert: (self lineSlotsOf: #N in: layout) equals: '1/2-0/1'.
	self assert: (self groupOf: #M in: layout) equals: '1-4'.
	self assert: (self groupOf: #N in: layout) equals: '1-4'.
	self deny: (self frameNamed: #M in: layout) sharesFirstLine.
	self assert: (self frameNamed: #M in: layout) sharesLastLine.
	self assert: (self frameNamed: #N in: layout) sharesFirstLine.
	self deny: (self frameNamed: #N in: layout) sharesLastLine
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

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxHeightIsNinetyPercentOfTheSlice [

	#( #( 0 1 ) #( 1 1 ) #( 2 1 ) #( 5 4 ) #( 9 8 ) #( 10 9 ) #( 13 11 )
	   #( 16 14 ) #( 21 18 ) #( 40 36 ) #( 100 90 ) ) do: [ :pair |
			self
				assert: (MMCFlameLayout boxHeightOfSlice: pair first)
				equals: pair second ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxesAreAtLeastOnePixelHigh [
	"Even when there are more slices than pixels (slices of 0 or 1 pixel)."

	1 to: 40 do: [ :height |
			1 to: 8 do: [ :count |
					0 to: count - 1 do: [ :slot |
							self assert:
								(self bottomOfSlot: slot count: count height: height)
								- (self topOfSlot: slot count: count height: height) >= 1 ] ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxesAreOrderedTopToBottomNeverOverlapAndStayInTheLine [
	"The first frame is on top (order of the text); the vertical numbers do not depend on the mirroring (only the columns are mirrored)."

	#( 1 2 3 7 13 16 21 40 101 ) do: [ :height |
			1 to: 8 do: [ :count |
					height >= count ifTrue: [
							| boxes |
							boxes := self boxesOfCount: count height: height.
							boxes do: [ :each |
									self assert: each key >= 100.
									self assert: each value <= (100 + height).
									self assert: each value > each key ].
							boxes allButLast
								with: boxes allButFirst
								do: [ :a :b | self assert: a value <= b key ] ] ] ]
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxesOfALineOfFortyPixels [

	self
		assert: (self boxesOfCount: 1 height: 40)
		equals: { (102 -> 138) }.
	self assert: (self boxesOfCount: 2 height: 40) equals: {
			(101 -> 119).
			(121 -> 139) }.
	self assert: (self boxesOfCount: 4 height: 40) equals: {
			(100 -> 109).
			(110 -> 119).
			(120 -> 129).
			(130 -> 139) }.
	self assert: (self boxesOfCount: 5 height: 40) equals: {
			(100 -> 107).
			(108 -> 115).
			(116 -> 123).
			(124 -> 131).
			(132 -> 139) }
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxesOfALineOfSixteenPixels [
	"H = 16, line top 100: 1 frame [1,15), 2 frames [0,7) [8,15), 3 frames [0,4) [5,9) [10,15) (relative to the line top)."

	self
		assert: (self boxesOfCount: 1 height: 16)
		equals: { (101 -> 115) }.
	self assert: (self boxesOfCount: 2 height: 16) equals: {
			(100 -> 107).
			(108 -> 115) }.
	self assert: (self boxesOfCount: 3 height: 16) equals: {
			(100 -> 104).
			(105 -> 109).
			(110 -> 115) }
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxesOfALineOfThirteenPixels [
	"Slices cut at 0, 6, 13 (two) and 0, 4, 8, 13 (three)."

	self
		assert: (self boxesOfCount: 1 height: 13)
		equals: { (101 -> 112) }.
	self assert: (self boxesOfCount: 2 height: 13) equals: {
			(100 -> 105).
			(106 -> 112) }.
	self assert: (self boxesOfCount: 3 height: 13) equals: {
			(100 -> 103).
			(104 -> 107).
			(108 -> 112) }
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testBoxesOfALineOfTwentyOnePixels [
	"Odd slices: two are cut at 0, 10, 21 (10 and 11 pixels), three at 0, 7, 14, 21."

	self
		assert: (self boxesOfCount: 1 height: 21)
		equals: { (101 -> 119) }.
	self assert: (self boxesOfCount: 2 height: 21) equals: {
			(100 -> 109).
			(111 -> 120) }.
	self assert: (self boxesOfCount: 3 height: 21) equals: {
			(100 -> 106).
			(107 -> 113).
			(114 -> 120) }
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testFrameDefaultsToOneSliceAndNoGroup [

	| frame |
	frame := MMCFlameFrame new
		         firstLine: 4;
		         lastLine: 6;
		         yourself.
	self assert: frame firstLineSlot equals: 0.
	self assert: frame firstLineCount equals: 1.
	self assert: frame lastLineSlot equals: 0.
	self assert: frame lastLineCount equals: 1.
	self deny: frame isGrouped.
	self assert: frame groupFirstLine equals: 4.
	self assert: frame groupLastLine equals: 6.
	frame setFirstLineSlot: 1 count: 3.
	frame setLastLineSlot: 2 count: 4.
	frame setGroupFirstLine: 2 lastLine: 8.
	self assert: frame firstLineSlot equals: 1.
	self assert: frame firstLineCount equals: 3.
	self assert: frame lastLineSlot equals: 2.
	self assert: frame lastLineCount equals: 4.
	self assert: frame groupFirstLine equals: 2.
	self assert: frame groupLastLine equals: 8.
	self assert: frame sharesFirstLine.
	self assert: frame sharesLastLine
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testGroupOutlineBoundsEncloseTheWholeLineBand [

	self
		assert: (MMCFlameLayout
				 groupOutlineBoundsLeft: 10
				 width: 13
				 firstLineTop: 20
				 lastLineBottom: 52)
		equals: (10 @ 20 corner: 23 @ 52).
	"Never empty."
	self
		assert: (MMCFlameLayout
				 groupOutlineBoundsLeft: 10
				 width: 0
				 firstLineTop: 20
				 lastLineBottom: 20)
		equals: (10 @ 20 corner: 11 @ 21)
]

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testGroupOutlineDashesOfALargeRectangle [
	"40 x 30: 7 dashes on each horizontal side (x 3, 8 ... 33), 5 on each vertical one (y 3, 8 ... 23), 12 corner pixels; every dash is one pixel thick and stays inside the rectangle."

	| rectangle dashes |
	rectangle := 5 @ 7 corner: 45 @ 37.
	dashes := MMCFlameLayout groupOutlineDashesOf: rectangle.
	self assert: dashes size equals: 7 * 2 + (5 * 2) + 12.
	dashes do: [ :each |
			self assert: (each width = 1 or: [ each height = 1 ]).
			self assert: (rectangle containsRect: each) ].
	self assert:
		(dashes select: [ :each | each height = 1 and: [ each width = 3 ] ])
			size >= 14
]

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testGroupOutlineDashesOfASmallRectangleByHand [
	"Rectangle 0@0 corner: 12@8 (right 11, bottom 7), radius 3: 4 dashes of 3 and 1 pixels on the horizontal sides (x 3 and 8), 2 dashes on the vertical ones (y 3, cut at 5), and the 12 pixels of the corners."

	| dashes |
	dashes := MMCFlameLayout groupOutlineDashesOf: (0 @ 0 corner: 12 @ 8).
	self assert: dashes size equals: 18.
	#( #( 3 0 6 1 ) #( 3 7 6 8 ) #( 8 0 9 1 ) #( 8 7 9 8 ) #( 0 3 1 5 )
	   #( 11 3 12 5 ) ) do: [ :each |
			self assert: (dashes includes:
					 (each first @ each second corner: each third @ each fourth)) ].
	"The corners: the radius of 3 gives a staircase of one pixel per row."
	#( #( 0 2 ) #( 1 1 ) #( 2 0 ) #( 11 2 ) #( 10 1 ) #( 9 0 ) #( 0 5 )
	   #( 1 6 ) #( 2 7 ) #( 11 5 ) #( 10 6 ) #( 9 7 ) ) do: [ :each |
			self assert:
				(dashes includes: (each first @ each second extent: 1 @ 1)) ]
]

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testGroupOutlineDashesStayInsideTinyRectangles [

	#( #( 1 1 ) #( 2 2 ) #( 3 9 ) #( 13 4 ) #( 13 20 ) ) do: [ :size |
			| rectangle |
			rectangle := 10 @ 10 extent: size first @ size second.
			(MMCFlameLayout groupOutlineDashesOf: rectangle) do: [ :each |
					self assert: (each width = 1 or: [ each height = 1 ]).
					self assert: (rectangle containsRect: each) ] ]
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
MMCFlameSubSlotTest >> testRandomLayoutsHaveDisjointBoxesInEveryColumn [
	"300 seeded random forests (disjoint character intervals per level, so per column, as in the real layout) built by the real MMCFlameLayout: for lines of 13, 16, 21 and 40 pixels the boxes (top in the slice of the first line, bottom in the slice of the last line) of the frames of one column never overlap, are at least one pixel high, and stay in the band of their group; the flags of sharing agree with the other frames of the column."

	| random |
	random := Random seed: 7777.
	300 timesRepeat: [
			| layout |
			layout := self
				          layoutOfSpecs: (self randomSpecsFrom: random)
				          size: 100.
			(layout frames groupedBy: [ :each | each column ]) valuesDo: [
					:column |
					column do: [ :a |
							| others |
							others := column reject: [ :each | each == a ].
							self assert:
								(a firstLineSlot between: 0 and: a firstLineCount - 1).
							self assert:
								(a lastLineSlot between: 0 and: a lastLineCount - 1).
							self assert: a groupFirstLine <= a firstLine.
							self assert: a groupLastLine >= a lastLine.
							self
								assert: a sharesFirstLine
								equals: (others anySatisfy: [ :b |
										 b firstLine <= a firstLine and: [
											 b lastLine >= a firstLine ] ]).
							self
								assert: a sharesLastLine
								equals: (others anySatisfy: [ :b |
										 b firstLine <= a lastLine and: [ b lastLine >= a lastLine ] ]).
							self
								assert: a isGrouped
								equals: (others anySatisfy: [ :b | self frame: a touches: b ]).
							#( 13 16 21 40 ) do: [ :height |
									| top bottom |
									top := self topOfFrame: a height: height.
									bottom := self bottomOfFrame: a height: height.
									self assert: bottom - top >= 1.
									self assert: top >= (a groupFirstLine - 1 * height).
									self assert: bottom <= (a groupLastLine * height).
									others do: [ :b |
											| otherTop otherBottom |
											otherTop := self topOfFrame: b height: height.
											otherBottom := self bottomOfFrame: b height: height.
											self assert:
												(bottom <= otherTop or: [ otherBottom <= top ]) ] ] ] ] ]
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testSiblingsOnDifferentLinesAreNotGrouped [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #a. 1. 3 }.
				          { #b. 11. 13 } }
		          size: 20.
	#( #a #b ) do: [ :each |
			self assert: (self lineSlotsOf: each in: layout) equals: '0/1-0/1'.
			self assert: (self groupOf: each in: layout) equals: 'alone' ]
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
MMCFlameSubSlotTest >> testSlicesOfOnePixelHaveBoxesOfOnePixel [
	"A line of 5 pixels cut into 5: one pixel per slice, one pixel per box, tiling the line."

	self assert: (self boxesOfCount: 5 height: 5) equals: {
			(100 -> 101).
			(101 -> 102).
			(102 -> 103).
			(103 -> 104).
			(104 -> 105) }
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> testSlicesTileTheLineExactly [
	"The first slice starts at the line top, the last one ends at its bottom, each one starts after the previous one (integer maths)."

	#( 1 2 3 7 13 16 21 40 101 ) do: [ :height |
			1 to: 8 do: [ :count |
					height >= count ifTrue: [
							self
								assert: (MMCFlameLayout
										 sliceTopOf: 100
										 height: height
										 slot: 0
										 count: count)
								equals: 100.
							self
								assert: (MMCFlameLayout
										 sliceTopOf: 100
										 height: height
										 slot: count
										 count: count)
								equals: 100 + height.
							0 to: count - 1 do: [ :slot |
									self assert: (MMCFlameLayout
											 sliceTopOf: 100
											 height: height
											 slot: slot + 1
											 count: count) > (MMCFlameLayout
											 sliceTopOf: 100
											 height: height
											 slot: slot
											 count: count) ] ] ] ]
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testThreeSiblingsOnOneLineAreStackedInTheTextOrder [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #c. 7. 9 }.
				          { #a. 1. 2 }.
				          { #b. 4. 5 } }
		          size: 10.
	self assert: (self lineSlotsOf: #a in: layout) equals: '0/3-0/3'.
	self assert: (self lineSlotsOf: #b in: layout) equals: '1/3-1/3'.
	self assert: (self lineSlotsOf: #c in: layout) equals: '2/3-2/3'.
	#( #a #b #c ) do: [ :each |
		self assert: (self groupOf: each in: layout) equals: '1-1' ]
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

{ #category : 'tests - lines' }
MMCFlameSubSlotTest >> testTwoSiblingsOnOneLineAreStackedAndGrouped [

	| layout |
	layout := self
		          layoutOfSpecs: {
				          { #a. 1. 3 }.
				          { #b. 4. 6 } }
		          size: 10.
	self assert: (self lineSlotsOf: #a in: layout) equals: '0/2-0/2'.
	self assert: (self lineSlotsOf: #b in: layout) equals: '1/2-1/2'.
	self assert: (self groupOf: #a in: layout) equals: '1-1'.
	self assert: (self groupOf: #b in: layout) equals: '1-1'.
	self assert: (self frameNamed: #a in: layout) sharesFirstLine.
	self assert: (self frameNamed: #b in: layout) sharesLastLine
]

{ #category : 'tests - random' }
MMCFlameSubSlotTest >> topOfFrame: aFrame height: aHeight [
	"Top y of the box of the frame: its slice on its first line (lines of aHeight pixels from 0)."

	^ MMCFlameLayout
		  subBoxTopOf: aFrame firstLine - 1 * aHeight
		  height: aHeight
		  slot: aFrame firstLineSlot
		  count: aFrame firstLineCount
]

{ #category : 'tests - geometry' }
MMCFlameSubSlotTest >> topOfSlot: aSlot count: aCount height: aHeight [
	"Top y of the box of a slice of a line [100, 100 + aHeight)."

	^ MMCFlameLayout
		  subBoxTopOf: 100
		  height: aHeight
		  slot: aSlot
		  count: aCount
]
