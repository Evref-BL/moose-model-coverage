Class {
	#name : 'MMCComparisonViewStateSidesTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'helpers' }
MMCComparisonViewStateSidesTest >> rootClassesOf: aNavigator [

	^ (aNavigator roots collect: [ :each | each class ]) asArray
]

{ #category : 'helpers' }
MMCComparisonViewStateSidesTest >> stateSelecting: aName [
	"A state on the tree comparison with aName selected."

	| state |
	state := MMCComparisonViewState on: self computedTreeComparison.
	state selectFileNamed: aName.
	^ state
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testClearedSelectionGivesNilEverywhere [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self assert: state navigatorA notNil.
	state select: nil.
	self assert: state selectedFile isNil.
	self assert: state navigatorA isNil.
	self assert: state navigatorB isNil.
	self assert: (state geometryB: 14 bandWidth: 5) isNil.
	self assert: state sharedText isNil
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testCoverageOfSideAnswersCoverageOfEachSide [

	| state file |
	state := self stateSelecting: 'a/F1.java'.
	file := state selectedFile.
	self assert: (state coverageOfSide: #A) identicalTo: file coverageA.
	self assert: (state coverageOfSide: #B) identicalTo: file coverageB.
	self deny: file coverageA identicalTo: file coverageB
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testCoverageOfSideIsNilWithoutSelection [

	| state |
	state := MMCComparisonViewState on: self computedTreeComparison.
	self assert: (state coverageOfSide: #A) isNil.
	self assert: (state coverageOfSide: #B) isNil.
	self assert: (state navigatorFor: #A) isNil.
	self assert: state navigatorA isNil.
	self assert: state navigatorB isNil.
	self assert: (state geometryA: 10 bandWidth: 5) isNil.
	self assert: state sharedText isNil.
	self deny: state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testCoverageOfSideWithInvalidSideRaisesAnError [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self should: [ state coverageOfSide: #C ] raise: Error.
	self should: [ state coverageOfSide: nil ] raise: Error
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testGeometryAAndBMatchGeometryFor [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self
		assert: (state geometryA: 20 bandWidth: 4) totalHeight
		closeTo:
		(state geometryFor: #A lineHeight: 20 bandWidth: 4) totalHeight.
	self
		assert: (state geometryB: 20 bandWidth: 4) totalHeight
		closeTo: 20.
	self assert: (state geometryB: 20 bandWidth: 4) bandWidth closeTo: 4.
	self assert: (state geometryA: 20 bandWidth: 4) bandCount equals: 1.
	self assert: (state geometryB: 20 bandWidth: 4) bandCount equals: 1
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testGeometryForInvalidSideRaisesAnError [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self
		should: [ state geometryFor: #C lineHeight: 14 bandWidth: 5 ]
		raise: Error
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testGeometryUsesExplicitLineHeightAndBandWidth [

	| state geometry |
	state := self stateSelecting: 'a/F1.java'.
	geometry := state geometryFor: #B lineHeight: 14 bandWidth: 6.
	self assert: geometry class identicalTo: MMCLayerGeometry.
	self assert: geometry lineCount equals: 1.
	self assert: geometry totalHeight closeTo: 14.
	self assert: geometry bandWidth closeTo: 6
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNavigatorForInvalidSideRaisesAnError [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self should: [ state navigatorFor: #C ] raise: Error
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNavigatorForSideIsTheSameAsNavigatorAAndB [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self assert: (state navigatorFor: #A) identicalTo: state navigatorA.
	self assert: (state navigatorFor: #B) identicalTo: state navigatorB.
	self deny: state navigatorA identicalTo: state navigatorB
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNavigatorsAreCachedPerSelectedFile [

	| state a b |
	state := self stateSelecting: 'a/F1.java'.
	a := state navigatorA.
	b := state navigatorB.
	self assert: state navigatorA identicalTo: a.
	self assert: state navigatorB identicalTo: b
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNavigatorsHaveNoHiddenTypeNorFilter [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	state typeName: 'Method'.
	self assert: state navigatorA hiddenTypeNames isEmpty.
	self assert: state navigatorB hiddenTypeNames isEmpty.
	self assert: state navigatorB nameFilter isNil
		| state navigatorB nameFilter isEmpty.
	self assert: (self rootClassesOf: state navigatorB) size equals: 2
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNavigatorsHaveRootsOfTheirSide [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self
		assert: (self rootClassesOf: state navigatorA)
		equals: { FamixJavaMethod }.
	self assert: (self rootClassesOf: state navigatorB) size equals: 2.
	self assert: (self rootClassesOf: state navigatorB) asSet equals: {
			FamixJavaMethod.
			FamixJavaAttribute } asSet
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNavigatorsUseModelAndCoverageOfTheirSide [

	| state comparison |
	comparison := self computedTreeComparison.
	state := MMCComparisonViewState on: comparison.
	state selectFileNamed: 'a/F1.java'.
	self assert: state navigatorA model identicalTo: comparison modelA.
	self assert: state navigatorB model identicalTo: comparison modelB.
	self
		assert: state navigatorA coverage
		identicalTo: (state coverageOfSide: #A).
	self
		assert: state navigatorB coverage
		identicalTo: (state coverageOfSide: #B)
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testNothingIsAvailableOnIncomparableComparison [

	| state |
	state := MMCComparisonViewState on: self incomparableComparison.
	state selectFileNamed: 'a/F1.java'.
	self assert: state selectedFile isNil.
	self assert: state navigatorA isNil.
	self assert: state navigatorB isNil.
	self assert: (state coverageOfSide: #A) isNil.
	self assert: (state geometryA: 14 bandWidth: 5) isNil.
	self assert: state sharedText isNil.
	self deny: state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testSelectFileInvalidatesNavigatorCaches [

	| state a |
	state := self stateSelecting: 'a/F1.java'.
	a := state navigatorA.
	state selectFile: state selectedFile.
	self deny: state navigatorA identicalTo: a
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testSelectFileNamedInvalidatesNavigatorCaches [

	| state a b |
	state := self stateSelecting: 'a/F1.java'.
	a := state navigatorA.
	b := state navigatorB.
	state selectFileNamed: 'a/F1.java'.
	self deny: state navigatorA identicalTo: a.
	self deny: state navigatorB identicalTo: b.
	state selectFileNamed: 'G.java'.
	self deny: state navigatorA identicalTo: a
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testSelectRowInvalidatesNavigatorCaches [

	| state a b row |
	state := self stateSelecting: 'a/F1.java'.
	a := state navigatorA.
	b := state navigatorB.
	row := state rows detect: [ :each |
		       each fileComparison relativeName = 'G.java' ].
	state select: row.
	self assert: state selectedFile relativeName equals: 'G.java'.
	self deny: state navigatorA identicalTo: a.
	self deny: state navigatorB identicalTo: b
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testSharedTextAndConsistencyOnIdenticalTexts [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self assert: state sharedText equals: 'abcdefghij'.
	self assert: state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testTextsDifferFile [
	"Not comparable: the sides are hidden but sharedText is not guarded by comparability (text of A)."

	| state |
	state := MMCComparisonViewState on: self computedTreeComparison.
	state selectFile: self textsDifferFileComparison.
	self assert: (state coverageOfSide: #A) isNil.
	self assert: (state coverageOfSide: #B) isNil.
	self assert: state sharedText equals: 'abc'.
	self deny: state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testUnreadableFileIsNilOnBothSides [

	| state |
	state := self stateSelecting: 'gone.txt'.
	self assert: (state coverageOfSide: #A) isNil.
	self assert: (state coverageOfSide: #B) isNil.
	self assert: state navigatorA isNil.
	self assert: state navigatorB isNil.
	self assert: (state geometryA: 14 bandWidth: 5) isNil.
	self assert: (state geometryB: 14 bandWidth: 5) isNil.
	self assert: state sharedText isNil.
	self deny: state textsAreConsistent
]

{ #category : 'tests' }
MMCComparisonViewStateSidesTest >> testUnreadableSideMakesFileNotComparableButSharedTextComesFromReadableSide [

	| state |
	state := MMCComparisonViewState on: self computedTreeComparison.
	state selectFile: self unreadableAFileComparison.
	self assert: (state coverageOfSide: #A) isNil.
	self assert: (state coverageOfSide: #B) isNil.
	self assert: (state geometryA: 14 bandWidth: 5) isNil.
	self assert: (state geometryB: 14 bandWidth: 5) isNil.
	self assert: state sharedText equals: 'abc'.
	self deny: state textsAreConsistent
]
