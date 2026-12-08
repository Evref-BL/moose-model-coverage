Class {
	#name : 'MMCFileComparisonZonesTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCFileComparisonZonesTest >> assertNoZoneIn: aFileComparison [

	self assert: aFileComparison divergenceZones isEmpty.
	self assert: aFileComparison onlyAZones isEmpty.
	self assert: aFileComparison onlyBZones isEmpty.
	self assert: (aFileComparison zoneAt: 1) isNil.
	self assert: (aFileComparison nextZoneAfter: 0) isNil.
	self assert: (aFileComparison previousZoneBefore: 10) isNil.
	self assert: (aFileComparison zonesInLines: 1 to: 5) isEmpty.
	self assert: aFileComparison significantDivergenceZoneCount equals: 0
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testAdjacentZonesOfBothSidesStayDistinct [
	"The A zone 8-13 ends where the B zone 14-17 starts."

	| zones |
	zones := self zoneFixture divergenceZones.
	self
		assert: (zones at: 2) interval last + 1
		equals: (zones at: 3) interval first.
	self assert: (zones at: 2) isOnlyA.
	self assert: (zones at: 3) isOnlyB
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testBlankOnlyIntervalGivesNoZone [
	"a, 3 spaces, b: A covers the spaces only."

	| c |
	c := self
		     fileComparisonOfText: 'a   b'
		     rangesA: { (2 -> 4) }
		     rangesB: #(  ).
	self assert: c divergenceZones isEmpty.
	self assert: c divergenceZoneCount equals: 1
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testBlankOnlyIntervalNextToANonBlankOneIsDropped [
	"The tab at 28 is covered by B only, right after the onlyA 24-27: only one zone remains there."

	self assert: (self zoneFixture zoneAt: 28) isNil.
	self
		assert: (self zoneFixture zoneAt: 27) interval
		equals: (25 to: 27)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testBlankOnlyIntervalsOfBothSidesGiveNoZone [
	"Four blank characters: onlyA 1, onlyB 3-4."

	| c |
	c := self blankOnlyComparison.
	self assert: c divergenceZoneCount equals: 2.
	self assert: c divergenceZones isEmpty.
	self assert: c significantDivergenceZoneCount equals: 0
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testBlanksInsideAZoneAreKept [
	"Whitespace fixture: A covers all, B covers a, space, b; the onlyA raw 4-9 (LF tab c CR LF d) becomes 6-9."

	| zone |
	zone := self whitespaceComparison divergenceZones first.
	self assert: zone interval equals: (6 to: 9).
	self assert: zone text equals: (String withAll: {
				 $c.
				 Character cr.
				 Character lf.
				 $d })
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDifferentTextsGiveNoZone [

	| c |
	c := self
		     fileComparisonOfText: 'abc'
		     ranges: { (1 -> 2) }
		     andText: 'abd'
		     ranges: { (2 -> 3) }.
	self assert: c state equals: #textsDiffer.
	self assertNoZoneIn: c
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDisjointCoveragesGiveOneZonePerSide [

	self
		assert: (self disjointComparison divergenceZones collect: [ :each |
				 each side -> each interval ])
		equals: {
				(#onlyA -> (1 to: 2)).
				(#onlyB -> (5 to: 6)) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZoneCountStaysTheRawIntervalCount [
	"Raw intervals: 4 of onlyA and 3 of onlyB, the blank-only one included."

	self assert: self zoneFixture divergenceZoneCount equals: 7
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesAnswerAFreshCollectionEachTime [
	"Modifying the answer does not alter the cache."

	| c first |
	c := self zoneFixture.
	first := c divergenceZones.
	first at: 1 put: nil.
	self assert: c divergenceZones first isNotNil.
	self assert: c divergenceZones size equals: 6
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesAreCachedByTheirObjects [
	"The second answer holds the same zone objects."

	| c first second |
	c := self zoneFixture.
	first := c divergenceZones.
	second := c divergenceZones.
	self assert: second size equals: first size.
	first with: second do: [ :a :b | self assert: a identicalTo: b ]
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesAreFilledByTheFirstRequest [

	| c |
	c := self zoneFixture.
	c divergenceZones.
	self assert: (c instVarNamed: 'divergenceZones') isNotNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesAreNotComputedAtCreation [

	self assert: (self zoneFixture instVarNamed: 'divergenceZones') isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesAreSortedByStart [

	| starts |
	starts := self zoneFixture divergenceZones collect: [ :each |
		          each interval first ].
	self assert: starts equals: starts asSortedCollection asArray
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesDoNotOverlap [

	| zones |
	zones := self zoneFixture divergenceZones.
	1 to: zones size - 1 do: [ :i |
			self assert:
				(zones at: i) interval last < (zones at: i + 1) interval first ]
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesInterleaveBothSides [

	self
		assert:
		(self zoneFixture divergenceZones collect: [ :each | each side ])
		equals: #( #onlyA #onlyA #onlyB #onlyA #onlyA #onlyB )
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testDivergenceZonesOfTheZoneFixture [
	"Raw onlyA 5-6, 8-13, 20-21, 24-27 and onlyB 14-19, 28, 33-36, trimmed of their blanks; the blank-only 28 is dropped."

	self
		assert: (self zoneFixture divergenceZones collect: [ :each |
				 each side -> each interval ])
		equals: {
				(#onlyA -> (5 to: 5)).
				(#onlyA -> (8 to: 13)).
				(#onlyB -> (14 to: 17)).
				(#onlyA -> (20 to: 21)).
				(#onlyA -> (25 to: 27)).
				(#onlyB -> (34 to: 35)) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testEmptyFileHasNoZone [

	self assert: self emptyFileComparison divergenceZones isEmpty
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testIdenticalCoveragesHaveNoZone [

	self assert: self identicalComparison divergenceZones isEmpty.
	self assert: self fullCoverageComparison divergenceZones isEmpty
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testIncludedCoverageGivesOnlyTheExtraPart [
	"B covers 1-5, A covers 2-3: onlyB 1 and 4-5."

	self
		assert: (self includedComparison divergenceZones collect: [ :each |
				 each interval ])
		equals: {
				(1 to: 1).
				(4 to: 5) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testInvalidatedComparisonHasNoCachedZones [
	"Zones live in the discarded file comparisons: after invalidate, a new file comparison holds new zone objects with the same values."

	| comparison first second |
	self addZoneFileNamed: 'f.txt'.
	comparison := self comparison.
	first := (comparison fileComparisonFor: 'f.txt') divergenceZones.
	comparison invalidate.
	second := (comparison fileComparisonFor: 'f.txt') divergenceZones.
	self assert: second equals: first.
	self deny: second first identicalTo: first first
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testLeadingCarriageReturnIsTrimmed [

	| zones |
	zones := (self
		          fileComparisonOfText: (String withAll: {
					           Character cr.
					           $a.
					           $b })
		          rangesA: { (1 -> 3) }
		          rangesB: #(  )) divergenceZones.
	self assert: zones first interval equals: (2 to: 3)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testLeadingLineFeedAndTabAreTrimmed [
	"LF tab a b: A covers everything."

	| zones |
	zones := (self
		          fileComparisonOfText: (String withAll: {
					           Character lf.
					           Character tab.
					           $a.
					           $b })
		          rangesA: { (1 -> 4) }
		          rangesB: #(  )) divergenceZones.
	self assert: zones size equals: 1.
	self assert: zones first interval equals: (3 to: 4)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testLeadingSpaceAndTrailingTabAreTrimmed [
	"Raw onlyB 33-36 is space, x, y, tab."

	self
		assert: (self zoneFixture zoneAt: 34) interval
		equals: (34 to: 35)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testLeadingSpaceIsTrimmed [
	"Raw onlyA 24-27 starts with a space."

	self
		assert: (self zoneFixture zoneAt: 25) interval
		equals: (25 to: 27)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNavigationMessagesAreConsistentWithTheCachedZones [
	"zoneAt:, nextZoneAfter: and previousZoneBefore: answer zones of divergenceZones."

	| c |
	c := self zoneFixture.
	self assert: (c zoneAt: 9) identicalTo: (c divergenceZones at: 2).
	self
		assert: (c nextZoneAfter: 9)
		identicalTo: (c divergenceZones at: 3).
	self
		assert: (c previousZoneBefore: 9)
		identicalTo: (c divergenceZones at: 1)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNextZoneAfterANegativeOrNullPositionIsTheFirstZone [

	self
		assert: (self zoneFixture nextZoneAfter: 0) interval
		equals: (5 to: 5).
	self
		assert: (self zoneFixture nextZoneAfter: -4) interval
		equals: (5 to: 5)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNextZoneAfterAPositionInsideAZoneIsTheFollowingZone [

	self
		assert: (self zoneFixture nextZoneAfter: 10) interval
		equals: (14 to: 17)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNextZoneAfterBetweenTwoZones [

	self
		assert: (self zoneFixture nextZoneAfter: 18) interval
		equals: (20 to: 21)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNextZoneAfterIsStrictlyAfterThePosition [
	"A zone starting at the position is not after it."

	self
		assert: (self zoneFixture nextZoneAfter: 4) interval
		equals: (5 to: 5).
	self
		assert: (self zoneFixture nextZoneAfter: 5) interval
		equals: (8 to: 13)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNextZoneAfterTheLastZoneStartIsNil [
	"The last zone starts at 34."

	self assert: (self zoneFixture nextZoneAfter: 34) isNil.
	self assert: (self zoneFixture nextZoneAfter: 100) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNextZoneAfterTheStartOfTheLastZoneButBeforeItsStart [

	self
		assert: (self zoneFixture nextZoneAfter: 33) interval
		equals: (34 to: 35)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testNothingCoveredHasNoZone [

	self assert: self emptyCoverageComparison divergenceZones isEmpty
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testOnlyAAndOnlyBZonesPartitionTheZones [

	| c |
	c := self zoneFixture.
	self
		assert: c onlyAZones size + c onlyBZones size
		equals: c divergenceZones size
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testOnlyAZonesAreTheZonesOfA [

	self
		assert:
		(self zoneFixture onlyAZones collect: [ :each | each interval ])
		equals: {
				(5 to: 5).
				(8 to: 13).
				(20 to: 21).
				(25 to: 27) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testOnlyBZonesAreTheZonesOfB [

	self
		assert:
		(self zoneFixture onlyBZones collect: [ :each | each interval ])
		equals: {
				(14 to: 17).
				(34 to: 35) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testPreviousZoneBeforeAPositionInsideAZoneIsThePrecedingZone [

	self
		assert: (self zoneFixture previousZoneBefore: 10) interval
		equals: (5 to: 5)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testPreviousZoneBeforeIsStrictlyBeforeThePosition [
	"A zone ending at the position is not before it."

	self
		assert: (self zoneFixture previousZoneBefore: 6) interval
		equals: (5 to: 5).
	self
		assert: (self zoneFixture previousZoneBefore: 13) interval
		equals: (5 to: 5)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testPreviousZoneBeforeTheEndOfTheText [

	self
		assert: (self zoneFixture previousZoneBefore: 36) interval
		equals: (34 to: 35).
	self
		assert: (self zoneFixture previousZoneBefore: 100) interval
		equals: (34 to: 35)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testPreviousZoneBeforeTheFirstZoneIsNil [

	self assert: (self zoneFixture previousZoneBefore: 5) isNil.
	self assert: (self zoneFixture previousZoneBefore: 1) isNil.
	self assert: (self zoneFixture previousZoneBefore: 0) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testPreviousZoneBeforeTheLastZoneEnd [

	self
		assert: (self zoneFixture previousZoneBefore: 35) interval
		equals: (25 to: 27)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testSignificantDivergenceZoneCountIsTheNumberOfZones [

	| c |
	c := self zoneFixture.
	self assert: c significantDivergenceZoneCount equals: 6.
	self
		assert: c significantDivergenceZoneCount
		equals: c divergenceZones size
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testTrailingCrLfAreTrimmed [
	"Raw onlyB 14-19 ends with CR LF."

	self
		assert: (self zoneFixture zoneAt: 14) interval
		equals: (14 to: 17)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testTrailingTabCarriageReturnAndLineFeedAreTrimmed [

	| zones |
	zones := (self
		          fileComparisonOfText: (String withAll: {
					           $a.
					           $b.
					           Character tab.
					           Character cr.
					           Character lf })
		          rangesA: { (1 -> 5) }
		          rangesB: #(  )) divergenceZones.
	self assert: zones first interval equals: (1 to: 2)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testUnreadableAGivesNoZone [

	| c |
	c := self
		     fileComparisonOfText: nil
		     ranges: #(  )
		     andText: 'abc'
		     ranges: { (1 -> 2) }.
	self assert: c state equals: #unreadableA.
	self assertNoZoneIn: c
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testUnreadableBothGivesNoZone [

	| c |
	c := self
		     fileComparisonOfText: nil
		     ranges: #(  )
		     andText: nil
		     ranges: #(  ).
	self assert: c state equals: #unreadableBoth.
	self assertNoZoneIn: c
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testUnreadableSideGivesNoZone [

	| c |
	c := self
		     fileComparisonOfText: 'abc'
		     ranges: { (1 -> 2) }
		     andText: nil
		     ranges: #(  ).
	self assert: c state equals: #unreadableB.
	self assertNoZoneIn: c
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testWhitespaceDifferencesAloneGiveNoZone [
	"a, space, b: A covers everything, B covers a and b only: the only difference is the space."

	| c |
	c := self
		     fileComparisonOfText: (String withAll: {
					      $a.
					      Character space.
					      $b })
		     rangesA: { (1 -> 3) }
		     rangesB: {
				     (1 -> 1).
				     (3 -> 3) }.
	self assert: c divergenceSize equals: 1.
	self assert: c divergenceZones isEmpty
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtACharacterCoveredByNoneIsNil [

	self assert: (self zoneFixture zoneAt: 30) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtACommonCharacterIsNil [

	self assert: (self zoneFixture zoneAt: 3) isNil.
	self assert: (self zoneFixture zoneAt: 22) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtATrimmedBlankIsNil [
	"6 is the space trimmed from the raw interval 5-6, 36 the trailing tab."

	self assert: (self zoneFixture zoneAt: 6) isNil.
	self assert: (self zoneFixture zoneAt: 36) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtInsideAZone [

	self
		assert: (self zoneFixture zoneAt: 10) interval
		equals: (8 to: 13)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtNilIsNil [

	self assert: (self zoneFixture zoneAt: nil) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtOutsideTheTextIsNil [

	self assert: (self zoneFixture zoneAt: 0) isNil.
	self assert: (self zoneFixture zoneAt: 37) isNil.
	self assert: (self zoneFixture zoneAt: -3) isNil
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtTheEndOfAZone [

	| c |
	c := self zoneFixture.
	self assert: (c zoneAt: 13) interval equals: (8 to: 13).
	self assert: (c zoneAt: 35) interval equals: (34 to: 35)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtTheFirstPositionOfTheNextAdjacentZone [
	"13 belongs to the A zone, 14 to the B zone."

	| c |
	c := self zoneFixture.
	self assert: (c zoneAt: 13) isOnlyA.
	self assert: (c zoneAt: 14) isOnlyB
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneAtTheStartOfAZone [

	| c |
	c := self zoneFixture.
	self assert: (c zoneAt: 8) interval equals: (8 to: 13).
	self assert: (c zoneAt: 20) interval equals: (20 to: 21)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneContainingAnAstralCharacterHasItsSizeInCharacters [
	"The units 2-3 are the single emoji character 2; A covers it alone."

	| zone |
	zone := (self
		         fileComparisonOfText: self emojiText
		         rangesA: { (2 -> 3) }
		         rangesB: #(  )) divergenceZones first.
	self assert: zone interval equals: (2 to: 2).
	self assert: zone size equals: 1.
	self
		assert: zone text
		equals: (String with: (Character value: 16r1F600))
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneOfASingleCharacter [
	"Raw onlyA 5-6 is e and a space."

	| zone |
	zone := self zoneFixture zoneAt: 5.
	self assert: zone interval equals: (5 to: 5).
	self assert: zone size equals: 1.
	self assert: zone text equals: 'e'
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneOfAWholeFileCoveredByOneSide [

	| zones |
	zones := (self
		          fileComparisonOfText: 'abcdef'
		          rangesA: { (1 -> 6) }
		          rangesB: #(  )) divergenceZones.
	self assert: zones size equals: 1.
	self assert: zones first interval equals: (1 to: 6)
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZoneOfOneCharacterFile [
	"a, covered by A only."

	| zones |
	zones := self oneCharacterComparison divergenceZones.
	self assert: zones size equals: 1.
	self assert: zones first interval equals: (1 to: 1).
	self assert: zones first isOnlyA
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesAreTrimmedOfLeadingAndTrailingBlanks [

	self zoneFixture divergenceZones do: [ :each |
			self deny: each text first isSeparator.
			self deny: each text last isSeparator ]
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesBelongToTheirFileComparison [

	| c |
	c := self zoneFixture.
	c divergenceZones do: [ :each |
			self assert: each fileComparison identicalTo: c.
			self assert: each relativeName equals: 'f.txt' ]
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInAllLinesAreAllTheZones [

	self
		assert: (self zoneFixture zonesInLines: 1 to: 3)
		equals: self zoneFixture divergenceZones
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLastLine [

	self
		assert:
			((self zoneFixture zonesInLines: 3 to: 3) collect: [ :each |
				 each interval ])
		equals: {
				(20 to: 21).
				(25 to: 27).
				(34 to: 35) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesAreInIncreasingOrder [

	| zones |
	zones := self zoneFixture zonesInLines: 1 to: 3.
	self
		assert: (zones collect: [ :each | each interval first ])
		equals: #( 5 8 14 20 25 34 )
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesBeforeTheFirstLineAreTheOnesOfTheFirstLines [

	self assert: (self zoneFixture zonesInLines: -2 to: 1) size equals: 2
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesBeyondTheTextAreEmpty [

	self assert: (self zoneFixture zonesInLines: 4 to: 9) isEmpty
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesIncludeTheZonesSpanningTheBoundary [

	self
		assert:
			((self zoneFixture zonesInLines: 2 to: 2) collect: [ :each |
				 each interval ])
		equals: {
				(8 to: 13).
				(14 to: 17) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesOfALargerRangeStopAtTheText [

	self assert: (self zoneFixture zonesInLines: 3 to: 99) size equals: 3
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesOfASingleLine [
	"Lines: 1 is 1-9, 2 is 10-19, 3 is 20-36. The zone 8-13 spans lines 1 and 2."

	self
		assert:
			((self zoneFixture zonesInLines: 1 to: 1) collect: [ :each |
				 each interval ])
		equals: {
				(5 to: 5).
				(8 to: 13) }
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesInLinesOfAnInvertedRangeAreEmpty [

	self assert: (self zoneFixture zonesInLines: 3 to: 1) isEmpty
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesOfTextOutsideTheBasicMultilingualPlane [
	"Units 1-3 are the characters a and the first emoji for A; units 2-4 the first emoji and b for B: onlyA is a, onlyB is b."

	| zones |
	zones := (self
		          fileComparisonOfText: self emojiText
		          rangesA: { (1 -> 3) }
		          rangesB: { (2 -> 4) }) divergenceZones.
	self
		assert: (zones collect: [ :each | each side -> each interval ])
		equals: {
				(#onlyA -> (1 to: 1)).
				(#onlyB -> (3 to: 3)) }.
	self assert: zones first text equals: 'a'.
	self assert: zones last text equals: 'b'
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesSignificantSizeAddsUpToTheSignificantDivergence [
	"Trimming only removes blanks: the significant characters of the zones are exactly the significant divergence."

	| c |
	c := self zoneFixture.
	self
		assert: (c divergenceZones
				 inject: 0
				 into: [ :sum :each | sum + each significantSize ])
		equals: 14.
	self assert: c significantDivergenceSize equals: 14
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesSizeIsNotMoreThanTheRawDivergence [

	| c |
	c := self zoneFixture.
	self
		assert:
		(c divergenceZones inject: 0 into: [ :sum :each | sum + each size ])
		equals: 18.
	self assert: c divergenceSize equals: 25.
	self assert:
		(c divergenceZones inject: 0 into: [ :sum :each | sum + each size ])
		<= c divergenceSize
]

{ #category : 'tests' }
MMCFileComparisonZonesTest >> testZonesSizeIsNotMoreThanTheRawDivergenceOnEverySample [

	self allSampleComparisons do: [ :each |
			self assert:
				(each divergenceZones
					 inject: 0
					 into: [ :sum :zone | sum + zone size ]) <= each divergenceSize.
			self
				assert: (each divergenceZones
						 inject: 0
						 into: [ :sum :zone | sum + zone significantSize ])
				equals: each significantDivergenceSize ]
]

{ #category : 'helpers' }
MMCFileComparisonZonesTest >> zoneFixture [
	"A new MMCFileComparison of the zone fixture (f.txt): zones A 5-5, A 8-13, B 14-17, A 20-21, A 25-27, B 34-35."

	^ self zoneFileComparison
]
