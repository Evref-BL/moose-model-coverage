"
PURE tests (no World, no Morph, no Spec) of MMCCodePanelPresenter class>>normalizeOutlineIntervals:textSize:, the normalisation of the intervals outlined in the code panel. Hand derived cases and seeded random cases compared with a naive set of characters reference.
"
Class {
	#name : 'MMCCodePanelOutlineNormalizationTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCCodePanelOutlineNormalizationTest >> normalize: aCollection [

	^ MMCCodePanelPresenter
		  normalizeOutlineIntervals: aCollection
		  textSize: nil
]

{ #category : 'helpers' }
MMCCodePanelOutlineNormalizationTest >> normalize: aCollection size: aSize [

	^ MMCCodePanelPresenter
		  normalizeOutlineIntervals: aCollection
		  textSize: aSize
]

{ #category : 'helpers' }
MMCCodePanelOutlineNormalizationTest >> referenceOf: aCollection size: aSizeOrNil [
	"Naive reference: the set of the covered characters (Array intervals only, first raised to 1, last lowered to the size), turned back into maximal runs."

	| covered runs |
	covered := Set new.
	aCollection do: [ :each |
			| first last |
			first := each first max: 1.
			last := aSizeOrNil
				        ifNil: [ each last ]
				        ifNotNil: [ each last min: aSizeOrNil ].
			first to: last do: [ :position | covered add: position ] ].
	runs := OrderedCollection new.
	covered asSortedCollection do: [ :position |
			(runs notEmpty and: [ runs last last + 1 = position ])
				ifTrue: [ runs last at: 2 put: position ]
				ifFalse: [
						runs add: {
								position.
								position } ] ].
	^ runs asArray
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testAdjacentIntervalsAreMerged [
	"last + 1 = first: no character between them, one outline."

	self
		assert: (self normalize: #( #( 1 5 ) #( 6 9 ) ))
		equals: #( #( 1 9 ) ).
	self
		assert: (self normalize: #( #( 6 9 ) #( 1 5 ) #( 10 10 ) ))
		equals: #( #( 1 10 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testAssociationsAreNotIntervals [
	"An association has no first/last of integers: it is ignored (only Arrays and Intervals are accepted)."

	self assert: (self normalize: { (1 -> 5) }) equals: #(  ).
	self
		assert: (self normalize: {
					 (1 -> 5).
					 #( 8 9 ) })
		equals: #( #( 8 9 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testClampedIntervalsAreMergedAfterTheClamp [
	"Both end at the size 10 after the clamp: one interval."

	self
		assert:
		(self normalize: #( #( 8 12 ) #( 9 20 ) #( 30 40 ) ) size: 10)
		equals: #( #( 8 10 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testContainedIntervalsAreAbsorbed [

	self
		assert: (self normalize: #( #( 1 10 ) #( 3 4 ) ))
		equals: #( #( 1 10 ) ).
	self
		assert:
		(self normalize: #( #( 3 4 ) #( 1 10 ) #( 10 10 ) #( 1 1 ) ))
		equals: #( #( 1 10 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testDuplicatesAreMerged [

	self
		assert: (self normalize: #( #( 2 4 ) #( 2 4 ) #( 2 4 ) ))
		equals: #( #( 2 4 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testEmptyCollectionAnswersAnEmptyArray [

	self assert: (self normalize: #(  )) equals: #(  ).
	self
		assert: (self normalize: OrderedCollection new size: 10)
		equals: #(  )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testEmptyIntervalsAreDropped [
	"last < first, as an Array or as an empty Interval."

	self assert: (self normalize: #( #( 5 4 ) )) equals: #(  ).
	self assert: (self normalize: { (5 to: 4) }) equals: #(  ).
	self
		assert: (self normalize: #( #( 5 4 ) #( 2 3 ) ))
		equals: #( #( 2 3 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testFirstBelowOneIsRaisedToOne [

	self assert: (self normalize: #( #( -3 4 ) )) equals: #( #( 1 4 ) ).
	self assert: (self normalize: #( #( 0 4 ) )) equals: #( #( 1 4 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testFirstBeyondTheSizeIsDropped [

	self assert: (self normalize: #( #( 11 15 ) ) size: 10) equals: #(  ).
	self
		assert: (self normalize: #( #( 10 15 ) ) size: 10)
		equals: #( #( 10 10 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testIntervalEntirelyBelowOneIsDropped [
	"#(0 0) is raised to #(1 0), empty."

	self assert: (self normalize: #( #( 0 0 ) )) equals: #(  ).
	self assert: (self normalize: #( #( -5 -1 ) )) equals: #(  )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testIntervalObjectsAreAccepted [

	self assert: (self normalize: { (3 to: 6) }) equals: #( #( 3 6 ) ).
	self
		assert: (self normalize: {
					 (3 to: 6).
					 (10 to: 12) })
		equals: #( #( 3 6 ) #( 10 12 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testIntervalsSeparatedByOneCharacterAreNotMerged [

	self
		assert: (self normalize: #( #( 1 5 ) #( 7 9 ) ))
		equals: #( #( 1 5 ) #( 7 9 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testLastBeyondTheSizeIsClamped [

	self
		assert: (self normalize: #( #( 3 20 ) ) size: 10)
		equals: #( #( 3 10 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testNilAnswersAnEmptyArray [

	self assert: (self normalize: nil) equals: #(  ).
	self assert: (self normalize: nil size: 10) equals: #(  )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testNilElementsAreIgnored [

	self
		assert: (self normalize: {
					 nil.
					 #( 2 3 ).
					 nil })
		equals: #( #( 2 3 ) ).
	self assert: (self normalize: { nil. nil }) equals: #(  )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testNoUpperClampWhenTheSizeIsNil [

	self
		assert: (self normalize: #( #( 3 1000000 ) ))
		equals: #( #( 3 1000000 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testNonIntegerIntervalsAreIgnored [
	"A string, a float bound, a non indexable element: only #(7 8) is an interval of integers."

	self
		assert: (self normalize: {
					 { 'a'. 3 }.
					 { 1.5. 4 }.
					 { 2. 3.5 }.
					 'x'.
					 5.
					 #( 7 8 ) })
		equals: #( #( 7 8 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testNormalizingTheResultAgainChangesNothing [

	| once |
	once := self
		        normalize:
		        #( #( 20 25 ) #( 1 5 ) #( 6 7 ) #( 3 3 ) #( 40 50 ) )
		        size: 45.
	self assert: once equals: #( #( 1 7 ) #( 20 25 ) #( 40 45 ) ).
	self assert: (self normalize: once size: 45) equals: once.
	self assert: (self normalize: once) equals: once
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testOverlappingIntervalsAreMerged [

	self
		assert: (self normalize: #( #( 1 5 ) #( 3 8 ) ))
		equals: #( #( 1 8 ) ).
	self
		assert: (self normalize: #( #( 3 8 ) #( 1 5 ) #( 7 9 ) ))
		equals: #( #( 1 9 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testResultIsAnArrayOfTwoElementArrays [

	| result |
	result := self normalize: {
			          (1 to: 3).
			          #( 10 12 ) }.
	self assert: result class equals: Array.
	self assert: result size equals: 2.
	result do: [ :each |
			self assert: each class equals: Array.
			self assert: each size equals: 2 ]
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testSeededRandomCasesMatchTheNaiveCharacterSetReference [

	| random |
	random := Random seed: 20260101.
	1 to: 200 do: [ :round |
			| input size actual expected |
			input := (1 to: (random next * 8) floor + 1) collect: [ :i |
					         | first |
					         first := (random next * 40) floor - 3.
					         {
						         first.
						         (first + (random next * 12) floor - 2) } ].
			size := round even
				        ifTrue: [ nil ]
				        ifFalse: [ (random next * 40) floor ].
			actual := self normalize: input size: size.
			expected := self referenceOf: input size: size.
			self assert: actual = expected description: [
					'round ' , round printString , ' input ' , input printString
					, ' size ' , size printString , ' got ' , actual printString
					, ' expected ' , expected printString ] ]
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testSingleCharacterInterval [

	self assert: (self normalize: #( #( 4 4 ) )) equals: #( #( 4 4 ) ).
	self
		assert: (self normalize: #( #( 4 4 ) #( 6 6 ) ))
		equals: #( #( 4 4 ) #( 6 6 ) ).
	self
		assert: (self normalize: #( #( 4 4 ) #( 5 5 ) #( 6 6 ) ))
		equals: #( #( 4 6 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testSizeZeroDropsEverything [

	self assert: (self normalize: #( #( 1 5 ) ) size: 0) equals: #(  )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testTheInputIsNotModified [

	| input |
	input := {
		         { 1. 5 }.
		         { 6. 9 } }.
	self normalize: input.
	self assert: input equals: #( #( 1 5 ) #( 6 9 ) ).
	self assert: (input first at: 2) equals: 5
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testTouchingAtOneCharacterAreMerged [
	"Sharing the character 5."

	self
		assert: (self normalize: #( #( 1 5 ) #( 5 9 ) ))
		equals: #( #( 1 9 ) )
]

{ #category : 'tests' }
MMCCodePanelOutlineNormalizationTest >> testUnsortedInputIsSorted [

	self
		assert: (self normalize: #( #( 20 25 ) #( 1 3 ) #( 10 12 ) ))
		equals: #( #( 1 3 ) #( 10 12 ) #( 20 25 ) )
]
