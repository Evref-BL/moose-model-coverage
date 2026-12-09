"
Abstract fixture of the tests of MMCComparisonPresenter (Spec). Builds presenters on the typed fixture (f1 zone file, f2, f3), opens real windows safely and closes only the window it opened. Not a CI fixture: UI-only.
"
Class {
	#name : 'MMCComparisonPresenterTestCase',
	#superclass : 'MMCComparisonUITestCase',
	#instVars : [
		'openedWindow'
	],
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> incomparablePresenter [
	"Not opened presenter on two models whose root folders differ."

	^ MMCComparisonPresenter forComparison: self incomparableComparison
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> rowNamesOf: aPresenter [
	"The relative names of the files listed by the tree, flat, in tree order (folders are not listed)."

	^ (aPresenter fileRoots flatCollect: [ :each | each files ])
		  collect: [ :each | each relativeName ]
]

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> selectedNameOf: aPresenter [

	^ aPresenter state selectedFile ifNotNil: [ :file |
		  file relativeName ]
]

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> tearDown [
	"Close only the window this test opened, through its own reference."

	openedWindow ifNotNil: [ :window |
			[ window close ]
				on: Error
				do: [ :e | e return ] ].
	openedWindow := nil.
	super tearDown
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> topNamesOf: aPresenter [
	"The names of the top level nodes of the tree, in order."

	^ aPresenter fileRoots collect: [ :each | each name ]
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> treePresenter [
	"Not opened presenter on the tree fixture (a/F1.java, a/b/F2.java, G.java, gone.txt), every file computed."

	^ MMCComparisonPresenter forComparison: self computedTreeComparison
]

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> typedPresenter [
	"Not opened presenter on the typed fixture: f1.txt (zone file, divergence 14), f2.txt (5) and f3.txt (0), every file computed."

	^ MMCComparisonPresenter forComparison: self computedTypedComparison
]

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> waitUpTo: someMilliseconds until: aBlock [
	"Let Morphic run (200 ms steps) until aBlock is true or someMilliseconds elapsed. Answer the final value of aBlock."

	| waited |
	waited := 0.
	[ aBlock value or: [ waited >= someMilliseconds ] ] whileFalse: [
			(Delay forMilliseconds: 200) wait.
			World doOneCycle.
			waited := waited + 200 ].
	^ aBlock value
]

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> windowCount [

	^ World submorphs count: [ :each | each isKindOf: SpWindow ]
]

{ #category : 'fixtures' }
MMCComparisonPresenterTestCase >> withOpenWindowOf: aPresenter do: aBlock [
	"Open aPresenter in a forked process (15 s limit), evaluate aBlock with the window, and always close it (own reference only), then check that the number of SpWindow is back to what it was. Skipped without World."

	| semaphore timedOut openError windowsBefore |
	World ifNil: [ self skip: 'no world' ].
	windowsBefore := self windowCount.
	semaphore := Semaphore new.
	openError := nil.
	[
		[
			[ openedWindow := aPresenter open ]
				on: Error
				do: [ :e | openError := e ] ] ensure: [ semaphore signal ] ] fork.
	[
		timedOut := semaphore waitTimeoutSeconds: 15.
		self
			deny: timedOut
			description: 'the window did not open within 15 seconds'.
		self
			assert: openError isNil
			description: 'open raised ' , openError class name.
		self waitUpTo: 400 until: [ false ].
		aBlock value: openedWindow ] ensure: [
			openedWindow ifNotNil: [
					[ openedWindow close ]
						on: Error
						do: [ :e | e return ] ].
			openedWindow := nil.
			self assert: self windowCount equals: windowsBefore ]
]
