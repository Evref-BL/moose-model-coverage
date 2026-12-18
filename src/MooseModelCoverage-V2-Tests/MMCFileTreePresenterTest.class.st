"
UI-only tests (Spec presenter, FastTable widget built with #build, one real window opened and closed by reference) of MMCFileTreePresenter: silent and user selection, folders ignored, the intended node, roots replacement, empty message, guard, onClear:, realignment. Fixture: a/f1.st, a/f2.st, g.st.
"
Class {
	#name : 'MMCFileTreePresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'roots',
		'selected',
		'clears',
		'builtMorphs',
		'openedWindow'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCFileTreePresenterTest >> buildWidget [
	"Build the table widget without opening any window."

	builtMorphs add: presenter build
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> fileOne [

	^ roots first children first
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> fileTwo [

	^ roots first children last
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> folder [

	^ roots first
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> rowCount [

	^ presenter treePresenter adapter widget dataSource numberOfRows
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> selectedRow [

	^ presenter treePresenter adapter widget selectedIndex
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> setUp [
	"UI-only: a Spec presenter and a FastTable widget."

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	builtMorphs := OrderedCollection new.
	selected := OrderedCollection new.
	clears := 0.
	roots := MMCFileTreeNode
		         rootsOf: #( 'a/f1.st' 'a/f2.st' 'g.st' )
		         naming: [ :each | each ].
	presenter := MMCFileTreePresenter new.
	presenter configureTree: [ :tree |
		tree addColumn:
			(SpStringTableColumn evaluated: [ :node | node name ]) ].
	presenter onSelect: [ :node | selected add: node relativeName ].
	presenter onClear: [ clears := clears + 1 ]
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> tearDown [

	(builtMorphs ifNil: [ #(  ) ]) do: [ :each |
			[ each delete ]
				on: Error
				do: [ :e | e return ] ].
	openedWindow ifNotNil: [ :window |
			[ window close ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testConfigureTreeEvaluatesTheBlockWithTheInnerTree [

	| received |
	presenter configureTree: [ :tree | received := tree ].
	self assert: received identicalTo: presenter treePresenter
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testDeferRealignmentWithoutWidgetIsIgnored [

	presenter roots: roots selecting: self fileOne.
	self shouldnt: [ presenter deferRealignment ] raise: Error
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testEmptyMessageIsHiddenWhenThereAreRoots [

	presenter emptyMessage: 'No file to show'.
	presenter roots: roots.
	self deny: presenter messagePresenter isVisible.
	presenter roots: #(  ).
	self assert: presenter messagePresenter isVisible
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testEmptyMessageIsShownWhenThereIsNoRoot [

	presenter emptyMessage: 'No file to show'.
	self assert: presenter messagePresenter isVisible.
	self
		assert: presenter messagePresenter label
		equals: 'No file to show'
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testEmptyMessageNilHidesTheMessage [

	presenter emptyMessage: 'No file to show'.
	presenter emptyMessage: nil.
	self deny: presenter messagePresenter isVisible.
	presenter roots: #(  ).
	self deny: presenter messagePresenter isVisible
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testExpandAllKeepsTheIntendedSelectionSilently [

	self buildWidget.
	presenter roots: roots selecting: self fileTwo.
	presenter expandAll.
	self assert: self rowCount equals: 4.
	self assert: presenter selectedNode identicalTo: self fileTwo.
	self assert: selected isEmpty.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testExpandAllWithoutWidgetIsIgnored [

	presenter roots: roots.
	self shouldnt: [ presenter expandAll ] raise: Error
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testFolderClickKeepsTheFileAndFiresNothing [

	presenter roots: roots.
	presenter userSelect: self fileOne.
	presenter userSelect: self folder.
	self assert: selected asArray equals: #( 'a/f1.st' ).
	self assert: presenter intendedNode identicalTo: self fileOne.
	self assert: presenter selectedNode identicalTo: self folder.
	self assert: presenter selectedFileNode isNil.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testGuardIsRestoredAfterAnError [

	[ presenter guardedDo: [ self error: 'boom' ] ]
		on: Error
		do: [ :e | e return ].
	self deny: presenter isUpdating
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testGuardedBlockIgnoresTheSelectionEventsAndRestoresTheState [

	presenter roots: roots.
	self deny: presenter isUpdating.
	presenter guardedDo: [
			self assert: presenter isUpdating.
			presenter userSelect: self fileOne ].
	self deny: presenter isUpdating.
	self assert: selected isEmpty.
	self assert: presenter selectedNode identicalTo: self fileOne
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testIntendedNodeBlockWinsOverTheLastIntendedNode [

	presenter roots: roots.
	presenter intendedNode: self fileOne.
	presenter intendedNodeBlock: [ self fileTwo ].
	self assert: presenter intendedNode identicalTo: self fileTwo
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testIntendedNodeCanBeSetWithoutSelectingIt [

	presenter roots: roots.
	presenter intendedNode: self fileOne.
	self assert: presenter intendedNode identicalTo: self fileOne.
	self assert: presenter selectedNode isNil.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testNestedGuardsKeepTheGuardUntilTheOuterOneEnds [

	presenter guardedDo: [
			presenter guardedDo: [ self assert: presenter isUpdating ].
			self assert: presenter isUpdating ].
	self deny: presenter isUpdating
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testNoMessageWithoutEmptyMessage [

	presenter roots: #(  ).
	self deny: presenter messagePresenter isVisible
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testOnClearIsFiredWhenTheUserEmptiesTheSelection [

	presenter roots: roots.
	presenter userSelect: self fileOne.
	presenter treePresenter unselectAll.
	self assert: clears equals: 1.
	self assert: presenter selectedNode isNil
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testOnClearIsNotFiredByTheProgram [

	presenter roots: roots selecting: self fileOne.
	presenter selectNode: nil.
	presenter roots: roots selecting: self fileTwo.
	presenter roots: roots selecting: nil.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRealignAfterAFolderClickSelectsTheFileAgainSilently [

	self buildWidget.
	presenter roots: roots selecting: self fileOne.
	presenter userSelect: self folder.
	self assert: self selectedRow equals: 1.
	presenter realign.
	self assert: presenter selectedNode identicalTo: self fileOne.
	self assert: self selectedRow equals: 2.
	self assert: selected isEmpty.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRealignWithoutIntendedNodeDoesNothing [

	self buildWidget.
	presenter roots: roots selecting: nil.
	self shouldnt: [ presenter realign ] raise: Error.
	self assert: presenter selectedNode isNil
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRealignmentConditionFalseCancelsTheDeferredRealignment [

	openedWindow := presenter open.
	presenter roots: roots selecting: self fileOne.
	presenter realignmentCondition: [ false ].
	presenter userSelect: self folder.
	presenter deferRealignment.
	5 timesRepeat: [
			(Delay forMilliseconds: 100) wait.
			World doOneCycle ].
	self assert: presenter selectedNode identicalTo: self folder
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRealignmentIsDeferredAndRunsAfterAFolderClickInARealWindow [

	| windowsBefore |
	windowsBefore := World submorphs count: [ :each |
		                 each isKindOf: SpWindow ].
	openedWindow := presenter open.
	presenter roots: roots selecting: self fileOne.
	presenter userSelect: self folder.
	self assert: presenter selectedNode identicalTo: self folder.
	presenter deferRealignment.
	5 timesRepeat: [
			(Delay forMilliseconds: 100) wait.
			World doOneCycle ].
	self assert: presenter selectedNode identicalTo: self fileOne.
	self assert: selected isEmpty.
	openedWindow close.
	openedWindow := nil.
	self
		assert: (World submorphs count: [ :each | each isKindOf: SpWindow ])
		equals: windowsBefore
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRootsAreReplaced [

	presenter roots: roots.
	self assert: presenter roots asArray equals: roots.
	presenter roots: { roots last }.
	self assert: presenter roots size equals: 1
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRootsReplacementWithAWidgetKeepsTheSelectionAndFiresNothing [

	self buildWidget.
	presenter roots: roots selecting: self fileTwo.
	presenter roots: roots selecting: self fileTwo.
	self assert: presenter selectedNode identicalTo: self fileTwo.
	self assert: self selectedRow equals: 3.
	self assert: selected isEmpty.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRootsSelectingNilClearsTheSelectionSilently [

	presenter roots: roots selecting: self fileTwo.
	presenter roots: roots selecting: nil.
	self assert: presenter selectedNode isNil.
	self assert: presenter intendedNode isNil.
	self assert: selected isEmpty.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRootsSelectingSelectsTheNodeSilently [

	presenter roots: roots selecting: self fileTwo.
	self assert: presenter selectedNode identicalTo: self fileTwo.
	self assert: presenter selectedFileNode identicalTo: self fileTwo.
	self assert: presenter intendedNode identicalTo: self fileTwo.
	self assert: selected isEmpty.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testRootsWithAWidgetAreExpanded [

	self buildWidget.
	presenter roots: roots selecting: nil.
	"a, f1, f2, g"
	self assert: self rowCount equals: 4
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testSelectNodeIsSilent [

	presenter roots: roots.
	presenter selectNode: self fileOne.
	self assert: presenter selectedNode identicalTo: self fileOne.
	self assert: presenter intendedNode identicalTo: self fileOne.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testSelectNodeNilClearsSilently [

	presenter roots: roots.
	presenter selectNode: self fileOne.
	presenter selectNode: nil.
	self assert: presenter selectedNode isNil.
	self assert: presenter intendedNode isNil.
	self assert: selected isEmpty.
	self assert: clears equals: 0
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testTreeIsAnSpTreeTablePresenter [

	self
		assert: presenter treePresenter class
		identicalTo: SpTreeTablePresenter.
	self assert: presenter roots isEmpty.
	self assert: presenter selectedNode isNil.
	self assert: presenter selectedFileNode isNil.
	self deny: presenter isUpdating
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testUserSelectOfAFileFiresOnSelectOnce [

	presenter roots: roots.
	presenter userSelect: self fileOne.
	self assert: selected asArray equals: #( 'a/f1.st' ).
	self assert: presenter intendedNode identicalTo: self fileOne.
	self assert: presenter selectedFileNode identicalTo: self fileOne
]

{ #category : 'tests' }
MMCFileTreePresenterTest >> testUserSelectWithAWidgetFiresOnSelectOnce [

	self buildWidget.
	presenter roots: roots selecting: nil.
	presenter userSelect: self fileOne.
	self assert: selected asArray equals: #( 'a/f1.st' ).
	self assert: self selectedRow equals: 2
]
