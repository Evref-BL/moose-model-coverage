"
Pure tests (no World, no Spec) of MMCComparisonFileNode: tree building, names, aggregated depths and sorting.
"
Class {
	#name : 'MMCComparisonFileNodeTest',
	#superclass : 'MMCComparisonUITestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'helpers' }
MMCComparisonFileNodeTest >> leafNamesOf: someNodes [

	^ (someNodes collect: [ :each | each name ]) asArray
]

{ #category : 'helpers' }
MMCComparisonFileNodeTest >> rootsOf: someRows sortedBy: aColumn ascending: aBoolean [

	^ MMCComparisonFileNode
		  rootsFrom: someRows
		  sortedBy: aColumn
		  ascending: aBoolean
]

{ #category : 'helpers' }
MMCComparisonFileNodeTest >> stub: aName a: depthA b: depthB [

	^ MMCComparisonFileRowStub named: aName depthA: depthA depthB: depthB
]

{ #category : 'helpers' }
MMCComparisonFileNodeTest >> stubs: someNames [

	^ someNames collect: [ :each | self stub: each a: nil b: nil ]
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testAddRowWithoutSegmentsAddsNothingAndFolderNamedIsCreatedOnce [

	| top sub |
	top := MMCComparisonFileNode named: '' row: nil.
	top addRow: (self stub: 'x' a: 1 b: 1) segments: #(  ).
	self assert: top children isEmpty.
	sub := top folderNamed: 'd'.
	self assert: (top folderNamed: 'd') == sub.
	self assert: top children size equals: 1.
	self assert: sub parent == top
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testDeepNestingBuildsOneFolderPerLevel [

	| roots node |
	roots := MMCComparisonFileNode rootsFrom:
		         (self stubs: #( 'a/b/c/d/e/f.txt' )).
	node := roots first.
	#( 'a' 'a/b' 'a/b/c' 'a/b/c/d' 'a/b/c/d/e' ) do: [ :path |
			self assert: node relativeName equals: path.
			self assert: node isFolder.
			node := node children first ].
	self assert: node isFile.
	self assert: node name equals: 'f.txt'.
	self assert: node relativeName equals: 'a/b/c/d/e/f.txt'.
	self assert: roots size equals: 1.
	self assert: roots first files size equals: 1
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testDefaultOrderPutsFoldersFirstByNameThenFilesInIncomingOrder [

	| roots |
	roots := MMCComparisonFileNode rootsFrom:
		         (self stubs: #( 'z.txt' 'b/x.txt' 'A/y.txt' 'm.txt' )).
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'A' 'b' 'z.txt' 'm.txt' )
]

{ #category : 'tests - depths' }
MMCComparisonFileNodeTest >> testDepthsOfTheTreeFixtureByHand [
	"F1 1/1, F2 2/1, G 1/1, gone.txt nil/nil; folders b 2/1 and a max(F1, b) = 2/1."

	| roots |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	self assert: (roots first nodeNamed: 'a') depthA equals: 2.
	self assert: (roots first nodeNamed: 'a') depthB equals: 1.
	self assert: (roots first nodeNamed: 'a/b') depthA equals: 2.
	self assert: (roots first nodeNamed: 'a/b') depthB equals: 1.
	self
		assert: (roots first fileNodeNamed: 'a/F1.java') depthA
		equals: 1.
	self assert: (roots at: 2) depthA equals: 1.
	self assert: (roots at: 3) depthA isNil.
	self assert: ((roots at: 3) textFor: #depthB) equals: '-'
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testEmptyRowsGiveEmptyRoots [

	self assert: (MMCComparisonFileNode rootsFrom: #(  )) isEmpty.
	self assert:
		(self rootsOf: #(  ) sortedBy: #depthA ascending: false) isEmpty
]

{ #category : 'tests - depths' }
MMCComparisonFileNodeTest >> testFileDepthsAreTheOnesOfItsRow [

	| node |
	node := (MMCComparisonFileNode rootsFrom:
		         { (self stub: 'x.txt' a: 4 b: 7) }) first.
	self assert: node depthA equals: 4.
	self assert: node depthB equals: 7.
	self assert: (node textFor: #depthA) equals: '4'.
	self assert: (node textFor: #depthB) equals: '7'
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testFileNodeNamedAndNodeNamedAnswerNilWhenAbsent [

	| root |
	root := (MMCComparisonFileNode rootsFrom: self treeStubs) first.
	self
		assert: (root fileNodeNamed: 'a/F1.java') relativeName
		equals: 'a/F1.java'.
	self assert: (root fileNodeNamed: 'a/b') isNil.
	self assert: (root fileNodeNamed: 'G.java') isNil.
	self assert: (root nodeNamed: 'a/b') isFolder.
	self assert: (root nodeNamed: 'a/b/F2.java') isFile.
	self assert: (root nodeNamed: 'nothing') isNil
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testFileNodeShowsItsLeafNameAndKeepsItsRelativeName [

	| node |
	node := (MMCComparisonFileNode rootsFrom: self treeStubs) first
		        fileNodeNamed: 'a/b/F2.java'.
	self assert: node name equals: 'F2.java'.
	self assert: node relativeName equals: 'a/b/F2.java'.
	self assert: (node textFor: #file) equals: 'F2.java'.
	self assert: node row relativeName equals: 'a/b/F2.java'
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testFileNodesKnowTheirParentFolder [
	"The parent of a file node is its folder, as for the folder nodes. Known red: addRow:segments: does not set the parent of a file node (reported as a production inconsistency)."

	| roots folderB |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	folderB := roots first nodeNamed: 'a/b'.
	self assert: (folderB fileNodeNamed: 'a/b/F2.java') parent == folderB.
	self assert:
		(roots first fileNodeNamed: 'a/F1.java') parent == roots first
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testFilesAreAnsweredInTreeOrderRecursively [

	| roots |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	self
		assert:
		(roots first files collect: [ :each | each relativeName ]) asArray
		equals: #( 'a/b/F2.java' 'a/F1.java' ).
	self
		assert: (roots flatCollect: [ :each | each files ]) size
		equals: 4.
	self assert: (roots at: 2) files asArray equals: { (roots at: 2) }
]

{ #category : 'tests - depths' }
MMCComparisonFileNodeTest >> testFolderDepthsAreTheMaximumOfTheContainedFilesRecursively [
	"c holds F3 (3, 4); b holds F2 (2, 1) and c: 3, 4; a holds F1 (5, 1) and b: 5, 4."

	| root |
	root := (MMCComparisonFileNode rootsFrom: {
			         (self stub: 'a/F1.java' a: 5 b: 1).
			         (self stub: 'a/b/F2.java' a: 2 b: 1).
			         (self stub: 'a/b/c/F3.java' a: 3 b: 4) }) first.
	self assert: (root nodeNamed: 'a/b/c') depthA equals: 3.
	self assert: (root nodeNamed: 'a/b/c') depthB equals: 4.
	self assert: (root nodeNamed: 'a/b') depthA equals: 3.
	self assert: (root nodeNamed: 'a/b') depthB equals: 4.
	self assert: root depthA equals: 5.
	self assert: root depthB equals: 4.
	self assert: (root textFor: #depthA) equals: '5'.
	self assert: (root textFor: #depthB) equals: '4'
]

{ #category : 'tests - depths' }
MMCComparisonFileNodeTest >> testFolderDepthsIgnoreTheFilesWithoutDepth [
	"d: files (nil, 2) and (3, nil): 3, 2. e: only files without depth: nil, nil shown as a dash."

	| roots |
	roots := MMCComparisonFileNode rootsFrom: {
			         (self stub: 'd/x.txt' a: nil b: 2).
			         (self stub: 'd/y.txt' a: 3 b: nil).
			         (self stub: 'e/z.txt' a: nil b: nil) }.
	self assert: roots first depthA equals: 3.
	self assert: roots first depthB equals: 2.
	self assert: roots second depthA isNil.
	self assert: roots second depthB isNil.
	self assert: (roots second textFor: #depthA) equals: '-'.
	self assert: (roots second textFor: #depthB) equals: '-'.
	self
		assert: (roots second children first textFor: #depthA)
		equals: '-'
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testFolderRelativeNameIsItsPath [

	| roots folderB |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	self assert: roots first relativeName equals: 'a'.
	folderB := roots first nodeNamed: 'a/b'.
	self assert: folderB name equals: 'b'.
	self assert: folderB relativeName equals: 'a/b'.
	self assert: folderB isFolder.
	self assert: folderB row isNil
]

{ #category : 'tests - depths' }
MMCComparisonFileNodeTest >> testFolderTextsAreItsNameAndTheDepthsOnly [

	| folderA |
	folderA := (MMCComparisonFileNode rootsFrom: self treeStubs) first.
	self assert: (folderA textFor: #file) equals: 'a'.
	self assert: (folderA textFor: #depthA) equals: '2'.
	self assert: (folderA textFor: #depthB) equals: '1'.
	#( #ratioA #ratioB #delta #jaccard #divergence #state #unknown ) do: [
		:each | self assert: (folderA textFor: each) equals: '' ]
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testNamesWithSpacesAndSpecialCharactersAreKept [

	| roots |
	roots := MMCComparisonFileNode rootsFrom:
		         (self stubs: { 'my dir/sub folder/file (1) #2.txt'.
			          'dir-ü/ß.txt'. 'plain name.txt' }).
	self
		assert: (self leafNamesOf: roots)
		equals: { 'dir-ü'. 'my dir'. 'plain name.txt' }.
	self
		assert: (roots first fileNodeNamed: 'dir-ü/ß.txt') name
		equals: 'ß.txt'.
	self
		assert: (roots second nodeNamed: 'my dir/sub folder') name
		equals: 'sub folder'.
	self
		assert:
		(roots second fileNodeNamed: 'my dir/sub folder/file (1) #2.txt')
			name
		equals: 'file (1) #2.txt'
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testParentLinksOfFoldersFollowTheTree [

	| roots folderB |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	folderB := roots first nodeNamed: 'a/b'.
	self assert: roots first parent isNil.
	self assert: folderB parent == roots first.
	self assert: (roots at: 2) parent isNil
]

{ #category : 'tests - depths' }
MMCComparisonFileNodeTest >> testRealRowsGiveTheFileTextsAndTheFolderDepths [
	"Rows of the tree fixture: F1 is A 6/10 = 60.0 %, depths 1/1; F2 2/1; gone.txt unreadable in both."

	| rows roots f1 gone |
	rows := MMCComparisonFileFilter new rowsFrom:
		        self computedTreeComparison.
	roots := MMCComparisonFileNode rootsFrom: rows.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self assert: (roots first textFor: #depthA) equals: '2'.
	self assert: (roots first textFor: #depthB) equals: '1'.
	f1 := roots first fileNodeNamed: 'a/F1.java'.
	self assert: (f1 textFor: #file) equals: 'F1.java'.
	self assert: (f1 textFor: #ratioA) equals: '60.0 %'.
	self assert: (f1 textFor: #depthA) equals: '1'.
	self
		assert:
		((roots first fileNodeNamed: 'a/b/F2.java') textFor: #depthA)
		equals: '2'.
	gone := roots third.
	self assert: (gone textFor: #state) equals: 'unreadable in A and B'.
	self assert: (gone textFor: #depthA) equals: '-'.
	self assert: (gone textFor: #depthB) equals: '-'
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testRealRowsSortOnDepthAAscendingPutsTheUnreadableFileLast [

	| rows roots |
	rows := MMCComparisonFileFilter new rowsFrom:
		        self computedTreeComparison.
	roots := MMCComparisonFileNode
		         rootsFrom: rows
		         sortedBy: #depthA
		         ascending: true.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'G.java' 'a' 'gone.txt' ).
	self
		assert: (self leafNamesOf: (roots at: 2) children)
		equals: #( 'F1.java' 'b' ).
	roots := MMCComparisonFileNode
		         rootsFrom: rows
		         sortedBy: #depthA
		         ascending: false.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'a' 'G.java' 'gone.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testRootsFromWithoutColumnIsTheDefaultOrder [

	self
		assert:
		(self leafNamesOf: (MMCComparisonFileNode rootsFrom: self treeStubs))
		equals: (self leafNamesOf:
				 (self rootsOf: self treeStubs sortedBy: nil ascending: false))
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testRowsOfTheSameFolderShareOneFolderNode [

	| roots |
	roots := MMCComparisonFileNode rootsFrom:
		         (self stubs: #( 'd/x.txt' 'd/y.txt' 'd/z.txt' )).
	self assert: roots size equals: 1.
	self
		assert: (self leafNamesOf: roots first children)
		equals: #( 'x.txt' 'y.txt' 'z.txt' ).
	self assert: roots first children size equals: 3
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testSingleFileAtTheRootIsAFileNodeWithoutFolder [

	| roots |
	roots := MMCComparisonFileNode rootsFrom:
		         (self stubs: #( 'only.txt' )).
	self assert: roots size equals: 1.
	self assert: roots first isFile.
	self deny: roots first isFolder.
	self assert: roots first name equals: 'only.txt'.
	self assert: roots first relativeName equals: 'only.txt'.
	self assert: roots first parent isNil.
	self assert: roots first children isEmpty
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortKeysOfFileAndFolderNodes [

	| roots |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	self assert: (roots first sortKeyFor: #file) equals: 'a'.
	self assert: (roots first sortKeyFor: #depthA) equals: 2.
	self assert: (roots first sortKeyFor: #ratioA) isNil.
	self assert: (roots second sortKeyFor: #file) equals: 'g.java'.
	self assert: (roots second sortKeyFor: #depthB) equals: 1.
	self assert: (roots third sortKeyFor: #depthA) isNil
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnAColumnWithoutKeyKeepsFoldersFirstAndTheDefaultOrder [
	"The stub has no #state key: every key is nil, the ties keep the default order."

	| roots |
	roots := self
		         rootsOf: self treeStubs
		         sortedBy: #state
		         ascending: false.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self
		assert: (self leafNamesOf: roots first children)
		equals: #( 'b' 'F1.java' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnARatioIsAppliedInsideTheFolders [

	| rows top |
	rows := {
		        (MMCComparisonFileRowStub
			         named: 'd/m.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.5).
		        (MMCComparisonFileRowStub
			         named: 'd/n.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: nil).
		        (MMCComparisonFileRowStub
			         named: 'd/o.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.2) }.
	top := (self rootsOf: rows sortedBy: #ratioA ascending: true)
		          first.
	self
		assert: (self leafNamesOf: top children)
		equals: #( 'o.txt' 'm.txt' 'n.txt' ).
	top := (self rootsOf: rows sortedBy: #ratioA ascending: false)
		          first.
	self
		assert: (self leafNamesOf: top children)
		equals: #( 'm.txt' 'o.txt' 'n.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnARatioKeepsFoldersFirstAndNilLastWithStableTies [
	"Files: p 0.3, q 0.1, r nil, s 0.2, t 0.1; folder d first whatever the direction."

	| rows |
	rows := {
		        (MMCComparisonFileRowStub
			         named: 'd/x.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.9).
		        (MMCComparisonFileRowStub
			         named: 'p.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.3).
		        (MMCComparisonFileRowStub
			         named: 'q.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.1).
		        (MMCComparisonFileRowStub
			         named: 'r.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: nil).
		        (MMCComparisonFileRowStub
			         named: 's.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.2).
		        (MMCComparisonFileRowStub
			         named: 't.txt'
			         depthA: 1
			         depthB: 1
			         ratioA: 0.1) }.
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #ratioA ascending: true))
		equals: #( 'd' 'q.txt' 't.txt' 's.txt' 'p.txt' 'r.txt' ).
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #ratioA ascending: false))
		equals: #( 'd' 'p.txt' 's.txt' 'q.txt' 't.txt' 'r.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnDepthAIsStableOnTies [

	| rows |
	rows := {
		        (self stub: 'a.txt' a: 2 b: 1).
		        (self stub: 'b.txt' a: 1 b: 1).
		        (self stub: 'c.txt' a: 2 b: 1).
		        (self stub: 'd.txt' a: 1 b: 1) }.
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #depthA ascending: true))
		equals: #( 'b.txt' 'd.txt' 'a.txt' 'c.txt' ).
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #depthA ascending: false))
		equals: #( 'a.txt' 'c.txt' 'b.txt' 'd.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnDepthARanksFoldersAndFilesTogetherWithNilLast [
	"Top level: G 1, folder a 2, gone.txt nil. Inside a: F1 1, folder b 2."

	| roots |
	roots := self
		         rootsOf: self treeStubs
		         sortedBy: #depthA
		         ascending: true.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'G.java' 'a' 'gone.txt' ).
	self
		assert: (self leafNamesOf: (roots at: 2) children)
		equals: #( 'F1.java' 'b' ).
	roots := self
		         rootsOf: self treeStubs
		         sortedBy: #depthA
		         ascending: false.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self
		assert: (self leafNamesOf: roots first children)
		equals: #( 'b' 'F1.java' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnDepthBRanksTheFoldersByTheirAggregatedDepth [
	"Folder p 5, folder q 2, r 3, s nil, t 3."

	| rows |
	rows := {
		        (self stub: 'p/x.txt' a: 1 b: 5).
		        (self stub: 'q/y.txt' a: 1 b: 2).
		        (self stub: 'r.txt' a: 1 b: 3).
		        (self stub: 's.txt' a: 1 b: nil).
		        (self stub: 't.txt' a: 1 b: 3) }.
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #depthB ascending: true))
		equals: #( 'q' 'r.txt' 't.txt' 'p' 's.txt' ).
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #depthB ascending: false))
		equals: #( 'p' 'r.txt' 't.txt' 'q' 's.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnDepthBWithOnlyTiesKeepsTheDefaultOrderInBothDirections [
	"Every depth B is 1 but the one of gone.txt (nil)."

	| roots |
	{ true. false } do: [ :ascending |
			roots := self
				         rootsOf: self treeStubs
				         sortedBy: #depthB
				         ascending: ascending.
			self
				assert: (self leafNamesOf: roots)
				equals: #( 'a' 'G.java' 'gone.txt' ).
			self
				assert: (self leafNamesOf: roots first children)
				equals: #( 'b' 'F1.java' ) ]
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnFileIsAppliedInsideTheFolders [

	| rows top |
	rows := self stubs: #( 'd/q.txt' 'd/b.txt' 'd/s/x.txt' ).
	top := (self rootsOf: rows sortedBy: #file ascending: true) first.
	self
		assert: (self leafNamesOf: top children)
		equals: #( 's' 'b.txt' 'q.txt' ).
	top := (self rootsOf: rows sortedBy: #file ascending: false) first.
	self
		assert: (self leafNamesOf: top children)
		equals: #( 's' 'q.txt' 'b.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortOnFileOrdersFoldersThenFilesByNameBothDirections [

	| rows |
	rows := self stubs: #( 'z.txt' 'b/x.txt' 'A/y.txt' 'm.txt' ).
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #file ascending: true))
		equals: #( 'A' 'b' 'm.txt' 'z.txt' ).
	self
		assert: (self leafNamesOf:
				 (self rootsOf: rows sortedBy: #file ascending: false))
		equals: #( 'b' 'A' 'z.txt' 'm.txt' )
]

{ #category : 'tests - sorting' }
MMCComparisonFileNodeTest >> testSortingKeepsEveryFileOfTheTree [

	#( #file #ratioA #depthA #depthB ) do: [ :column |
			{ true. false } do: [ :ascending |
					| roots |
					roots := self
						         rootsOf: self treeStubs
						         sortedBy: column
						         ascending: ascending.
					self
						assert:
							((roots flatCollect: [ :each | each files ]) collect: [ :each |
								 each relativeName ]) asSet
						equals: #( 'a/F1.java' 'a/b/F2.java' 'G.java' 'gone.txt' ) asSet ] ]
]

{ #category : 'tests - tree' }
MMCComparisonFileNodeTest >> testSubFoldersAreBuiltFromTheRelativeNames [

	| roots folderA |
	roots := MMCComparisonFileNode rootsFrom: self treeStubs.
	self
		assert: (self leafNamesOf: roots)
		equals: #( 'a' 'G.java' 'gone.txt' ).
	folderA := roots first.
	self assert: folderA isFolder.
	self
		assert: (self leafNamesOf: folderA children)
		equals: #( 'b' 'F1.java' ).
	self
		assert: (self leafNamesOf: folderA children first children)
		equals: #( 'F2.java' )
]

{ #category : 'helpers' }
MMCComparisonFileNodeTest >> treeStubs [

	^ {
		  (self stub: 'a/F1.java' a: 1 b: 1).
		  (self stub: 'a/b/F2.java' a: 2 b: 1).
		  (self stub: 'G.java' a: 1 b: 1).
		  (self stub: 'gone.txt' a: nil b: nil) }
]
