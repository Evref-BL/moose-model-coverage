"
UI-only tests (skipped without World) of the context menu, the inspect action, the status placement and the realign wrapper of MMCModelNavigationPresenter. No window is opened.
"
Class {
	#name : 'MMCModelNavigationMenuTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'navigator',
		'presenter',
		'selected'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> entity: aKey [

	^ fixture at: aKey
]

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> isEnabled: anItem [

	| enabled |
	enabled := anItem isEnabled.
	^ enabled isBlock
		  ifTrue: [ enabled value ]
		  ifFalse: [ enabled ]
]

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> itemsOf: aMenu [
	"All the items of all the groups of a menu."

	^ aMenu menuGroups
		  inject: OrderedCollection new
		  into: [ :all :group |
				  all
					  addAll: group menuItems;
					  yourself ]
]

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> itemsWithExtras: aBlock [
	"The items of the menu built with the extra items block aBlock, after selecting alpha."

	presenter extraMenuItemsBlock: aBlock.
	self userSelect: (self entity: #alpha).
	^ self itemsOf: presenter contextMenu
]

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> namesOf: aMenu [

	^ (self itemsOf: aMenu) collect: [ :each | each name ] as: Array
]

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> setUp [
	"No window is opened; skipped without World."

	super setUp.
	World ifNil: [ self skip: 'no world' ].
	fixture := MMCModelNavigatorTest new buildSmallFixture.
	navigator := MMCModelNavigator
		             on: (fixture at: #model)
		             coverage: (fixture at: #coverage).
	selected := OrderedCollection new.
	presenter := (MMCModelNavigationPresenter on: navigator)
		             onSelect: [ :entity | selected add: entity ];
		             yourself
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testContextMenuBlockOverridesTheDefaultMenuAndExtras [

	| custom |
	custom := SpMenuPresenter new.
	presenter extraMenuItemsBlock: [ :entity | self fail: 'not used' ].
	presenter contextMenuBlock: [ :entity | custom ].
	self assert: presenter contextMenu == custom.
	presenter contextMenuBlock: [ :entity | nil ].
	self assert: presenter contextMenu isNil
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testDefaultInspectActionIsAOneArgumentBlock [
	"The default action opens the inspector: only its shape is checked, it is not evaluated."

	self assert: presenter inspectAction isBlock.
	self assert: presenter inspectAction numArgs equals: 1
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testDefaultMenuIsBuiltAnewAtEachCall [

	self deny: presenter contextMenu == presenter contextMenu
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testExtraItemsAreAppendedAfterInspectAndConfigured [
	"One-argument blocks configure the new item; ready items are added as they are."

	| items ready |
	ready := SpMenuItemPresenter new
		         name: 'Ready';
		         yourself.
	items := self itemsWithExtras: [ :entity |
			         {
				         [ :item |
					         item
						         name: 'Configured';
						         enabled: false ].
				         ready } ].
	self
		assert: (items collect: [ :each | each name ] as: Array)
		equals: #( 'Inspect' 'Configured' 'Ready' ).
	self deny: (self isEnabled: items second).
	self assert: items third == ready
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testExtraItemsBlockAnsweringNilDoesNotBreakTheMenu [
	"A block answering nil must not fail: the menu keeps its Inspect item."

	| items |
	items := self itemsWithExtras: [ :entity | nil ].
	self assert: items size equals: 1.
	self assert: items first name equals: 'Inspect'
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testExtraItemsBlockAnsweringNilOrEmptyKeepsOnlyInspect [
	"An empty answer gives the Inspect item only."

	| items |
	items := self itemsWithExtras: [ :entity | #(  ) ].
	self assert: items size equals: 1.
	self assert: items first name equals: 'Inspect'
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testExtraItemsBlockReceivesTheSelectedEntityAndNilWithoutSelection [

	| received |
	received := OrderedCollection new.
	presenter extraMenuItemsBlock: [ :entity |
			received add: entity.
			#(  ) ].
	presenter contextMenu.
	self userSelect: (self entity: #alpha).
	presenter contextMenu.
	self assert: received size equals: 2.
	self assert: received first isNil.
	self assert: received second == (self entity: #alpha)
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testInspectActionReceivesTheEntityExactlyOnce [

	| calls |
	calls := OrderedCollection new.
	presenter inspectAction: [ :entity | calls add: entity ].
	self userSelect: (self entity: #beta).
	self itemsOf: presenter contextMenu.
	(self itemsOf: presenter contextMenu) first action cull: nil.
	self assert: calls size equals: 1.
	self assert: calls first == (self entity: #beta).
	self assert: presenter inspectAction isBlock
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testInspectSelectedEntityWithoutSelectionDoesNothing [

	| calls |
	calls := OrderedCollection new.
	presenter inspectAction: [ :entity | calls add: entity ].
	presenter inspectSelectedEntity.
	self assert: calls isEmpty.
	self userSelect: (self entity: #alpha).
	presenter inspectSelectedEntity.
	self assert: calls size equals: 1.
	self assert: calls first == (self entity: #alpha)
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testRealignWrapperIsCalledAroundTheRealignment [

	| log |
	log := OrderedCollection new.
	presenter realignWrapper: [ :realign |
			log add: #before.
			realign value.
			log add: #after ].
	presenter realignTreeSelectionOn: (self entity: #alpha).
	self assert: log asArray equals: #( #before #after ).
	self assert: presenter selectedEntity == (self entity: #alpha).
	self assert: selected isEmpty
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testSelectEntityDoesNotEchoToTheCallbackNorToTheMenu [

	presenter selectEntity: (self entity: #run).
	self assert: selected isEmpty.
	self assert: presenter selectedEntity == (self entity: #run).
	self assert:
		(self isEnabled: (self itemsOf: presenter contextMenu) first)
]

{ #category : 'tests' }
MMCModelNavigationMenuTest >> testShowsStatusFalseRemovesTheStatusLabelFromTheLayout [

	self assert:
		(presenter layout children includes: presenter statusPresenter).
	presenter showsStatus: false.
	self deny:
		(presenter layout children includes: presenter statusPresenter).
	self assert:
		(presenter layout children includes: presenter treePresenter).
	presenter showsStatus: true.
	self assert:
		(presenter layout children includes: presenter statusPresenter)
]

{ #category : 'helpers' }
MMCModelNavigationMenuTest >> userSelect: anEntity [
	"Select anEntity as the user would (the callback fires)."

	presenter treePresenter selectPath: (navigator pathTo: anEntity)
]
