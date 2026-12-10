"
UI-only structure tests of MMCComparisonPresenter: it is built from the same shared components as the coverage window (code panel, navigation, file tree, filter bar), the forwarders answer the inner presenters, the text menu has Copy only, the filter matching nothing shows the empty message, and the two flame rulers follow the text cursor (one real window, closed by reference by withOpenWindowOf:do:).
"
Class {
	#name : 'MMCComparisonPresenterComponentsTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> filterBarOf: aPresenter [
	"The shared filter bar (no accessor on the presenter: read from its slot)."

	^ aPresenter instVarNamed: 'filterBar'
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testCoverageWindowTextMenuHasInspectThenCopyAndTheComparisonOneCopyOnly [
	"The same code panel class, configured differently: Inspect only with an entity block."

	| panel |
	panel := MMCCodePanelPresenter new.
	self
		assert:
			((panel contextMenuAt: nil) menuGroups first menuItems collect:
				 #name) asArray
		equals: #( 'Copy' ).
	panel entityAtPositionBlock: [ :position | nil ].
	self
		assert:
			((panel contextMenuAt: nil) menuGroups first menuItems collect:
				 #name) asArray
		equals: #( 'Inspect' 'Copy' )
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testFilterBarHasTheModeAndTypeLists [

	| bar |
	bar := self filterBarOf: self treePresenter.
	self assert: bar modePresenter isNotNil.
	self assert: bar typePresenter isNotNil.
	self assert: bar namePresenter placeholder equals: 'Filter files'
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testFilterMatchingNothingShowsTheEmptyMessage [

	| presenter message |
	presenter := self treePresenter.
	message := presenter fileTreePresenter messagePresenter.
	self deny: message isVisible.
	presenter namePresenter text: 'zzzzzzzz'.
	self assert: presenter fileRoots isEmpty.
	self assert: message label equals: 'No file to show'.
	self assert: message isVisible.
	presenter namePresenter text: ''.
	self deny: message isVisible.
	self assert: presenter fileRoots size equals: 3
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testFlamesFollowTheTextCursor [
	"Moving the selection of the text moves the cursor of BOTH flame rulers (the installer subscribes them to the selection of the text widget)."

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter codePanel selectionInterval: (2 to: 3).
			self assert: presenter flameRulerA cursorPosition equals: 2.
			self assert: presenter flameRulerB cursorPosition equals: 2.
			self assert: presenter flameRulerA cursorFrames isNotEmpty.
			self assert: presenter flameRulerB cursorFrames isNotEmpty.
			presenter codePanel selectionInterval: (8 to: 8).
			self assert: presenter flameRulerA cursorPosition equals: 8.
			self assert: presenter flameRulerB cursorPosition equals: 8 ]
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testForwardersAnswerTheInnerPresenters [

	| presenter bar |
	presenter := self treePresenter.
	bar := self filterBarOf: presenter.
	self
		assert: presenter textPresenter
		identicalTo: presenter codePanel textPresenter.
	self
		assert: presenter filesPresenter
		identicalTo: presenter fileTreePresenter treePresenter.
	self assert: presenter namePresenter identicalTo: bar namePresenter.
	self assert: presenter modePresenter identicalTo: bar modePresenter.
	self assert: presenter typePresenter identicalTo: bar typePresenter
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testPresenterUsesTheThemeAndTitledPanelTraits [

	self assert: (MMCComparisonPresenter includesTrait: MMCTThemed).
	self assert: (MMCComparisonPresenter includesTrait: MMCTTitledPanels).
	self assert: self treePresenter theme equals: #dark
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testTextMenuHasCopyOnly [

	| presenter |
	presenter := self treePresenter.
	self
		assert:
			((presenter codePanel contextMenuAt: nil) menuGroups first
				 menuItems collect: #name) asArray
		equals: #( 'Copy' )
]

{ #category : 'tests' }
MMCComparisonPresenterComponentsTest >> testWindowIsMadeOfTheSharedComponentClasses [

	| presenter |
	presenter := self treePresenter.
	self
		assert: presenter codePanel class
		identicalTo: MMCCodePanelPresenter.
	self
		assert: presenter navigationAPresenter class
		identicalTo: MMCModelNavigationPresenter.
	self
		assert: presenter navigationBPresenter class
		identicalTo: MMCModelNavigationPresenter.
	self
		assert: presenter fileTreePresenter class
		identicalTo: MMCFileTreePresenter.
	self
		assert: (self filterBarOf: presenter) class
		identicalTo: MMCFileFilterBarPresenter
]
