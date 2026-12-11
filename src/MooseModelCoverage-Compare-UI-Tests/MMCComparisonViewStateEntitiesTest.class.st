Class {
	#name : 'MMCComparisonViewStateEntitiesTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'fixtures' }
MMCComparisonViewStateEntitiesTest >> computedMultiRegionComparison [

	| comparison |
	comparison := self comparison.
	comparison computeAll.
	^ comparison
]

{ #category : 'fixtures' }
MMCComparisonViewStateEntitiesTest >> entityNamed: aName in: aState side: aSide [

	^ ((aState coverageOfSide: aSide) regions collect: [ :each |
		   each entity ]) detect: [ :each | each name = aName ]
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> entityOf: aClass in: aState side: aSide [
	"The only entity of aClass among the regions of aSide."

	^ ((aState coverageOfSide: aSide) regions collect: [ :each |
		   each entity ]) detect: [ :each | each class = aClass ]
]

{ #category : 'fixtures' }
MMCComparisonViewStateEntitiesTest >> multiRegionState [
	"m.java (abcdefghij): in A the class M has TWO regions, anchored in the reverse order (7 to: 9 then 1 to: 3, through a multiple file anchor) around the method m (4 to: 5); in B the class M has the single region 2 to: 4."

	| classA leaves multiple |
	self writeText: 'abcdefghij' to: 'm.java'.
	classA := FamixJavaClass new
		          name: 'M';
		          yourself.
	modelA add: classA.
	leaves := #( #( 7 9 ) #( 1 3 ) ) collect: [ :each |
			          | leaf |
			          leaf := FamixJavaIndexedFileAnchor new.
			          leaf fileName: 'm.java'.
			          leaf startPos: each first.
			          leaf endPos: each last.
			          modelA add: leaf.
			          leaf ].
	multiple := FamixTest1MultipleFileAnchor new.
	multiple fileAnchors: leaves asOrderedCollection.
	modelA add: multiple.
	classA sourceAnchor: multiple.
	self
		typedEntityOf: FamixJavaMethod
		on: 'm.java'
		from: 4
		to: 5
		in: modelA.
	self
		typedEntityOf: FamixJavaClass
		on: 'm.java'
		from: 2
		to: 4
		in: modelB.
	^ self
		  stateOn: self computedMultiRegionComparison
		  selecting: 'm.java'
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> nestedState [

	^ self stateOn: self computedNestedComparison selecting: 'n.java'
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> stateOn: aComparison selecting: aName [

	| state |
	state := MMCComparisonViewState on: aComparison.
	state selectFileNamed: aName.
	^ state
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> stateSelecting: aName [

	^ self stateOn: self computedTreeComparison selecting: aName
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityAtEqualSizesLaterRegionWins [

	| state |
	state := self stateSelecting: 'a/b/F2.java'.
	self
		assert: (state entityAt: 2 side: #A) class
		equals: FamixJavaInterface.
	self
		assert: (state entityAt: 2 side: #B) class
		equals: FamixJavaClass
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityAtOnNestedFileSideBHasOnlyTheClass [

	| state |
	state := self nestedState.
	self
		assert: (state entityAt: 4 side: #B) class
		equals: FamixJavaClass.
	self assert: (state entityAt: 11 side: #B) isNil.
	self assert: (state entityAt: 11 side: #A) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityAtOnSideA [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self
		assert: (state entityAt: 5 side: #A) class
		equals: FamixJavaMethod.
	self
		assert: (state entityAt: 6 side: #A) class
		equals: FamixJavaMethod.
	self assert: (state entityAt: 8 side: #A) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityAtOnSideB [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self
		assert: (state entityAt: 2 side: #B) class
		equals: FamixJavaMethod.
	self
		assert: (state entityAt: 1 side: #B) class
		equals: FamixJavaMethod.
	self
		assert: (state entityAt: 3 side: #B) class
		equals: FamixJavaMethod.
	self
		assert: (state entityAt: 8 side: #B) class
		equals: FamixJavaAttribute.
	self
		assert: (state entityAt: 9 side: #B) class
		equals: FamixJavaAttribute
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityAtOutsideRegionsIsNil [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self assert: (state entityAt: 5 side: #B) isNil.
	self assert: (state entityAt: 4 side: #B) isNil.
	self assert: (state entityAt: 7 side: #B) isNil.
	self assert: (state entityAt: 10 side: #B) isNil.
	self assert: (state entityAt: 0 side: #B) isNil.
	self assert: (state entityAt: 100 side: #B) isNil.
	self assert: (state entityAt: 7 side: #A) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityAtPicksInnermostNestedRegion [

	| state |
	state := self nestedState.
	self
		assert: (state entityAt: 1 side: #A) class
		equals: FamixJavaClass.
	self
		assert: (state entityAt: 3 side: #A) class
		equals: FamixJavaMethod.
	self
		assert: (state entityAt: 4 side: #A) class
		equals: FamixJavaAttribute.
	self
		assert: (state entityAt: 5 side: #A) class
		equals: FamixJavaAttribute.
	self
		assert: (state entityAt: 6 side: #A) class
		equals: FamixJavaMethod.
	self
		assert: (state entityAt: 8 side: #A) class
		equals: FamixJavaMethod.
	self assert: (state entityAt: 9 side: #A) class equals: FamixJavaEnum.
	self
		assert: (state entityAt: 10 side: #A) class
		equals: FamixJavaEnum.
	self
		assert: (state entityAt: 2 side: #A) class
		equals: FamixJavaClass
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsAreEmptyForAnEntityWithoutRegionInTheFile [
	"An entity that is not anchored in the selected file (here an entity of no model at all)."

	| state |
	state := self multiRegionState.
	self
		assert: (state entityIntervalsFor: FamixJavaClass new side: #A)
		equals: #(  ).
	self
		assert: (state entityIntervalsFor: FamixJavaClass new side: #B)
		equals: #(  )
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsAreEmptyWithoutSelectedFile [

	| state entity |
	state := self multiRegionState.
	entity := self entityNamed: 'M' in: state side: #A.
	state select: nil.
	self
		assert: (state entityIntervalsFor: entity side: #A)
		equals: #(  ).
	self
		assert: (state entityIntervalsFor: entity side: #B)
		equals: #(  )
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsAreThoseOfTheAskedSide [
	"The class of side B has its own region 2-4 there and none on side A; the class M of side A has none on side B."

	| state classA classB |
	state := self multiRegionState.
	classA := self entityNamed: 'M' in: state side: #A.
	classB := self entityOf: FamixJavaClass in: state side: #B.
	self
		assert: (state entityIntervalsFor: classB side: #B)
		equals: { (2 to: 4) }.
	self
		assert: (state entityIntervalsFor: classB side: #A)
		equals: #(  ).
	self
		assert: (state entityIntervalsFor: classA side: #B)
		equals: #(  ).
	self
		assert: (state entityIntervalsFor: classA side: #A) size
		equals: 2
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsFollowTheSelectedFile [
	"Another selected file (the tree fixture): the entity of the multi region file has no region there."

	| multi entity other |
	multi := self multiRegionState.
	entity := self entityNamed: 'M' in: multi side: #A.
	other := self stateSelecting: 'a/F1.java'.
	self
		assert: (other entityIntervalsFor: entity side: #A)
		equals: #(  )
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsListAllTheRegionsOfTheEntitySorted [
	"M of side A is anchored on 7-9 then 1-3: both regions are answered, sorted by start, in an Array."

	| state intervals |
	state := self multiRegionState.
	intervals := state
		             entityIntervalsFor:
		             (self entityNamed: 'M' in: state side: #A)
		             side: #A.
	self assert: intervals class equals: Array.
	self assert: intervals equals: {
			(1 to: 3).
			(7 to: 9) }
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsOfAnEntityWithASingleRegion [

	| state method |
	state := self multiRegionState.
	method := self entityOf: FamixJavaMethod in: state side: #A.
	self
		assert: (state entityIntervalsFor: method side: #A)
		equals: { (4 to: 5) }
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsOfNilAreEmpty [

	| state |
	state := self multiRegionState.
	self assert: (state entityIntervalsFor: nil side: #A) equals: #(  ).
	self assert: (state entityIntervalsFor: nil side: #B) equals: #(  )
]

{ #category : 'tests - entity intervals' }
MMCComparisonViewStateEntitiesTest >> testEntityIntervalsWithAnInvalidSideRaisesAnError [

	| state entity |
	state := self multiRegionState.
	entity := self entityNamed: 'M' in: state side: #A.
	self
		should: [ state entityIntervalsFor: entity side: #C ]
		raise: Error
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityRegionsInfoIsNilOnTheOtherSide [

	| state method attribute |
	state := self stateSelecting: 'a/F1.java'.
	method := self entityOf: FamixJavaMethod in: state side: #B.
	attribute := self entityOf: FamixJavaAttribute in: state side: #B.
	self assert: (state entityRegionsInfoFor: method side: #A) isNil.
	self assert: (state entityRegionsInfoFor: attribute side: #A) isNil.
	self assert: (state entityRegionsInfoFor: nil side: #A) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityRegionsInfoOfNestedEntities [

	| state |
	state := self nestedState.
	self
		assert: (state
				 entityRegionsInfoFor:
				 (self entityOf: FamixJavaClass in: state side: #A)
				 side: #A)
		equals: (1 to: 10).
	self
		assert: (state
				 entityRegionsInfoFor:
				 (self entityOf: FamixJavaMethod in: state side: #A)
				 side: #A)
		equals: (3 to: 8).
	self
		assert: (state
				 entityRegionsInfoFor:
				 (self entityOf: FamixJavaAttribute in: state side: #A)
				 side: #A)
		equals: (4 to: 5)
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityRegionsInfoOnSideA [

	| state method |
	state := self stateSelecting: 'a/F1.java'.
	method := self entityOf: FamixJavaMethod in: state side: #A.
	self
		assert: (state entityRegionsInfoFor: method side: #A)
		equals: (1 to: 6).
	self assert: (state entityRegionsInfoFor: method side: #B) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityRegionsInfoOnSideB [

	| state method attribute |
	state := self stateSelecting: 'a/F1.java'.
	method := self entityOf: FamixJavaMethod in: state side: #B.
	attribute := self entityOf: FamixJavaAttribute in: state side: #B.
	self
		assert: (state entityRegionsInfoFor: method side: #B)
		equals: (1 to: 3).
	self
		assert: (state entityRegionsInfoFor: attribute side: #B)
		equals: (8 to: 9)
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testEntityRegionsInfoWithInvalidSideRaisesAnError [

	| state |
	state := self stateSelecting: 'a/F1.java'.
	self
		should: [ state entityRegionsInfoFor: nil side: #C ]
		raise: Error.
	self should: [ state entityAt: 1 side: #C ] raise: Error
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testIncomparableComparisonGivesNil [

	| state |
	state := self
		         stateOn: self incomparableComparison
		         selecting: 'a/F1.java'.
	self assert: (state entityAt: 2 side: #A) isNil.
	self assert: (state entityRegionsInfoFor: nil side: #B) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testNoSelectionGivesNil [

	| state method |
	state := self stateSelecting: 'a/F1.java'.
	method := self entityOf: FamixJavaMethod in: state side: #A.
	state select: nil.
	self assert: (state entityAt: 2 side: #A) isNil.
	self assert: (state entityAt: 2 side: #B) isNil.
	self assert: (state entityRegionsInfoFor: method side: #A) isNil
]

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> testUnreadableFileGivesNil [

	| state |
	state := self stateSelecting: 'gone.txt'.
	self assert: (state entityAt: 1 side: #A) isNil.
	self assert: (state entityAt: 1 side: #B) isNil.
	self assert: (state entityRegionsInfoFor: nil side: #A) isNil
]
