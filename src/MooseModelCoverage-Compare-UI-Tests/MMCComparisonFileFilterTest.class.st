Class {
	#name : 'MMCComparisonFileFilterTest',
	#superclass : 'MMCComparisonUITestCase',
	#instVars : [
		'computed'
	],
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonFileFilterTest >> rowNamesOf: aFilter [
	"The comparison is built once by test: the entities must not be added twice."

	computed ifNil: [ computed := self computedTypedComparisonWithGoneFile ].
	^ (self namesOf: (aFilter rowsFrom: computed)) asArray
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testAllModeRanksByDivergenceThenExcludedLast [

	self
		assert: (self rowNamesOf: MMCComparisonFileFilter new)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testDefaultsShowEverything [

	| filter |
	filter := MMCComparisonFileFilter new.
	self assert: filter mode equals: #all.
	self assert: filter nameFragment equals: ''.
	self assert: filter typeName isNil.
	self assert: filter sortColumn isNil.
	self assert: filter ascending
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testDivergentMode [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  mode: #divergent;
					  yourself))
		equals: #( 'f1.txt' 'f2.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testEmptyComparisonGivesNoRow [
	"Comparable (a common file) but nothing computed: no row, with every mode."

	self addTypedFiles.
	#( #all #divergent #identical #excluded ) do: [ :each |
			self assert: (MMCComparisonFileFilter new
					 mode: each;
					 rowsFrom: self comparison) isEmpty ]
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testExcludedMode [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  mode: #excluded;
					  yourself))
		equals: #( 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testIdenticalMode [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  mode: #identical;
					  yourself))
		equals: #( 'f3.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testIncomparableComparisonGivesNoRow [

	self assert:
		(MMCComparisonFileFilter new rowsFrom: self incomparableComparison)
			isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testNameFragmentCombinesWithTheMode [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  mode: #divergent;
					  nameFragment: 'f';
					  yourself))
		equals: #( 'f1.txt' 'f2.txt' ).
	self assert: (self rowNamesOf: (MMCComparisonFileFilter new
				  mode: #identical;
				  nameFragment: 'f1';
				  yourself)) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testNameFragmentIsCaseInsensitive [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  nameFragment: 'F2.TXT';
					  yourself))
		equals: #( 'f2.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testNameFragmentMatchesAnywhereInTheName [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  nameFragment: 'one';
					  yourself))
		equals: #( 'gone.txt' ).
	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  nameFragment: '.txt';
					  yourself)) size
		equals: 4
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testNameFragmentWithoutMatchGivesNoRow [

	self assert: (self rowNamesOf: (MMCComparisonFileFilter new
				  nameFragment: 'zzz';
				  yourself)) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testNilTypeNameRemovesTheTypeFilter [

	| filter |
	filter := MMCComparisonFileFilter new
		          typeName: 'Enum';
		          yourself.
	filter typeName: nil.
	self assert: (self rowNamesOf: filter) size equals: 4
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testNothingComputedGivesNoRow [

	self addTypedFiles.
	self assert:
		(MMCComparisonFileFilter new rowsFrom: self comparison) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testResetSortBringsBackTheRankingOrder [

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #file ascending: false;
		          yourself.
	filter resetSort.
	self assert: filter sortColumn isNil.
	self assert: filter ascending.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testRowsAreFileRows [

	| rows |
	rows := MMCComparisonFileFilter new rowsFrom:
		        self computedTypedComparison.
	self assert:
		(rows allSatisfy: [ :each | each isKindOf: MMCComparisonFileRow ]).
	self assert: rows size equals: 3
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortAppliesAfterTheFilters [

	| filter |
	filter := MMCComparisonFileFilter new
		          mode: #divergent;
		          sortBy: #ratioA ascending: true;
		          yourself.
	self assert: (self rowNamesOf: filter) equals: #( 'f2.txt' 'f1.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByDelta [
	"f1 -24, f2 -10, f3 0."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #delta ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	filter sortBy: #delta ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f3.txt' 'f2.txt' 'f1.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByDepthAAppliesAfterTheModeFilter [

	| filter |
	filter := MMCComparisonFileFilter new
		          mode: #divergent;
		          sortBy: #depthA ascending: true;
		          yourself.
	self assert: (self rowNamesOf: filter) equals: #( 'f2.txt' 'f1.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByDepthAPutsNilLastWhateverTheDirection [
	"Depth A: f1 3, f2 1, f3 2, gone.txt nil."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #depthA ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f2.txt' 'f3.txt' 'f1.txt' 'gone.txt' ).
	filter sortBy: #depthA ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f3.txt' 'f2.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByDepthBIsStableOnTiesAndPutsNilLast [
	"Depth B is 1 for the three readable files (ties kept in ranking order), nil for gone.txt."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #depthB ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	filter sortBy: #depthB ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByDivergence [
	"f3 0, f2 0.5, f1 0.56."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #divergence ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f3.txt' 'f2.txt' 'f1.txt' 'gone.txt' ).
	filter sortBy: #divergence ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByFileAscendingAndDescending [

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #file ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	filter sortBy: #file ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'gone.txt' 'f3.txt' 'f2.txt' 'f1.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByJaccard [
	"f1 0.333, f2 0.375, f3 1.0."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #jaccard ascending: false;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f3.txt' 'f2.txt' 'f1.txt' 'gone.txt' ).
	filter sortBy: #jaccard ascending: true.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByKeepsColumnAndDirection [

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #delta ascending: false;
		          yourself.
	self assert: filter sortColumn equals: #delta.
	self deny: filter ascending
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByRatioAPutsNilLastWhateverTheDirection [

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #ratioA ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f2.txt' 'f1.txt' 'f3.txt' 'gone.txt' ).
	filter sortBy: #ratioA ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f3.txt' 'f1.txt' 'f2.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByRatioB [
	"f1 0.44, f2 0.5, f3 1.0."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #ratioB ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	filter sortBy: #ratioB ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f3.txt' 'f2.txt' 'f1.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortByStateIsStableOnTies [
	"Three files are comparable (ties, kept in ranking order), gone.txt is unreadableBoth."

	| filter |
	filter := MMCComparisonFileFilter new
		          sortBy: #state ascending: true;
		          yourself.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' ).
	filter sortBy: #state ascending: false.
	self
		assert: (self rowNamesOf: filter)
		equals: #( 'gone.txt' 'f1.txt' 'f2.txt' 'f3.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testSortOnAnUnknownColumnKeepsTheRankingOrder [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  sortBy: #unknown ascending: false;
					  yourself))
		equals: #( 'f1.txt' 'f2.txt' 'f3.txt' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterCombinesWithTheModeAndTheName [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  mode: #divergent;
					  typeName: 'Method';
					  nameFragment: 'f2';
					  yourself))
		equals: #( 'f2.txt' ).
	self assert: (self rowNamesOf: (MMCComparisonFileFilter new
				  mode: #identical;
				  typeName: 'Method';
				  yourself)) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterExcludesExcludedFiles [

	self assert: (self rowNamesOf: (MMCComparisonFileFilter new
				  mode: #excluded;
				  typeName: 'Method';
				  yourself)) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterKeepsTheFilesWithADivergenceOnTheType [
	"Method: f1 (7) and f2 (7); f3 has no Method."

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  typeName: 'Method';
					  yourself))
		equals: #( 'f1.txt' 'f2.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterMissGivesNoRow [

	self assert: (self rowNamesOf: (MMCComparisonFileFilter new
				  typeName: 'NoSuchType';
				  yourself)) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterOnATypeWithoutDivergenceGivesNoRow [
	"Interface is in f3 with a divergence of 0."

	self assert: (self rowNamesOf: (MMCComparisonFileFilter new
				  typeName: 'Interface';
				  yourself)) isEmpty
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterOnAttributeKeepsF1AndF2 [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  typeName: 'Attribute';
					  yourself))
		equals: #( 'f1.txt' 'f2.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterOnClassKeepsOnlyF1 [
	"f3 has a Class but no divergence on it."

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  typeName: 'Class';
					  yourself))
		equals: #( 'f1.txt' )
]

{ #category : 'tests' }
MMCComparisonFileFilterTest >> testTypeFilterOnEnumKeepsOnlyF1 [

	self
		assert: (self rowNamesOf: (MMCComparisonFileFilter new
					  typeName: 'Enum';
					  yourself))
		equals: #( 'f1.txt' )
]
