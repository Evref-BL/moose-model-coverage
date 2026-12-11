Class {
	#name : 'MMCComparisonTypeRowTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonTypeRowTest >> rows [

	^ MMCComparisonTypeRow rowsFrom: self computedTypedComparison
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testDivergenceIsTheSumOfOnlyAAndOnlyB [

	self rows do: [ :each |
		self assert: each divergence equals: each onlyA + each onlyB ]
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testEachShareIsAtMostOne [

	self rows do: [ :each | self assert: each share <= 1 ]
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testIdenticalFilesGiveRowsWithoutShare [

	| rows comparison |
	self
		addTypedFile: 'same.txt'
		text: 'abcd'
		regionsA: { {
				FamixJavaClass.
				1.
				4 } }
		regionsB: { {
				FamixJavaClass.
				1.
				4 } }.
	comparison := self comparison.
	comparison computeAll.
	rows := MMCComparisonTypeRow rowsFrom: comparison.
	self assert: rows size equals: 1.
	self assert: rows first divergence equals: 0.
	self assert: rows first share isNil.
	self assert: rows first shareText equals: '-'
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testIncomparableComparisonGivesNoRow [

	self assert:
		(MMCComparisonTypeRow rowsFrom: self incomparableComparison) isEmpty
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testNothingComputedGivesNoRow [

	self addTypedFiles.
	self assert: (MMCComparisonTypeRow rowsFrom: self comparison) isEmpty
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testOnTotalDivergenceMeasuresTheShareAgainstTheGivenTotal [

	| row |
	row := MMCComparisonTypeRow
		       on: self computedTypedComparison typeComparisons first
		       totalDivergence: 14.
	self assert: row typeName equals: 'Class'.
	self assert: row share closeTo: 0.5.
	self assert: row shareText equals: '50.0 %'
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testPrintOnShowsTheTypeName [

	self
		assert: self rows first printString
		equals: 'a MMCComparisonTypeRow(Class)'
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testRowsAreOrderedByDescendingShareThenName [
	"Class and Method tie at 7 of 19 (name order), then Attribute 5, Enum 2, Interface 0."

	self
		assert: (self rows collect: [ :each | each typeName ]) asArray
		equals: #( 'Class' 'Method' 'Attribute' 'Enum' 'Interface' )
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testRowsHoldTheSignificantSizes [

	| rows |
	rows := self rows.
	self
		assert: (rows collect: [ :each | each divergence ]) asArray
		equals: #( 7 7 5 2 0 ).
	self
		assert: (rows collect: [ :each | each onlyA ]) asArray
		equals: #( 5 7 3 0 0 ).
	self
		assert: (rows collect: [ :each | each onlyB ]) asArray
		equals: #( 2 0 2 2 0 ).
	self
		assert: (rows collect: [ :each | each both ]) asArray
		equals: #( 8 6 0 0 0 )
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testShareTexts [

	self
		assert: (self rows collect: [ :each | each shareText ]) asArray
		equals: #( '36.8 %' '36.8 %' '26.3 %' '10.5 %' '0.0 %' )
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testSharesAreRatiosOfTheTotalDivergence [
	"Total significant divergence: 19."

	| rows |
	rows := self rows.
	self assert: (rows at: 1) share closeTo: 7 / 19.
	self assert: (rows at: 3) share closeTo: 5 / 19.
	self assert: (rows at: 4) share closeTo: 2 / 19.
	self assert: (rows at: 5) share closeTo: 0
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testTypeComparisonIsKept [

	| comparison row |
	comparison := self computedTypedComparison.
	row := MMCComparisonTypeRow
		       on: comparison typeComparisons first
		       totalDivergence: 19.
	self assert: row typeComparison typeName equals: 'Class'.
	self assert: row typeName equals: 'Class'
]

{ #category : 'tests' }
MMCComparisonTypeRowTest >> testZeroTotalGivesNoShare [

	| row |
	row := MMCComparisonTypeRow
		       on: self computedTypedComparison typeComparisons first
		       totalDivergence: 0.
	self assert: row share isNil.
	self assert: row shareText equals: '-'
]
