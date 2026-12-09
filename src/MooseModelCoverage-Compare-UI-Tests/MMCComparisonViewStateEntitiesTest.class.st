Class {
	#name : 'MMCComparisonViewStateEntitiesTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonViewStateEntitiesTest >> entityOf: aClass in: aState side: aSide [
	"The only entity of aClass among the regions of aSide."

	^ ((aState coverageOfSide: aSide) regions collect: [ :each |
		   each entity ]) detect: [ :each | each class = aClass ]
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
