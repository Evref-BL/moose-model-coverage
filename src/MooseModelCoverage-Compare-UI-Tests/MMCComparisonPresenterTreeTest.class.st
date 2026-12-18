"
UI-only tests (Spec, some open a window) of the files tree of MMCComparisonPresenter: columns, depth texts, folders, sorting by header, filters. Excluded from CI.
"
Class {
	#name : 'MMCComparisonPresenterTreeTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> headerClickOn: anIndex of: aPresenter [
	"Replay what FTHeaderColumnCellMorph>>mouseDown: does on the real table of the opened window: the column sorts the data source of the table."

	| widget |
	widget := aPresenter filesPresenter adapter widget.
	(widget columns at: anIndex) sortDataSource: widget dataSource
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testBuildingTheTreePresenterOpensNoWindow [

	| before |
	World ifNil: [ self skip: 'no world' ].
	before := self windowCount.
	self treePresenter.
	self assert: self windowCount equals: before
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testDepthTextsOfFilesAndFolders [
	"Files: F1 1/1, F2 2/1, G 1/1, gone.txt unreadable. Folders: b 2/1, a max(F1, b) = 2/1."

	| presenter |
	presenter := self treePresenter.
	{
		('a/F1.java' -> { '1'. '1' }).
		('a/b/F2.java' -> { '2'. '1' }).
		('G.java' -> { '1'. '1' }).
		('gone.txt' -> { '-'. '-' }) } do: [ :each |
			| node |
			node := presenter fileNodeNamed: each key.
			self assert: (node textFor: #depthA) equals: each value first.
			self assert: (node textFor: #depthB) equals: each value last ].
	#( 'a' 'a/b' ) do: [ :path |
			self
				assert: ((presenter folderNodeNamed: path) textFor: #depthA)
				equals: '2'.
			self
				assert: ((presenter folderNodeNamed: path) textFor: #depthB)
				equals: '1' ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testDivergentModeKeepsOnlyTheDivergentFilesAndTheirFolders [
	"F2 is identical: folder b disappears, folder a keeps F1."

	| presenter |
	presenter := self treePresenter.
	presenter modePresenter selectItem: #divergent.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' ).
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'a/F1.java' 'G.java' ).
	self assert: (presenter folderNodeNamed: 'a/b') isNil.
	self assert: (presenter folderNodeNamed: 'a') children size equals: 1.
	self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testExcludedModeKeepsOnlyTheGoneFileWithoutFolders [

	| presenter |
	presenter := self treePresenter.
	presenter modePresenter selectItem: #excluded.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'gone.txt' ).
	self assert: (presenter folderNodeNamed: 'a') isNil.
	self assert: (self selectedNameOf: presenter) isNil
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testFileRowsShowTheLeafNameAndFolderRowsOnlyNameAndDepths [

	| presenter dir f1 |
	presenter := self treePresenter.
	dir := presenter folderNodeNamed: 'a'.
	self
		assert: (self textsOf: dir) asArray
		equals: #( 'a' '' '' '' '' '' '' '2' '1' ).
	f1 := presenter fileNodeNamed: 'a/F1.java'.
	self assert: (f1 textFor: #file) equals: 'F1.java'.
	self assert: (f1 textFor: #ratioA) equals: '60.0 %'.
	self assert: (f1 textFor: #state) equals: 'comparable'.
	self
		assert: ((presenter fileNodeNamed: 'gone.txt') textFor: #state)
		equals: 'unreadable in A and B'
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testFilesPresenterIsATreeTableWithNineColumns [

	| presenter |
	presenter := self treePresenter.
	self
		assert: presenter filesPresenter class
		equals: SpTreeTablePresenter.
	self
		assert:
			(presenter filesPresenter columns collect: [ :each | each title ])
				asArray
		equals:
			#( 'File' 'Ratio A' 'Ratio B' 'Delta' 'Jaccard' 'Divergence'
			   'State' 'Depth A' 'Depth B' )
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testIncomparableComparisonEmptiesTheTreeAndDisablesIt [

	| presenter |
	presenter := self incomparablePresenter.
	self assert: presenter fileRoots isEmpty.
	self assert: presenter filesPresenter roots isEmpty.
	self assert: presenter selectedNode isNil.
	self assert: presenter selectedFileNode isNil.
	self deny: presenter filesPresenter isEnabled
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testNameFilterOmitsTheFoldersWithoutMatchingFile [
	"F2 only matches a/b/F2.java: a > b > F2.java, nothing else; the selected F1 is dropped."

	| presenter |
	presenter := self treePresenter.
	presenter namePresenter text: 'F2'.
	presenter filterChanged.
	self assert: (self topNamesOf: presenter) asArray equals: #( 'a' ).
	self
		assert:
			((presenter folderNodeNamed: 'a') children collect: [ :each |
				 each name ]) asArray
		equals: #( 'b' ).
	self
		assert:
			((presenter folderNodeNamed: 'a/b') children collect: [ :each |
				 each name ]) asArray
		equals: #( 'F2.java' ).
	self assert: (self selectedNameOf: presenter) isNil.
	self assert: presenter textPresenter text asString equals: ''
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testNameFilterWithoutMatchEmptiesTheTree [

	| presenter |
	presenter := self treePresenter.
	presenter namePresenter text: 'zzz'.
	presenter filterChanged.
	self assert: presenter fileRoots isEmpty.
	self assert: presenter filesPresenter roots isEmpty.
	self assert: presenter selectedNode isNil.
	presenter namePresenter text: ''.
	presenter filterChanged.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testNoSelectionClearsTheView [

	| presenter |
	presenter := self treePresenter.
	presenter fileSelectionChangedTo: nil.
	self assert: (self selectedNameOf: presenter) isNil.
	self assert: presenter textPresenter text asString equals: ''
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testResetFilesSortBringsBackTheDefaultOrder [

	| presenter |
	presenter := self treePresenter.
	presenter sortFilesBy: #depthA ascending: true.
	presenter resetFilesSort.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self assert: (presenter instVarNamed: #sortColumn) isNil.
	self assert: (presenter instVarNamed: #sortAscending)
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testSelectingAFileNodeShowsItsText [

	| presenter |
	presenter := self treePresenter.
	presenter selectNode: (presenter fileNodeNamed: 'a/b/F2.java').
	self assert: (self selectedNameOf: presenter) equals: 'a/b/F2.java'.
	self assert: presenter textPresenter text asString equals: 'abcd'.
	self
		assert: presenter selectedFileNode relativeName
		equals: 'a/b/F2.java'
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testSelectingAFolderLeavesTheTextAndTheSelectedFileUnchanged [

	| presenter dir |
	presenter := self treePresenter.
	dir := presenter folderNodeNamed: 'a'.
	presenter selectNode: dir.
	self assert: presenter selectedNode == dir.
	self assert: presenter selectedFileNode isNil.
	self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
	self
		assert: presenter textPresenter text asString
		equals: 'abcdefghij'.
	presenter fileSelectionChangedTo: (presenter folderNodeNamed: 'a/b').
	self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
	self
		assert: presenter textPresenter text asString
		equals: 'abcdefghij'
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testSortOnDepthAFollowsTheDirectionsOfTheHeader [
	"Ascending: G 1, folder a 2, gone.txt last; inside a F1 1 then b 2. Descending: a, G, gone.txt; inside a: b then F1. Unsorted: default order."

	| presenter |
	presenter := self treePresenter.
	presenter filesSortedBy: #depthA direction: #ascending.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'G.java' 'a' 'gone.txt' ).
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'G.java' 'a/F1.java' 'a/b/F2.java' 'gone.txt' ).
	presenter filesSortedBy: #depthA direction: #descending.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'a/b/F2.java' 'a/F1.java' 'G.java' 'gone.txt' ).
	presenter filesSortedBy: #depthA direction: #unsorted.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'a/b/F2.java' 'a/F1.java' 'G.java' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testSortOnFileIsAppliedByNameFoldersFirst [
	"Descending on the name: folder a first, then gone.txt and G.java; inside a: b then F1.java."

	| presenter |
	presenter := self treePresenter.
	presenter sortFilesBy: #file ascending: false.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'gone.txt' 'G.java' ).
	presenter sortFilesBy: #file ascending: true.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' 'gone.txt' )
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testSortingKeepsTheFilterOfTheMode [
	"Divergent files: a/F1.java and G.java; sorted on Depth A descending: folder a (1, F1 only) and G (1) tie, so the default order (folders first) stays."

	| presenter |
	presenter := self treePresenter.
	presenter modePresenter selectItem: #divergent.
	presenter filesSortedBy: #depthA direction: #descending.
	self
		assert: (self rowNamesOf: presenter) asArray
		equals: #( 'a/F1.java' 'G.java' )
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testSortingKeepsTheSelectedFileAndItsText [

	| presenter |
	presenter := self treePresenter.
	presenter selectNode: (presenter fileNodeNamed: 'a/b/F2.java').
	presenter sortFilesBy: #depthA ascending: true.
	self assert: (self selectedNameOf: presenter) equals: 'a/b/F2.java'.
	self
		assert: presenter selectedNode relativeName
		equals: 'a/b/F2.java'.
	self assert: presenter textPresenter text asString equals: 'abcd'.
	presenter filesSortedBy: #depthA direction: #unsorted.
	self
		assert: presenter selectedNode relativeName
		equals: 'a/b/F2.java'
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testTheFirstRankedFileIsSelectedEvenWhenNested [
	"F1 (divergence 5) is the first ranked file: it is below folder a."

	| presenter |
	presenter := self treePresenter.
	self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
	self assert: presenter selectedNode relativeName equals: 'a/F1.java'.
	self
		assert: presenter selectedFileNode relativeName
		equals: 'a/F1.java'.
	self
		assert: presenter textPresenter text asString
		equals: 'abcdefghij'
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testTheTreeHasFoldersFirstThenTheRankedFiles [
	"Default order: folder a (b then F1), then G.java (3) and gone.txt (excluded)."

	| presenter |
	presenter := self treePresenter.
	self
		assert: (self topNamesOf: presenter) asArray
		equals: #( 'a' 'G.java' 'gone.txt' ).
	self assert: (presenter folderNodeNamed: 'a') isFolder.
	self assert: (presenter folderNodeNamed: 'a/b') isFolder.
	self assert: (presenter folderNodeNamed: 'a/F1.java') isNil.
	self assert: (presenter folderNodeNamed: 'nothing') isNil.
	self assert: (presenter fileNodeNamed: 'a/b/F2.java') isFile.
	self assert: (presenter fileNodeNamed: 'a') isNil
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testWindowHeaderClickOnFileSortsByNameDescendingOnTheSecondClick [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| widget column |
			widget := presenter filesPresenter adapter widget.
			column := widget columns first.
			column sortDataSource: widget dataSource.
			self
				assert: (self topNamesOf: presenter) asArray
				equals: #( 'a' 'G.java' 'gone.txt' ).
			widget := presenter filesPresenter adapter widget.
			column := widget columns first.
			column sortDataSource: widget dataSource.
			self
				assert: (self topNamesOf: presenter) asArray
				equals: #( 'a' 'gone.txt' 'G.java' ) ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testWindowHeaderClicksOnDepthAGoAscendingThenDescendingAndKeepTheSelection [
	"1st click ascending: G, a, gone.txt. 2nd click descending: a, G, gone.txt. F1 is selected explicitly first (see testWindowKeepsTheFirstRankedNestedFileSelected for the selection at opening) and stays selected, with its text."

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectNode: (presenter fileNodeNamed: 'a/F1.java').
			self headerClickOn: 8 of: presenter.
			self
				assert: (self topNamesOf: presenter) asArray
				equals: #( 'G.java' 'a' 'gone.txt' ).
			self assert: (presenter instVarNamed: #sortColumn) equals: #depthA.
			self assert: (presenter instVarNamed: #sortAscending).
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
			self headerClickOn: 8 of: presenter.
			self
				assert: (self topNamesOf: presenter) asArray
				equals: #( 'a' 'G.java' 'gone.txt' ).
			self deny: (presenter instVarNamed: #sortAscending).
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
			self
				assert: presenter textPresenter text asString
				equals: 'abcdefghij' ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testWindowKeepsTheFirstRankedNestedFileSelected [
	"Known red (production bug): when the window is built, the adapter expands the whole tree and FastTable keeps the selection by row index: the selection jumps from a/F1.java to gone.txt (path 3) and the view shows the wrong file."

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
			self
				assert: presenter textPresenter text asString
				equals: 'abcdefghij' ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testWindowSelectingAFolderKeepsTheFile [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectNode: (presenter fileNodeNamed: 'a/F1.java').
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
			presenter selectNode: (presenter folderNodeNamed: 'a/b').
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
			self
				assert: presenter textPresenter text asString
				equals: 'abcdefghij'.
			presenter selectNode: (presenter fileNodeNamed: 'G.java').
			self assert: (self selectedNameOf: presenter) equals: 'G.java' ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testWindowShowsNineColumns [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self
				assert: presenter filesPresenter adapter widget columns size
				equals: 9 ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> testWindowThirdHeaderClickOnDepthARestoresTheDefaultOrder [
	"Known red (production bug): the 3rd click makes the superclass strategy call unsort on the tree data source, which fails in the real table (FTRootItem children is nil: isNotEmpty sent to nil) before the presenter is told #unsorted."

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectNode: (presenter fileNodeNamed: 'a/F1.java').
			2 timesRepeat: [ self headerClickOn: 8 of: presenter ].
			self headerClickOn: 8 of: presenter.
			self assert: (presenter instVarNamed: #sortColumn) isNil.
			self
				assert: (self topNamesOf: presenter) asArray
				equals: #( 'a' 'G.java' 'gone.txt' ).
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java' ]
]

{ #category : 'tests' }
MMCComparisonPresenterTreeTest >> textsOf: aNode [
	"The texts of aNode in the nine columns, in order."

	^ #( #file #ratioA #ratioB #delta #jaccard #divergence #state #depthA
	     #depthB ) collect: [ :each | aNode textFor: each ]
]
