Class {
	#name : 'MMCDivergenceZoneTest',
	#superclass : 'MMCComparisonTestCase',
	#instVars : [
		'comparison',
		'fileComparison'
	],
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCDivergenceZoneTest >> otherFileComparison [
	"The file comparison of another file name over the same texts (a new comparison sees the new file)."

	self addZoneFileNamed: 'g.txt'.
	^ self comparison fileComparisonFor: 'g.txt'
]

{ #category : 'helpers' }
MMCDivergenceZoneTest >> setUp [

	super setUp.
	self addZoneFileNamed: 'f.txt'.
	comparison := self comparison.
	fileComparison := comparison fileComparisonFor: 'f.txt'
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testCreationNormalisesTheIntervalAndTheTypeNames [
	"Type names are copied sorted without duplicate."

	| zone |
	zone := MMCDivergenceZone
		        interval: (3 to: 4)
		        side: #onlyA
		        fileComparison: fileComparison
		        typeNames: #( 'B' 'A' 'B' ).
	self assert: zone interval equals: (3 to: 4).
	self assert: zone typeNames equals: #( 'A' 'B' )
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testEqualZonesCanBeFoundInASet [

	self
		assert: (Set withAll: self zones , self zones) size
		equals: self zones size
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testFileComparisonIsTheOwnerOfTheZone [
	"Backreference: the zone answers the very same MMCFileComparison that created it."

	self
		assert: self zones first fileComparison
		identicalTo: fileComparison
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testFirstAndLastLineOfAZoneInOneLine [

	self assert: (self zones at: 4) firstLine equals: 3.
	self assert: (self zones at: 4) lastLine equals: 3
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testFirstAndLastLineOfAZoneSpanningALineBreak [
	"Zone 8-13: g ends line 1 (LF at 9), hij is on line 2."

	self assert: (self zones at: 2) firstLine equals: 1.
	self assert: (self zones at: 2) lastLine equals: 2
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIncludesPositionAtBothBounds [
	"Zone 8-13."

	self assert: ((self zones at: 2) includesPosition: 8).
	self assert: ((self zones at: 2) includesPosition: 13)
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIncludesPositionInsideTheZone [

	self assert: ((self zones at: 2) includesPosition: 10)
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIncludesPositionJustOutsideTheZone [

	self deny: ((self zones at: 2) includesPosition: 7).
	self deny: ((self zones at: 2) includesPosition: 14)
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIncludesPositionRejectsANonInteger [

	self deny: (self zones first includesPosition: nil).
	self deny: (self zones first includesPosition: 5.0)
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIntervalIsTheTrimmedInterval [

	self assert: self zones first interval equals: (5 to: 5).
	self assert: (self zones at: 2) interval equals: (8 to: 13)
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIsOnlyAAndIsOnlyBOfAZoneOfA [

	self assert: self zones first isOnlyA.
	self deny: self zones first isOnlyB
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testIsOnlyAAndIsOnlyBOfAZoneOfB [

	self assert: (self zones at: 3) isOnlyB.
	self deny: (self zones at: 3) isOnlyA
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testLineCountOfAZoneInOneLine [

	self assert: self zones first lineCount equals: 1.
	self assert: (self zones at: 3) lineCount equals: 1
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testLineCountOfAZoneSpanningALineBreak [

	self assert: (self zones at: 2) lineCount equals: 2
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testLinesOfAZoneAfterACrLfBreak [
	"The CR LF at 18-19 ends line 2: the zone 14-17 is on line 2, the zone 20-21 on line 3."

	self assert: (self zones at: 3) firstLine equals: 2.
	self assert: (self zones at: 3) lastLine equals: 2.
	self assert: (self zones at: 4) firstLine equals: 3
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testPrintString [

	self
		assert: self zones first printString
		equals: 'MMCDivergenceZone(#onlyA 5-5)'.
	self
		assert: (self zones at: 2) printString
		equals: 'MMCDivergenceZone(#onlyA 8-13)'.
	self
		assert: (self zones at: 3) printString
		equals: 'MMCDivergenceZone(#onlyB 14-17)'
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testRelativeNameIsTheOneOfTheFile [

	self assert: self zones first relativeName equals: 'f.txt'
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testSideOfAZoneCoveredByAOnly [

	self assert: self zones first side equals: #onlyA
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testSideOfAZoneCoveredByBOnly [

	self assert: (self zones at: 3) side equals: #onlyB
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testSignificantSizeIgnoresTheBlanksInsideTheZone [
	"Zone 3 is k, 2 spaces, l; zone 2 is g, LF, tab, h, i, j."

	self assert: (self zones at: 3) significantSize equals: 2.
	self assert: (self zones at: 2) significantSize equals: 4
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testSignificantSizeOfAOneCharacterZone [

	self assert: self zones first significantSize equals: 1
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testSizeIsTheRawNumberOfCharacters [

	self assert: (self zones at: 2) size equals: 6.
	self assert: (self zones at: 3) size equals: 4
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testSizeOfAOneCharacterZone [

	self assert: self zones first size equals: 1
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTextHasNoLeadingNorTrailingBlank [

	self zones do: [ :each |
			self deny: each text first isSeparator.
			self deny: each text last isSeparator ]
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTextIsReadFromTheTextOfTheFile [

	self assert: self zones first text equals: 'e'.
	self assert: (self zones at: 4) text equals: 'mn'.
	self assert: (self zones at: 5) text equals: 'qrs'
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTextKeepsTheBlanksInsideTheZone [

	self assert: (self zones at: 3) text equals: (String withAll: {
				 $k.
				 Character space.
				 Character space.
				 $l })
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTextOfAZoneSpanningALineBreak [

	self assert: (self zones at: 2) text equals: (String withAll: {
				 $g.
				 Character lf.
				 Character tab.
				 $h.
				 $i.
				 $j })
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTypeNamesAreACopy [

	| zone |
	zone := self zones first.
	zone typeNames at: 1 put: 'Other'.
	self assert: zone typeNames equals: #( 'Class' 'Method' )
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTypeNamesAreSortedWithoutDuplicate [
	"Zone 5-5 is covered in A by a Class and two nested Methods."

	self assert: self zones first typeNames equals: #( 'Class' 'Method' )
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTypeNamesAreStrings [

	self assert:
		(self zones first typeNames allSatisfy: [ :each | each isString ])
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTypeNamesOfAZoneOfAUseTheRegionsOfAOnly [
	"Zone 20-21: only the Method 20-23 of A intersects it (the Attribute 22-27 does not)."

	self assert: (self zones at: 4) typeNames equals: #( 'Method' )
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testTypeNamesOfAZoneOfBAreTheOnesOfTheRegionsOfB [

	self assert: (self zones at: 3) typeNames equals: #( 'Enum' )
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZoneIsEqualToItself [

	self assert: self zones first equals: self zones first
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZoneIsNotEqualToAnotherKindOfObject [

	self deny: self zones first = (5 to: 5).
	self deny: self zones first = nil
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZoneOfTextOutsideTheBasicMultilingualPlaneTextIsMeasuredInCharacters [
	"A covers the UTF-16 units 1-4 (a, the first emoji, b), that is the characters 1-3."

	| zone |
	zone := (self
		         fileComparisonOfText: self emojiText
		         rangesA: { (1 -> 4) }
		         rangesB: #(  )) divergenceZones first.
	self assert: zone interval equals: (1 to: 3).
	self assert: zone size equals: 3.
	self assert: zone significantSize equals: 3.
	self assert: zone text equals: (String withAll: {
				 $a.
				 (Character value: 16r1F600).
				 $b })
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZonesOfDifferentFilesAreDifferent [

	| a b |
	a := self zones first.
	b := MMCDivergenceZone
		     interval: a interval
		     side: a side
		     fileComparison: self otherFileComparison
		     typeNames: a typeNames.
	self deny: a = b
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZonesOfDifferentIntervalsAreDifferent [

	self deny: self zones first = (self zones at: 2)
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZonesOfDifferentSidesAreDifferent [

	| a b |
	a := self zones first.
	b := MMCDivergenceZone
		     interval: a interval
		     side: #onlyB
		     fileComparison: fileComparison
		     typeNames: a typeNames.
	self deny: a = b
]

{ #category : 'tests' }
MMCDivergenceZoneTest >> testZonesWithTheSameIntervalSideAndFileAreEqual [
	"The comparison is recomputed after an invalidation: new objects, equal zones."

	| before after |
	before := self zones first.
	comparison invalidate.
	after := (comparison fileComparisonFor: 'f.txt') divergenceZones
		         first.
	self deny: before fileComparison == after fileComparison.
	self assert: before equals: after.
	self assert: before hash equals: after hash
]

{ #category : 'helpers' }
MMCDivergenceZoneTest >> zones [
	"Zones of the zone fixture: A 5-5, A 8-13, B 14-17, A 20-21, A 25-27, B 34-35."

	^ fileComparison divergenceZones
]
