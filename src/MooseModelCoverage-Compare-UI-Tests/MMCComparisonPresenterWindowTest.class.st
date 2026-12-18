"
MMCComparisonPresenter in a real window (needs a World): wiring of the widgets to the actions, theme, incomparable banner, and that closing leaves no window behind. Each test opens and closes only its own window. UI-only: never run on the CI.
"
Class {
	#name : 'MMCComparisonPresenterWindowTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testApplyingTheLightThemeKeepsTheTextAndRebuildsTheHighlights [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter applyTheme: #light.
			self assert: presenter theme equals: #light.
			self assert: presenter decorators size equals: 10.
			self
				assert: presenter textPresenter text asString
				equals: self zoneText ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testChoosingATypeRestrictsFilesAndZones [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter typePresenter selectItem: 'Class'.
			self
				assert: (self rowNamesOf: presenter) asArray
				equals: #( 'f1.txt' ).
			self assert: presenter compactZonesPresenter items size equals: 3 ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testChoosingTheModeFiltersTheFiles [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter modePresenter selectItem: #identical.
			self
				assert: (self rowNamesOf: presenter) asArray
				equals: #( 'f3.txt' ) ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testClickingTheZonesOfTheCompactListWalksTheZones [
	"Formerly the next / previous buttons: the zones of the second file are now walked by selecting them in the compact list."

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectNode: (presenter fileNodeNamed: 'f2.txt').
			presenter compactZonesPresenter selectIndex: 1.
			self
				assert: presenter state navigator positionText
				equals: 'zone 1 / 2'.
			self
				assert: presenter textPresenter selectionInterval
				equals: (4 to: 6).
			presenter compactZonesPresenter selectIndex: 2.
			self
				assert: presenter state navigator positionText
				equals: 'zone 2 / 2'.
			self
				assert: presenter textPresenter selectionInterval
				equals: (8 to: 9) ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testIncomparableComparisonOpensItsBannerWithoutError [

	| presenter |
	presenter := self incomparablePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert:
				(presenter bannerLines first beginsWith: 'Comparison impossible: ').
			self assert: presenter fileRoots isEmpty.
			self assert: presenter textPresenter text asString equals: ''.
			self deny: presenter infosButton isEnabled.
			self deny: presenter compactZonesPresenter isEnabled.
			self deny: presenter navigationAPresenter treePresenter isEnabled.
			self deny: presenter navigationBPresenter treePresenter isEnabled.
			self deny: presenter namePresenter isEnabled ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testOpenOnTwoModelsWithDifferentRootsOpensTheBanner [
	"openOn:and: on two empty models without root folder is incomparable: it opens, answers the presenter and computes nothing."

	| before presenter |
	World ifNil: [ self skip: 'no world' ].
	before := self windowCount.
	[
		presenter := MMCComparisonPresenter openOn: nil and: nil.
		openedWindow := presenter window.
		self assert: self windowCount equals: before + 1.
		self deny: presenter comparison isComparable ] ensure: [
			openedWindow ifNotNil: [ :window |
					[ window close ]
						on: Error
						do: [ :e | e return ] ].
			openedWindow := nil ].
	self assert: self windowCount equals: before
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testOpeningAddsOneWindowAndClosingItLeavesNone [

	| before |
	World ifNil: [ self skip: 'no world' ].
	before := self windowCount.
	self withOpenWindowOf: self typedPresenter do: [ :window |
			self assert: self windowCount equals: before + 1.
			self assert: window isOpen ].
	self assert: self windowCount equals: before
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testSelectingARowShowsItsText [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectNode: (presenter fileNodeNamed: 'f2.txt').
			self assert: (self selectedNameOf: presenter) equals: 'f2.txt'.
			self
				assert: presenter textPresenter text asString
				equals: 'abcdefghij'.
			self assert: presenter decorators size equals: 3 ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testSelectingAZoneInTheListMovesTheNavigation [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter compactZonesPresenter selectIndex: 2.
			self
				assert: presenter state navigator positionText
				equals: 'zone 2 / 6'.
			self
				assert: presenter textPresenter selectionInterval
				equals: (8 to: 13) ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testTextWidgetIsBuiltAndShowsTheFirstFile [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert: presenter textPresenter adapter widget notNil.
			self
				assert: presenter textPresenter text asString
				equals: self zoneText.
			self assert: presenter decorators size equals: 10 ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testTypingInTheNameFieldFiltersTheFiles [

	| presenter |
	presenter := self typedPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter namePresenter text: 'f2'.
			self
				assert: (self rowNamesOf: presenter) asArray
				equals: #( 'f2.txt' ).
			self assert: (self selectedNameOf: presenter) isNil.
			presenter namePresenter text: ''.
			self assert: (self rowNamesOf: presenter) size equals: 3 ]
]

{ #category : 'tests' }
MMCComparisonPresenterWindowTest >> testWindowTitleIsTheOneOfThePresenter [

	| presenter |
	presenter := self typedPresenter.
	self
		withOpenWindowOf: presenter
		do: [ :window |
		self assert: window title equals: presenter windowTitle ]
]
