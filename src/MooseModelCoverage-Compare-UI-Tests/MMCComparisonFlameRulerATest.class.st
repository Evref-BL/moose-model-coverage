"
UI-only (not in the CI list, MMCFlameRuler lives in the UI package): MMCComparisonFlameRulerA has its own key; and the Rubric limitation that motivated it (a second ruler of the same key on one text morph is ignored).
"
Class {
	#name : 'MMCComparisonFlameRulerATest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonFlameRulerATest >> testARulerOfTheClassOfModelAIsAddedBesideTheOneOfModelB [
	"The two flames of the comparison: both are kept on the morph thanks to the distinct keys."

	| morph a b |
	World ifNil: [ self skip: 'no world' ].
	morph := RubScrolledTextMorph new.
	a := MMCComparisonFlameRulerA new.
	a mirrored: true.
	b := MMCFlameRuler new.
	morph withRuler: a.
	morph withRuler: b.
	self assert: (morph rulers includes: a).
	self assert: (morph rulers includes: b)
]

{ #category : 'tests' }
MMCComparisonFlameRulerATest >> testASecondRulerOfTheSameClassIsIgnoredByTheTextMorph [
	"Regression guard of the Rubric limitation that motivated MMCComparisonFlameRulerA: withRuler: ignores a ruler whose key is already present on the morph. Unopened morph, no window."

	| morph first second |
	World ifNil: [ self skip: 'no world' ].
	morph := RubScrolledTextMorph new.
	first := MMCFlameRuler new.
	second := MMCFlameRuler new.
	morph withRuler: first.
	morph withRuler: second.
	self
		assert: (morph rulers count: [ :each | each key = #flameDiagram ])
		equals: 1.
	self assert: (morph rulers includes: first).
	self deny: (morph rulers includes: second)
]

{ #category : 'tests' }
MMCComparisonFlameRulerATest >> testIsASubclassOfTheFlameRulerWithoutOwnMethod [

	self
		assert: MMCComparisonFlameRulerA superclass
		equals: MMCFlameRuler.
	self assert: MMCComparisonFlameRulerA new isMirrored not.
	self assert: MMCComparisonFlameRulerA new side equals: #right.
	self assert: MMCComparisonFlameRulerA new level equals: 2.
	self assert: MMCComparisonFlameRulerA selectors isEmpty
]

{ #category : 'tests' }
MMCComparisonFlameRulerATest >> testKeyIsDistinctFromTheKeyOfTheFlameRuler [

	self
		assert: MMCComparisonFlameRulerA key
		equals: #comparisonFlameDiagramA.
	self assert: MMCFlameRuler key equals: #flameDiagram.
	self deny: MMCComparisonFlameRulerA key = MMCFlameRuler key.
	self
		assert: MMCComparisonFlameRulerA new key
		equals: MMCComparisonFlameRulerA key
]

{ #category : 'tests' }
MMCComparisonFlameRulerATest >> testMirroredSideIsLeft [

	| ruler |
	ruler := MMCComparisonFlameRulerA new.
	ruler mirrored: true.
	self assert: ruler isMirrored.
	self assert: ruler side equals: #left.
	self assert: ruler key equals: #comparisonFlameDiagramA
]
