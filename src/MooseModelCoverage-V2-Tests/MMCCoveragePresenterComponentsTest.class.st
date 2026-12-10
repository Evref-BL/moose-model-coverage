"
UI-only structure tests (Spec presenter, no window opened) of MMCCoveragePresenter: it is made of the shared components (code panel, navigation, file tree, filter bar), its thin forwarders answer the inner presenters, it uses the traits MMCTThemed and MMCTTitledPanels, and its theme change rebuilds its palette.
"
Class {
	#name : 'MMCCoveragePresenterComponentsTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'presenter'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> setUp [
	"UI-only: Spec presenters, built as models, no window."

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	fixture := MMCModelNavigatorTest new buildSmallFixture.
	presenter := MMCCoveragePresenter
		             on: (fixture at: #coverage)
		             model: (fixture at: #model)
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testApplyThemeRebuildsThePaletteOnceForARealChange [

	| before after |
	before := presenter palette.
	presenter applyTheme: #light.
	after := presenter palette.
	self assert: after theme equals: #light.
	self deny: after == before.
	presenter applyTheme: #light.
	self assert: presenter palette identicalTo: after
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testApplyUnknownThemeRaisesAndKeepsThePalette [

	| before |
	before := presenter palette.
	self should: [ presenter applyTheme: #pink ] raise: Error.
	self assert: presenter theme equals: #dark.
	self assert: presenter palette identicalTo: before
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testFilterBarIsTheSharedOneWithItsPlaceholder [

	self
		assert: presenter fileFilterBar namePresenter placeholder
		equals: 'Filter files'.
	self assert: presenter fileFilterBar nameText equals: ''
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testForwardersAnswerTheInnerPresenters [

	self
		assert: presenter textPresenter
		identicalTo: presenter codePanel textPresenter.
	self
		assert: presenter treePresenter
		identicalTo: presenter navigationPresenter treePresenter.
	self
		assert: presenter fileListPresenter
		identicalTo: presenter fileTreePresenter treePresenter.
	self
		assert: presenter fileFilterPresenter
		identicalTo: presenter fileFilterBar namePresenter
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testTextMenuHasInspectThenCopy [

	self
		assert:
			((presenter codePanel contextMenuAt: nil) menuGroups first
				 menuItems collect: #name) asArray
		equals: #( 'Inspect' 'Copy' )
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testTextWidgetBuildsWithoutAWindowAndFollowsTheCodePanel [

	| morph |
	morph := presenter codePanel build.
	[
		self assert: presenter codePanel textWidget isNotNil.
		self assert: presenter textPresenter hasAdapter ] ensure: [
		morph delete ]
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testThemeStartsDarkAndCanBeForcedAtCreation [

	self assert: presenter theme equals: #dark.
	self
		assert: (MMCCoveragePresenter
				 on: (fixture at: #coverage)
				 model: (fixture at: #model)
				 theme: #light) theme
		equals: #light
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testTitledPanelsAreFrames [

	| frame |
	frame := presenter
		         titled: 'Source text'
		         around: presenter textPresenter.
	self assert: frame class identicalTo: SpFrameLayout.
	self assert: frame label equals: 'Source text'
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testTreeToggleAndStatusBelongToTheNavigationComponent [

	| navigation |
	navigation := presenter navigationPresenter.
	self
		assert: navigation treePresenter class
		identicalTo: SpTreeTablePresenter.
	self assert: navigation wholeModelTogglePresenter isNotNil.
	self assert: navigation statusPresenter isNotNil
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testUsesTheThemeAndTitledPanelTraits [

	self assert: (MMCCoveragePresenter includesTrait: MMCTThemed).
	self assert: (MMCCoveragePresenter includesTrait: MMCTTitledPanels)
]

{ #category : 'tests' }
MMCCoveragePresenterComponentsTest >> testWindowIsMadeOfTheSharedComponentClasses [

	self
		assert: presenter codePanel class
		identicalTo: MMCCodePanelPresenter.
	self
		assert: presenter navigationPresenter class
		identicalTo: MMCModelNavigationPresenter.
	self
		assert: presenter fileTreePresenter class
		identicalTo: MMCFileTreePresenter.
	self
		assert: presenter fileFilterBar class
		identicalTo: MMCFileFilterBarPresenter
]
