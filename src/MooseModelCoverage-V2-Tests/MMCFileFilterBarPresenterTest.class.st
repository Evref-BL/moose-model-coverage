"
UI-only tests (Spec presenters, nothing opened) of MMCFileFilterBarPresenter: name input with its placeholder, optional mode and type drop lists, callbacks fired once per change.
"
Class {
	#name : 'MMCFileFilterBarPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'bar',
		'changes',
		'typeChanges'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	changes := 0.
	typeChanges := 0.
	bar := MMCFileFilterBarPresenter new.
	bar onChange: [ changes := changes + 1 ].
	bar onTypeChange: [ typeChanges := typeChanges + 1 ]
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testChangesWithoutCallbacksAreIgnored [

	| fresh |
	fresh := MMCFileFilterBarPresenter new.
	fresh useModeList items: #( #a #b ).
	fresh useTypeList items: #( #a #b ).
	self
		shouldnt: [
				fresh namePresenter text: 'x'.
				fresh modePresenter selectItem: #b.
				fresh typePresenter selectItem: #b ]
		raise: Error
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testEmptyingTheNameFiresOnChange [

	bar namePresenter text: 'abc'.
	bar namePresenter text: ''.
	self assert: changes equals: 2.
	self assert: bar nameText equals: ''
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testLayoutHoldsTheNameInputAndTheListsOnceAdded [

	self withModeAndTypeLists.
	self assert: (bar presenters includes: bar namePresenter).
	self assert: (bar presenters includes: bar modePresenter).
	self assert: (bar presenters includes: bar typePresenter)
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testListsAreOptional [

	self assert: bar modePresenter isNil.
	self assert: bar typePresenter isNil
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testModeChangeFiresOnChangeOnlyOnce [

	self withModeAndTypeLists.
	bar modePresenter selectItem: #some.
	self assert: changes equals: 1.
	self assert: typeChanges equals: 0.
	self assert: bar modePresenter selectedItem equals: #some
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testNameInputHasThePlaceholder [

	self
		assert: bar namePresenter class
		identicalTo: SpTextInputFieldPresenter.
	self assert: bar namePresenter placeholder equals: 'Filter files'.
	self assert: bar nameText equals: ''
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testNameTextAnswersWhatIsTyped [

	bar namePresenter text: 'Foo.st'.
	self assert: bar nameText equals: 'Foo.st'
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testTypeChangeFiresOnTypeChangeOnly [

	self withModeAndTypeLists.
	bar typePresenter selectItem: #b.
	self assert: typeChanges equals: 1.
	self assert: changes equals: 0.
	self assert: bar typePresenter selectedItem equals: #b
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testTypingFiresOnChangeOnce [

	bar namePresenter text: 'abc'.
	self assert: changes equals: 1.
	self assert: typeChanges equals: 0.
	bar namePresenter text: 'abcd'.
	self assert: changes equals: 2
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testUseModeListAnswersTheDropListAndAddsItOnce [

	| list |
	list := bar useModeList.
	self assert: list class identicalTo: SpDropListPresenter.
	self assert: bar modePresenter identicalTo: list.
	self assert: bar useModeList identicalTo: list.
	self assert: bar typePresenter isNil
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> testUseTypeListAnswersTheDropListAndAddsItOnce [

	| list |
	list := bar useTypeList.
	self assert: list class identicalTo: SpDropListPresenter.
	self assert: bar typePresenter identicalTo: list.
	self assert: bar useTypeList identicalTo: list.
	self assert: bar modePresenter isNil
]

{ #category : 'tests' }
MMCFileFilterBarPresenterTest >> withModeAndTypeLists [
	"Add the two drop lists with some items, then reset the counters (filling the lists selects their first item)."

	bar useModeList items: #( #all #some #none ).
	bar useTypeList items: #( #a #b #c ).
	changes := 0.
	typeChanges := 0
]
