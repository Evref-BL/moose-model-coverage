Class {
	#name : 'MMCLayerComparisonTest',
	#superclass : 'MMCComparisonTestCase',
	#category : 'MooseModelCoverage-Compare-Tests',
	#package : 'MooseModelCoverage-Compare-Tests'
}

{ #category : 'helpers' }
MMCLayerComparisonTest >> layerOfText: aText regionsA: specificationsA regionsB: specificationsB [
	"The MMCLayerComparison of f.txt with typed regions given as { entity class. start. end }."

	self
		addTypedFile: 'f.txt'
		text: aText
		regionsA: specificationsA
		regionsB: specificationsB.
	^ (self comparison fileComparisonFor: 'f.txt') layerComparison
]

{ #category : 'helpers' }
MMCLayerComparisonTest >> rangesOf: anIntervalSet [

	^ anIntervalSet intervals asArray
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testBuildingFromTheProfilesOfTheFileCoverages [
	"The class method gives the same values as the file comparison."

	| c l |
	c := self zoneFileComparison.
	l := MMCLayerComparison
		     profileA: c coverageA layerProfile
		     profileB: c coverageB layerProfile
		     significantSet: c coverageA significantSet.
	self
		assert: (self rangesOf: l fineOnlyBSet)
		equals: (self rangesOf: c layerComparison fineOnlyBSet).
	self assert: l surfaceA equals: 31.
	self assert: l jaccard equals: c layerComparison jaccard
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testCoveredSizes [
	"A covers 1-13 and 20-27 (21 characters), B covers 1-4, 7, 14-19, 22-23, 28 and 33-36 (18)."

	self assert: self zoneLayer coveredSizeA equals: 21.
	self assert: self zoneLayer coveredSizeB equals: 18
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testDisjointLayersHaveAJaccardOfZero [

	| l |
	l := self disjointComparison layerComparison.
	self assert: l jaccard equals: 0.0.
	self assert: l jaccardRaw equals: 0.0
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testEmptyCoverageHasNoDepth [

	| l |
	l := (self
		      fileComparisonOfText: 'abcdef'
		      rangesA: #(  )
		      rangesB: #(  )) layerComparison.
	self assert: l surfaceA equals: 0.
	self assert: l surfaceB equals: 0.
	self assert: l surfaceDelta equals: 0.
	self assert: l maxDepthA equals: 0.
	self assert: l maxDepthDelta equals: 0.
	self assert: l meanDepthA equals: 0.0.
	self assert: l meanCoveredDepthA isNil.
	self assert: l meanCoveredDepthB isNil
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testEmptyFileHasNoLayerComparison [
	"An empty file is not readable for the file coverages: the file comparison is not comparable."

	self assert: self emptyFileComparison state equals: #unreadableBoth.
	self assert: self emptyFileComparison layerComparison isNil
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testEmptyUnionHasAJaccardOfOne [
	"Nothing covered: the union of the fine sets is empty."

	| l |
	l := (self
		      fileComparisonOfText: 'abcdef'
		      rangesA: #(  )
		      rangesB: #(  )) layerComparison.
	self assert: l jaccard equals: 1.0.
	self assert: l jaccardRaw equals: 1.0.
	self assert: l fineSizeA equals: 0.
	self assert: l fineSizeB equals: 0
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testEmptyUnionWithBlankOnlyFineSetsHasASignificantJaccardOfOne [
	"Four blanks, A covers 1-2 and B 2-4: raw fine both 1, only A 1, only B 2; no significant character at all."

	| l |
	l := self blankOnlyComparison layerComparison.
	self
		assert: l significantFineBothSize + l significantFineOnlyASize
			+ l significantFineOnlyBSize
		equals: 0.
	self assert: l jaccard equals: 1.0.
	self assert: l jaccardRaw closeTo: 1 / 4
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testFineBothSetIsTheIntersectionOfTheFineSets [

	self
		assert: (self rangesOf: self zoneLayer fineBothSet)
		equals: { (22 to: 23) }
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testFineOnlyASetIsTheFineSetOfAMinusTheOneOfB [

	self assert: (self rangesOf: self zoneLayer fineOnlyASet) equals: {
			(5 to: 6).
			(20 to: 21).
			(24 to: 27) }
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testFineOnlyBSetIsTheFineSetOfBMinusTheOneOfA [

	self assert: (self rangesOf: self zoneLayer fineOnlyBSet) equals: {
			(1 to: 4).
			(7 to: 7).
			(14 to: 19).
			(28 to: 28).
			(33 to: 36) }
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testFineSetsAreCopies [

	| l |
	l := self zoneLayer.
	self deny: l fineBothSet == l fineBothSet.
	self deny: l fineOnlyASet == l fineOnlyASet.
	self deny: l fineOnlyBSet == l fineOnlyBSet.
	self assert: l fineOnlyASet equals: l fineOnlyASet
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testFineSetsPartitionTheFineSetsOfBothSides [

	| l |
	l := self zoneLayer.
	self assert: (l fineBothSet intersection: l fineOnlyASet) isEmpty.
	self assert: (l fineBothSet intersection: l fineOnlyBSet) isEmpty.
	self assert: (l fineOnlyASet intersection: l fineOnlyBSet) isEmpty
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testIdenticalLayersHaveAJaccardOfOne [

	| l |
	l := self
		     layerOfText: 'abcdef'
		     regionsA: { {
				     FamixJavaClass.
				     1.
				     6 } }
		     regionsB: { {
				     FamixJavaClass.
				     1.
				     6 } }.
	self assert: l jaccard equals: 1.0.
	self assert: l jaccardRaw equals: 1.0.
	self assert: l fineBothSize equals: 6.
	self assert: l fineOnlyASize equals: 0.
	self assert: l fineOnlyBSize equals: 0
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testIncludedLayersJaccard [
	"A has 2-3, B has 1-5: both 2, only B 3."

	| l |
	l := self includedComparison layerComparison.
	self assert: l fineBothSize equals: 2.
	self assert: l fineOnlyASize equals: 0.
	self assert: l fineOnlyBSize equals: 3.
	self assert: l jaccard closeTo: 2 / 5
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testJaccardIsAFloat [

	self assert: self zoneLayer jaccard isFloat.
	self assert: self zoneLayer jaccardRaw isFloat
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testJaccardIsMeasuredInSignificantCharacters [

	self assert: self zoneLayer jaccard closeTo: 2 / 17
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testJaccardRawIsMeasuredInRawCharacters [

	self assert: self zoneLayer jaccardRaw closeTo: 2 / 26
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testMaxDepthDeltaIsBMinusA [

	self assert: self zoneLayer maxDepthDelta equals: -2
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testMaxDepths [
	"A nests a Class, a Method and another Method on 5-6: depth 3."

	self assert: self zoneLayer maxDepthA equals: 3.
	self assert: self zoneLayer maxDepthB equals: 1
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testMeanCoveredDepthsAreSurfacesOverTheCoveredSizes [

	self assert: self zoneLayer meanCoveredDepthA closeTo: 31 / 21.
	self assert: self zoneLayer meanCoveredDepthB closeTo: 1.0
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testMeanDepthsAreSurfacesOverTheTextSize [

	self assert: self zoneLayer meanDepthA closeTo: 31 / 36.
	self assert: self zoneLayer meanDepthB closeTo: 0.5
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testNestedRegionsAddToTheSurfaceAndTheDepth [
	"Same file: A has 6 + 2 = 8 of surface on 6 covered characters, depth 2; B 6."

	| l |
	l := self
		     layerOfText: 'abcdef'
		     regionsA: {
				     {
					     FamixJavaClass.
					     1.
					     6 }.
				     {
					     FamixJavaMethod.
					     2.
					     3 } }
		     regionsB: { {
				     FamixJavaClass.
				     1.
				     6 } }.
	self assert: l surfaceA equals: 8.
	self assert: l surfaceB equals: 6.
	self assert: l surfaceDelta equals: -2.
	self assert: l coveredSizeA equals: 6.
	self assert: l meanCoveredDepthA closeTo: 8 / 6.
	self assert: l meanCoveredDepthB closeTo: 1.0.
	self assert: l maxDepthA equals: 2.
	self assert: l maxDepthB equals: 1.
	self assert: l maxDepthDelta equals: -1
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testNestedRegionsAreNotFine [
	"abcdef: A has a Class on 1-6 containing a Method on 2-3, B a Class on 1-6. A leaf is the Method only: fine A is 2-3, fine B is 1-6."

	| l |
	l := self
		     layerOfText: 'abcdef'
		     regionsA: {
				     {
					     FamixJavaClass.
					     1.
					     6 }.
				     {
					     FamixJavaMethod.
					     2.
					     3 } }
		     regionsB: { {
				     FamixJavaClass.
				     1.
				     6 } }.
	self assert: (self rangesOf: l fineBothSet) equals: { (2 to: 3) }.
	self assert: l fineOnlyASize equals: 0.
	self assert: (self rangesOf: l fineOnlyBSet) equals: {
			(1 to: 1).
			(4 to: 6) }.
	self assert: l jaccard closeTo: 2 / 6
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testOneSidedCoverageHasMeanDepthsOfOneAndZero [
	"a covered by A only: depth 1 on 1 character."

	| l |
	l := self oneCharacterComparison layerComparison.
	self assert: l meanDepthA equals: 1.0.
	self assert: l meanDepthB equals: 0.0.
	self assert: l meanCoveredDepthA equals: 1.0.
	self assert: l meanCoveredDepthB isNil.
	self assert: l surfaceDelta equals: -1
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testPrintString [

	self
		assert: self zoneLayer printString
		equals:
			'MMCLayerComparison(fine jaccard ' , (2 / 17) asFloat printString
			, ')'
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testRawFineSizes [
	"2 both, 8 only A, 16 only B."

	| l |
	l := self zoneLayer.
	self assert: l fineBothSize equals: 2.
	self assert: l fineOnlyASize equals: 8.
	self assert: l fineOnlyBSize equals: 16.
	self assert: l fineSizeA equals: 10.
	self assert: l fineSizeB equals: 18
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testSignificantFineSetsAreCopies [

	| l |
	l := self zoneLayer.
	self deny: l significantFineBothSet == l significantFineBothSet.
	self deny: l significantFineOnlyASet == l significantFineOnlyASet.
	self deny: l significantFineOnlyBSet == l significantFineOnlyBSet
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testSignificantFineSetsDropTheBlanks [
	"Blanks at 6, 24, 28, 33 and 36 among the fine characters."

	| l |
	l := self zoneLayer.
	self
		assert: (self rangesOf: l significantFineBothSet)
		equals: { (22 to: 23) }.
	self assert: (self rangesOf: l significantFineOnlyASet) equals: {
			(5 to: 5).
			(20 to: 21).
			(25 to: 27) }.
	self assert: (self rangesOf: l significantFineOnlyBSet) equals: {
			(1 to: 4).
			(7 to: 7).
			(14 to: 14).
			(17 to: 17).
			(34 to: 35) }
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testSignificantFineSizes [
	"2 both, 6 only A, 9 only B."

	| l |
	l := self zoneLayer.
	self assert: l significantFineBothSize equals: 2.
	self assert: l significantFineOnlyASize equals: 6.
	self assert: l significantFineOnlyBSize equals: 9.
	self assert: l significantFineSizeA equals: 8.
	self assert: l significantFineSizeB equals: 11
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testSizeIsTheSizeOfTheText [

	self assert: self zoneLayer size equals: 36
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testSurfaceDeltaIsBMinusA [

	self assert: self zoneLayer surfaceDelta equals: -13
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testSurfaces [
	"A: 13 + 6 + 2 + 4 + 6 = 31 (every region adds its size); B: 4 + 1 + 6 + 2 + 1 + 4 = 18."

	self assert: self zoneLayer surfaceA equals: 31.
	self assert: self zoneLayer surfaceB equals: 18
]

{ #category : 'tests' }
MMCLayerComparisonTest >> testWhitespaceSignificantAndRawJaccardDiffer [
	"a, space, b, LF, tab, c, CR, LF, d: A covers all, B a, space, b. Raw: both 3, only A 6. Significant (a, b, c, d): both 2, only A 2."

	| l |
	l := self whitespaceComparison layerComparison.
	self assert: l jaccardRaw closeTo: 3 / 9.
	self assert: l jaccard closeTo: 2 / 4
]

{ #category : 'helpers' }
MMCLayerComparisonTest >> zoneLayer [
	"The MMCLayerComparison of the zone fixture. Fine sets (union of the leaf regions): A 5-6, 20-27; B 1-4, 7, 14-19, 22-23, 28, 33-36. Depths of A: 1-2 one, 3-4 two, 5-6 three, 7-8 two, 9-13 one, 20-21 one, 22-23 two, 24-27 one."

	^ self zoneFileComparison layerComparison
]
