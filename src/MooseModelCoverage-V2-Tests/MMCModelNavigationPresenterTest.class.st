"
Tests of MMCModelNavigationPresenter (tree of the entities of an MMCModelNavigator over a status label) on the small fixture of MMCModelNavigatorTest. UI-ONLY: instantiating a SpPresenter is kept out of the headless CI run (excluded from .smalltalk.ston). Most tests need no window (the tree is only built as a model); one test opens a real window and closes it by reference.
"
Class {
	#name : 'MMCModelNavigationPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'navigator',
		'presenter',
		'selected',
		'openedWindows',
		'coveragePresenters'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> entity: aKey [

	^ fixture at: aKey
]

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> newNavigator [

	^ MMCModelNavigator
		  on: (fixture at: #model)
		  coverage: (fixture at: #coverage)
]

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> newPresenterOn: aNavigator [
	"Answer a presenter on aNavigator that records the entities given to its select callback in selected."

	^ (MMCModelNavigationPresenter on: aNavigator)
		  onSelect: [ :entity | selected add: entity ];
		  yourself
]

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> rootLabels [

	^ presenter treePresenter roots collect: [ :each |
		  presenter entityLabelFor: each ]
]

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> setUp [
	"Headless tests: the presenters are built as models, no window. Skipped when there is no World (UI-only class)."

	super setUp.
	World ifNil: [ self skip: 'no world' ].
	openedWindows := OrderedCollection new.
	coveragePresenters := OrderedCollection new.
	fixture := MMCModelNavigatorTest new buildSmallFixture.
	navigator := self newNavigator.
	selected := OrderedCollection new.
	presenter := self newPresenterOn: navigator
]

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> tearDown [
	"Close only the windows opened by this test (by reference), delete only the temporary folders created by this test."

	(openedWindows ifNil: [ #(  ) ]) do: [ :each |
			[ each close ]
				on: Error
				do: [ :e | e return ] ].
	(coveragePresenters ifNil: [ #(  ) ]) do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ].
			[
				each model rootFolder ifNotNil: [ :root |
						| ref |
						ref := root asFileReference.
						(ref isDirectory and: [ ref basename beginsWith: 'mmc-' ])
							ifTrue: [ ref ensureDeleteAll ] ] ]
				on: Error
				do: [ :e | e return ] ].
	super tearDown
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testChildrenOfEntities [

	self
		assert: (presenter childrenOf: (self entity: #pkgA)) asArray
		equals: { (self entity: #alpha) }.
	self
		assert: (presenter childrenOf: (self entity: #alpha)) size
		equals: 2.
	self assert: (presenter childrenOf: (self entity: #run)) isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testChildrenWithoutNavigatorAreEmpty [

	presenter navigator: nil.
	self assert: (presenter childrenOf: (self entity: #alpha)) isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testContextMenuBlockAnsweringNilGivesNoMenu [

	presenter contextMenuBlock: [ :entity | nil ].
	self userSelect: (self entity: #alpha).
	self assert: presenter contextMenu isNil
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testContextMenuBlockReceivesSelectedEntity [

	| received menu |
	menu := SpMenuPresenter new.
	presenter contextMenuBlock: [ :entity |
			received := entity.
			menu ].
	self userSelect: (self entity: #alpha).
	self assert: presenter contextMenu identicalTo: menu.
	self assert: received identicalTo: (self entity: #alpha)
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testCoveredEntityHasDefaultColor [

	self assert: (presenter colorFor: (self entity: #alpha)) isNil.
	self assert: (presenter colorFor: (self entity: #run)) isNil
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testCustomEmptyMessage [

	presenter emptyMessage: 'Nothing here'.
	presenter navigator: nil.
	self assert: presenter statusPresenter label equals: 'Nothing here'
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testCustomUncoveredColorBlock [

	presenter uncoveredColorBlock: [ Color red ].
	self
		assert: (presenter colorFor: (self entity: #pkgA))
		equals: Color red.
	self assert: (presenter colorFor: (self entity: #alpha)) isNil
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testCustomWarningIconBlockReceivesTheEntity [

	| received marker |
	marker := Form extent: 3 @ 3.
	received := OrderedCollection new.
	presenter warningIconBlock: [ :entity |
			received add: entity.
			marker ].
	self
		assert: (presenter warningIconFor: (self entity: #alpha))
		identicalTo: marker.
	self assert: received asArray equals: { (self entity: #alpha) }
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testDefaultEmptyRootsMessageIsNotEmpty [

	self assert: presenter emptyRootsMessage isEmpty not
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testDefaultWarningIconForEntityWithoutSourceAnchor [

	self assert: (presenter warningIconFor: (self entity: #alpha)) notNil.
	self
		assert: (presenter warningIconFor: (self entity: #alpha))
		equals: (Smalltalk ui icons iconNamed: #smallWarning)
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testLabelIsTypeNameThenLabel [

	self
		assert: (presenter entityLabelFor: (self entity: #alpha))
		equals: 'Class Alpha'.
	self
		assert: (presenter entityLabelFor: (self entity: #run))
		equals: 'Method run'.
	self
		assert: (presenter entityLabelFor: (self entity: #count))
		equals: 'Attribute count'
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testNavigatorIsKept [

	self assert: presenter navigator identicalTo: navigator.
	self assert: (presenter navigator: navigator) identicalTo: presenter
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testNilNavigatorIsAllowedAtCreation [

	| empty |
	empty := MMCModelNavigationPresenter on: nil.
	self assert: empty navigator isNil.
	self assert: empty statusPresenter label equals: 'No Moose model'.
	self assert: empty selectedEntity isNil
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testNoContextMenuBlockGivesTheDefaultMenu [
	"Without contextMenuBlock: the default menu is answered: Inspect only, enabled iff an entity is selected."

	| menu item |
	menu := presenter contextMenu.
	self assert: menu isNotNil.
	item := menu menuGroups first menuItems first.
	self assert: item name equals: 'Inspect'.
	self deny: menu menuGroups first menuItems first isEnabled value.
	self userSelect: (self entity: #alpha).
	menu := presenter contextMenu.
	self assert: menu menuGroups size equals: 1.
	self assert: menu menuGroups first menuItems size equals: 1.
	item := menu menuGroups first menuItems first.
	self assert: item name equals: 'Inspect'.
	self assert: item isEnabled value
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testOutputsMatchMMCCoveragePresenter [
	"The label, colour and warning icon are the ones of the MMCCoveragePresenter the code was extracted from, on the same navigator."

	| old nav mine entities |
	old := MMCCoveragePresenter newMultiFileExample.
	coveragePresenters add: old.
	nav := old instVarNamed: #navigator.
	nav ifNil: [ self skip: 'the example has no navigator' ].
	mine := MMCModelNavigationPresenter on: nav.
	entities := OrderedCollection new.
	nav roots do: [ :root |
			entities add: root.
			entities addAll: (nav childrenOf: root) ].
	self assert: entities isEmpty not.
	entities do: [ :each |
			self
				assert: (mine entityLabelFor: each)
				equals: (old treeLabelFor: each).
			self assert: (mine colorFor: each) equals: (old treeColorFor: each).
			self
				assert: (mine warningIconFor: each) isNil
				equals: (old warningIconFor: each) isNil ]
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testOutputsMatchMMCCoveragePresenterOnSmallFixtureEntities [
	"Same comparison by hand: the small fixture has no SourceAnchor, so the icon is the shared warning icon."

	#( #pkgA #pkgB #alpha #run #count #beta #stop ) do: [ :key |
			| entity |
			entity := self entity: key.
			self
				assert: (presenter entityLabelFor: entity)
				equals:
				(navigator typeNameOf: entity) , ' ' , (navigator labelOf: entity).
			self
				assert: (presenter colorFor: entity) isNil
				equals: (navigator isCovered: entity).
			self
				assert: (presenter warningIconFor: entity) isNil
				equals: (navigator hasSourceAnchor: entity) ]
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testRealWindowShowsTreeAndSelection [
	"Opens ONE window with the presenter and closes it by reference."

	| window before during widget |
	before := SpWindow allInstances size.
	window := presenter open.
	openedWindows add: window.
	during := SpWindow allInstances size.
	self assert: during >= (before + 1).
	self assert: presenter treePresenter hasAdapter.
	widget := presenter treePresenter adapter widget.
	self assert: widget notNil.
	self assert: self rootLabels size equals: 2.
	self assert: presenter selectedEntity isNil.
	widget selectIndex: 1.
	self
		assert: presenter selectedEntity
		identicalTo: presenter treePresenter roots first.
	self
		assert: selected asArray
		equals: { presenter treePresenter roots first }.
	presenter selectEntity: (self entity: #run).
	self
		assert: presenter selectedEntity
		identicalTo: (self entity: #run).
	self assert: selected size equals: 1.
	window close.
	self deny: window isOpen.
	self assert: SpWindow allInstances size <= during
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testRefreshClearsSelectionWithoutCallback [

	self userSelect: (self entity: #alpha).
	selected removeAll.
	presenter refresh.
	self assert: presenter selectedEntity isNil.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testRefreshIsIdempotent [

	presenter refresh.
	presenter refresh.
	self
		assert: self rootLabels asArray
		equals: #( 'Package pkgA' 'Package pkgB' ).
	self assert: presenter statusPresenter label equals: ''.
	self assert: presenter selectedEntity isNil.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testReplacingNavigatorByAnotherOneShowsItsRoots [

	presenter navigator: self newNavigator.
	self assert: presenter treePresenter roots size equals: 2.
	self assert: presenter statusPresenter label equals: ''
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testReplacingNavigatorKeepsNoStaleSelection [

	self userSelect: (self entity: #alpha).
	selected removeAll.
	presenter navigator: nil.
	self assert: presenter selectedEntity isNil.
	presenter navigator: navigator.
	self assert: presenter selectedEntity isNil.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testRootsAreTheTwoPackages [

	self assert: presenter treePresenter roots size equals: 2.
	self
		assert: self rootLabels asArray
		equals: #( 'Package pkgA' 'Package pkgB' )
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testSelectEntityDoesNotFireCallback [

	presenter selectEntity: (self entity: #run).
	self
		assert: presenter selectedEntity
		identicalTo: (self entity: #run).
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testSelectEntityIsNotSynchronizingAfterwards [

	presenter selectEntity: (self entity: #run).
	self deny: presenter isSynchronizing
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testSelectEntityNilClearsSelectionWithoutCallback [

	presenter selectEntity: (self entity: #run).
	presenter selectEntity: nil.
	self assert: presenter selectedEntity isNil.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testSelectEntityNotInTreeDoesNotFail [

	| stranger |
	stranger := MMCModelNavigatorTest new
		            named: FamixJavaClass
		            name: 'Stranger'.
	presenter selectEntity: (self entity: #run).
	self shouldnt: [ presenter selectEntity: stranger ] raise: Error.
	self assert: presenter selectedEntity isNil.
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testSelectedEntityIsNilWhenNothingSelected [

	self assert: presenter selectedEntity isNil
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testStatusIsEmptyWithRoots [

	self assert: presenter statusPresenter label equals: ''
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testStatusWithoutNavigatorIsEmptyMessage [

	presenter navigator: nil.
	self assert: presenter statusPresenter label equals: 'No Moose model'.
	self assert: presenter treePresenter roots isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testStatusWithoutRootsIsEmptyRootsMessage [

	| emptyNavigator helper |
	helper := MMCModelNavigatorTest new.
	emptyNavigator := MMCModelNavigator
		                  on: (fixture at: #model)
		                  coverage:
		                  (helper coverageOfSize: 100 regions: #(  )).
	presenter emptyRootsMessage: 'No roots'.
	presenter navigator: emptyNavigator.
	self assert: emptyNavigator roots isEmpty.
	self assert: presenter statusPresenter label equals: 'No roots'.
	self assert: presenter treePresenter roots isEmpty
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testSynchronizingDoRestoresFlagEvenOnError [

	self assert: presenter isSynchronizing not.
	presenter synchronizingDo: [ self assert: presenter isSynchronizing ].
	[ presenter synchronizingDo: [ Error signal ] ]
		on: Error
		do: [ :e | e return ].
	self deny: presenter isSynchronizing
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testUncoveredEntityIsGrey [

	self
		assert: (presenter colorFor: (self entity: #pkgA))
		equals: (Color gray: 0.55).
	self assert: presenter uncoveredColor equals: (Color gray: 0.55)
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testUserSelectionFiresCallbackOnceWithTheEntity [

	self userSelect: (self entity: #alpha).
	self
		assert: presenter selectedEntity
		identicalTo: (self entity: #alpha).
	self assert: selected asArray equals: { (self entity: #alpha) }
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testUserSelectionOfDeeperEntity [

	self userSelect: (self entity: #run).
	self
		assert: presenter selectedEntity
		identicalTo: (self entity: #run).
	self assert: selected asArray equals: { (self entity: #run) }
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testUserSelectionWithoutCallbackIsHarmless [

	| bare |
	bare := MMCModelNavigationPresenter on: navigator.
	self
		shouldnt: [
				bare treePresenter selectPath:
					(navigator pathTo: (self entity: #alpha)) ]
		raise: Error.
	self assert: bare selectedEntity identicalTo: (self entity: #alpha)
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testWholeModelToggleIsDisabledWithoutNavigator [

	self assert: presenter wholeModelTogglePresenter isEnabled.
	presenter navigator: nil.
	self deny: presenter wholeModelTogglePresenter isEnabled
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testWholeModelToggleIsHiddenByDefault [

	self deny: presenter showsWholeModelToggle.
	self deny: (presenter layout children includes:
			 presenter wholeModelTogglePresenter)
]

{ #category : 'tests' }
MMCModelNavigationPresenterTest >> testWholeModelToggleIsShownWhenEnabled [

	presenter showsWholeModelToggle: true.
	self assert: presenter showsWholeModelToggle.
	self assert: (presenter layout children includes:
			 presenter wholeModelTogglePresenter).
	self
		assert: presenter wholeModelTogglePresenter label
		equals: 'Whole model'
]

{ #category : 'helpers' }
MMCModelNavigationPresenterTest >> userSelect: anEntity [
	"Select anEntity through the tree presenter, as the user would (the callback fires)."

	presenter treePresenter selectPath: (navigator pathTo: anEntity)
]
