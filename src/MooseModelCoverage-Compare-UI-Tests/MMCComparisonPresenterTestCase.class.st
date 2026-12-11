"
Abstract fixture of the tests of MMCComparisonPresenter (Spec). Builds presenters on the typed fixture (f1 zone file, f2, f3), opens real windows safely and closes only the window it opened. Not a CI fixture: UI-only.
"
Class {
	#name : 'MMCComparisonPresenterTestCase',
	#superclass : 'MMCComparisonUITestCase',
	#instVars : [
		'openedWindow',
		'presenters'
	],
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> assertBothFlamesAreOnTheirLinesOf: aPresenter [
	"Every box of the flame of A and of the flame of B starts and ends on the lines of its first and last characters, within the designed inset (10 % of a line, centred) + 1 pixel, and never outside of them: the boxes keep the same lines whatever the zoom."

	| count |
	count := 0.
	{
		aPresenter flameRulerA.
		aPresenter flameRulerB } do: [ :ruler |
			(self boxOffsetsOfRuler: ruler in: aPresenter) do: [ :each |
					| tolerance |
					count := count + 1.
					tolerance := each third * 0.1 + 1.
					self assert: each first abs <= tolerance.
					self assert: each second abs <= tolerance.
					self assert: each first >= -1.
					self assert: each second <= 1 ] ].
	self assert: count > 0 description: 'no flame box to check'
]

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> boxOffsetsOfRuler: aRuler in: aPresenter [
	"For each frame of aRuler: { top of its box minus the top of the line of its first character. bottom of its box minus the bottom of the line of its last character. height of the first line } (world coordinates)."

	| origin |
	origin := aPresenter textWidget textArea boundsInWorld top.
	^ aRuler frames collect: [ :frame |
			  | box first last |
			  box := aRuler boundsOf: frame.
			  self assert: box notNil.
			  first := self paragraphLineOf: frame in: aPresenter first: true.
			  last := self paragraphLineOf: frame in: aPresenter first: false.
			  {
				  (box top - (first top + origin)).
				  (box bottom - (last bottom + origin)).
				  first height } ]
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> closeInfosOfPresenters [
	"Close, through their own reference, the infos windows opened by the presenters of this test."

	presenters ifNil: [ ^ self ].
	presenters do: [ :each |
			[ each closeInfos ]
				on: Error
				do: [ :e | e return ] ].
	presenters := nil
]

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> fontSizeOf: aPresenter [

	^ aPresenter textWidget textArea font pointSize
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> incomparablePresenter [
	"Not opened presenter on two models whose root folders differ."

	^ self presenterOn: self incomparableComparison
]

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> longPresenter [
	"Not opened presenter on the long fixture (a 61 line file long.java among the tree files), every file computed."

	^ self presenterOn: self computedLongComparison
]

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> numberRulersOf: aPresenter [

	^ aPresenter textWidget rulers select: [ :each |
		  each key = #mmcLineNumbers ]
]

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> paragraphLineOf: aFrame in: aPresenter first: aBoolean [
	"The paragraph line of the first (or last) character of aFrame."

	| position |
	position := aBoolean
		            ifTrue: [ aFrame interval first ]
		            ifFalse: [ aFrame interval last ].
	^ aPresenter textWidget textArea paragraph lines detect: [ :each |
		  each first <= position and: [ position <= each last ] ]
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> presenterOn: aComparison [
	"Not opened presenter on aComparison, remembered so that tearDown closes its infos window (if a test opened one)."

	^ self register: (MMCComparisonPresenter forComparison: aComparison)
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> register: aPresenter [

	presenters ifNil: [ presenters := OrderedCollection new ].
	presenters add: aPresenter.
	^ aPresenter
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

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> tearDown [
	"Close only the windows this test opened, through their own references (the infos windows first)."

	self closeInfosOfPresenters.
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

	^ self presenterOn: self computedTreeComparison
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> typedPresenter [
	"Not opened presenter on the typed fixture: f1.txt (zone file, divergence 14), f2.txt (5) and f3.txt (0), every file computed."

	^ self presenterOn: self computedTypedComparison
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

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> windowCount [

	^ World submorphs count: [ :each | each isKindOf: SpWindow ]
]

{ #category : 'helpers' }
MMCComparisonPresenterTestCase >> withOpenWindowOf: aPresenter do: aBlock [
	"Open aPresenter in a forked process (15 s limit), evaluate aBlock with the window, and always close it (own reference only, the infos window of the presenter first), then check that the number of SpWindow is back to what it was. Skipped without World."

	| semaphore timedOut openError windowsBefore |
	World ifNil: [ self skip: 'no world' ].
	windowsBefore := self windowCount.
	self register: aPresenter.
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
			[ aPresenter closeInfos ]
				on: Error
				do: [ :e | e return ].
			openedWindow ifNotNil: [
					[ openedWindow close ]
						on: Error
						do: [ :e | e return ] ].
			openedWindow := nil.
			self assert: self windowCount equals: windowsBefore ]
]

{ #category : 'helpers - zoom' }
MMCComparisonPresenterTestCase >> zoomOf: aPresenter to: aPercent [
	"Zoom the code panel of aPresenter (one zoom for the text and both flames) and let Morphic lay the text out."

	aPresenter codePanel zoomPercent: aPercent.
	self waitUpTo: 400 until: [ false ]
]
