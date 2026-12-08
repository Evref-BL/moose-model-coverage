"
Tests of MMCLayerSummary: sums in characters, weighted percentages and means, empty files, no profile, significant figures.
"
Class {
	#name : 'MMCLayerSummaryTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerSummaryTest >> classWithTwoMethodsProfile [
	"100 characters, surface 140, max depth 2, 40 fine characters."

	^ MMCLayerProfile
		  forRegions: {
				  (self regionNamed: 'K' from: 1 to: 100).
				  (self regionNamed: 'M1' from: 11 to: 30).
				  (self regionNamed: 'M2' from: 51 to: 70) }
		  size: 100
		  text: nil
]

{ #category : 'tests' }
MMCLayerSummaryTest >> emptyFileProfile [

	^ MMCLayerProfile forRegions: #(  ) size: 0 text: nil
]

{ #category : 'tests' }
MMCLayerSummaryTest >> nestedProfile [
	"50 characters, 10 covered, surface 15, max depth 2, 5 fine characters."

	^ MMCLayerProfile
		  forRegions: {
				  (self regionNamed: 'A' from: 1 to: 10).
				  (self regionNamed: 'B' from: 6 to: 10) }
		  size: 50
		  text: nil
]

{ #category : 'tests' }
MMCLayerSummaryTest >> regionNamed: aName from: first to: last [

	^ MMCEntityRegion
		  entity: aName
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testBlankTextsOnlyGiveANilSignificantPercentage [

	| summary |
	summary := MMCLayerSummary fromProfiles: { (MMCLayerProfile
			            forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
			            size: 4
			            text: '    ') }.
	self assert: summary significantSize equals: 0.
	self assert: summary fineSignificantPercentage isNil.
	self assert: summary finePercentage closeTo: 75.0
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testEmptyFilesChangeOnlyTheFileCount [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self classWithTwoMethodsProfile.
			           self emptyFileProfile.
			           self emptyFileProfile }.
	self assert: summary fileCount equals: 3.
	self assert: summary size equals: 100.
	self assert: summary totalSurface equals: 140.
	self assert: summary finePercentage closeTo: 40.0.
	self assert: summary meanDepth closeTo: 1.4
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testFilesWithoutRegionDiluteThePercentages [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self classWithTwoMethodsProfile.
			           (MMCLayerProfile forRegions: #(  ) size: 100 text: nil) }.
	self assert: summary fileCount equals: 2.
	self assert: summary size equals: 200.
	self assert: summary finePercentage closeTo: 20.0.
	self assert: summary meanDepth closeTo: 0.7.
	self assert: summary maxDepth equals: 2
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testMaxDepthIsTheGreatestOfTheFiles [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self nestedProfile.
			           self emptyFileProfile } asOrderedCollection.
	self assert: summary maxDepth equals: 2.
	summary := MMCLayerSummary fromProfiles: {
			           self classWithTwoMethodsProfile.
			           (MMCLayerProfile
				            forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
				            size: 5
				            text: nil) }.
	self assert: summary maxDepth equals: 2.
	summary := MMCLayerSummary fromProfiles: { (MMCLayerProfile
			            forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
			            size: 5
			            text: nil) }.
	self assert: summary maxDepth equals: 1
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testNoProfileGivesNilPercentagesAndMeans [

	| summary |
	summary := MMCLayerSummary fromProfiles: #(  ).
	self assert: summary fileCount equals: 0.
	self assert: summary size equals: 0.
	self assert: summary coveredSize equals: 0.
	self assert: summary totalSurface equals: 0.
	self assert: summary maxDepth equals: 0.
	self assert: summary fineCoveredSize equals: 0.
	self assert: summary finePercentage isNil.
	self assert: summary meanDepth isNil.
	self assert: summary fineSignificantPercentage isNil
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testOnlyEmptyFilesGiveNilPercentagesAndMeans [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self emptyFileProfile.
			           self emptyFileProfile }.
	self assert: summary fileCount equals: 2.
	self assert: summary finePercentage isNil.
	self assert: summary meanDepth isNil.
	self assert: summary fineSignificantPercentage isNil
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testPercentagesAndMeansAreWeightedByCharacters [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self classWithTwoMethodsProfile.
			           self nestedProfile }.
	self assert: summary finePercentage closeTo: 30.0.
	self deny: (summary finePercentage closeTo: 25.0).
	self assert: summary meanDepth closeTo: 155 / 150.0.
	self deny: (summary meanDepth closeTo: 1.4 + (15 / 50.0) / 2)
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testProfilesWithoutTextContributeNoSignificantCharacter [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self classWithTwoMethodsProfile.
			           (MMCLayerProfile
				            forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
				            size: 5
				            text: 'ab cd') }.
	self assert: summary significantSize equals: 4.
	self assert: summary fineSignificantCoveredSize equals: 2.
	self assert: summary fineSignificantPercentage closeTo: 50.0
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testSignificantFiguresAreWeightedByCharacters [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           (MMCLayerProfile
				            forRegions: { (self regionNamed: 'A' from: 1 to: 3) }
				            size: 5
				            text: 'ab cd').
			           (MMCLayerProfile
				            forRegions: { (self regionNamed: 'B' from: 1 to: 8) }
				            size: 8
				            text: 'abcdefgh') }.
	self assert: summary significantSize equals: 12.
	self assert: summary fineSignificantCoveredSize equals: 10.
	self
		assert: summary fineSignificantPercentage
		closeTo: 10 * 100.0 / 12
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testSummaryOfOneProfileMatchesTheProfile [

	| profile summary |
	profile := self classWithTwoMethodsProfile.
	summary := MMCLayerSummary fromProfiles: { profile }.
	self assert: summary fileCount equals: 1.
	self assert: summary size equals: profile size.
	self assert: summary coveredSize equals: profile coveredSize.
	self assert: summary totalSurface equals: profile totalSurface.
	self assert: summary maxDepth equals: profile maxDepth.
	self assert: summary fineCoveredSize equals: profile fineCoveredSize.
	self assert: summary finePercentage closeTo: profile finePercentage.
	self assert: summary meanDepth closeTo: profile meanDepth
]

{ #category : 'tests' }
MMCLayerSummaryTest >> testTwoProfilesAreSummedInCharacters [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           self classWithTwoMethodsProfile.
			           self nestedProfile }.
	self assert: summary fileCount equals: 2.
	self assert: summary size equals: 150.
	self assert: summary coveredSize equals: 110.
	self assert: summary totalSurface equals: 155.
	self assert: summary maxDepth equals: 2.
	self assert: summary fineCoveredSize equals: 45
]
