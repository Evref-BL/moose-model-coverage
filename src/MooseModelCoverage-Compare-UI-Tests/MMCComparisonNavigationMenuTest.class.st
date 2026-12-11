"
UI-only tests of the context menu of the two navigation components of MMCComparisonPresenter (Inspect, Go to code). Presenters are not opened.
"
Class {
	#name : 'MMCComparisonNavigationMenuTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'helpers' }
MMCComparisonNavigationMenuTest >> isEnabled: anItem [

	| enabled |
	enabled := anItem isEnabled.
	^ enabled isBlock
		  ifTrue: [ enabled value ]
		  ifFalse: [ enabled ]
]

{ #category : 'helpers' }
MMCComparisonNavigationMenuTest >> itemsOf: aMenu [

	^ aMenu menuGroups
		  inject: OrderedCollection new
		  into: [ :all :group |
				  all
					  addAll: group menuItems;
					  yourself ]
]

{ #category : 'helpers' }
MMCComparisonNavigationMenuTest >> navigationOf: aPresenter side: aSide [

	^ aSide == #A
		  ifTrue: [ aPresenter navigationAPresenter ]
		  ifFalse: [ aPresenter navigationBPresenter ]
]

{ #category : 'tests' }
MMCComparisonNavigationMenuTest >> testGoToCodeMovesTheTextSelectionToTheFirstIntervalOnSideA [

	| presenter navigation item |
	presenter := self treePresenter.
	navigation := presenter navigationAPresenter.
	navigation selectEntity: navigation treePresenter roots first.
	item := (self itemsOf: navigation contextMenu) last.
	self assert: item name equals: 'Go to code'.
	presenter textPresenter selectionInterval: (1 to: 0).
	item action cull: item.
	self
		assert: presenter textPresenter selectionInterval
		equals: (1 to: 6)
]

{ #category : 'tests' }
MMCComparisonNavigationMenuTest >> testGoToCodeMovesTheTextSelectionToTheFirstIntervalOnSideB [

	| presenter navigation item |
	presenter := self treePresenter.
	navigation := presenter navigationBPresenter.
	navigation selectEntity: navigation treePresenter roots last.
	item := (self itemsOf: navigation contextMenu) last.
	self assert: item name equals: 'Go to code'.
	item action cull: item.
	self
		assert: presenter textPresenter selectionInterval
		equals: (8 to: 9)
]

{ #category : 'tests' }
MMCComparisonNavigationMenuTest >> testInspectItemInvokesTheInspectActionOnceWithTheSelectedEntity [

	| presenter navigation calls |
	presenter := self treePresenter.
	navigation := presenter navigationBPresenter.
	calls := OrderedCollection new.
	navigation inspectAction: [ :entity | calls add: entity ].
	navigation selectEntity: navigation treePresenter roots last.
	(self itemsOf: navigation contextMenu) first action cull: nil.
	self assert: calls size equals: 1.
	self assert: calls first == navigation treePresenter roots last
]

{ #category : 'tests' }
MMCComparisonNavigationMenuTest >> testMenuWithSelectionEnablesInspectAndGoToCodeOnBothSides [
	"a/F1.java: every entity of both sides has an interval."

	| presenter |
	presenter := self treePresenter.
	#( #A #B ) do: [ :side |
			| navigation items |
			navigation := self navigationOf: presenter side: side.
			navigation selectEntity: navigation treePresenter roots first.
			items := self itemsOf: navigation contextMenu.
			self
				assert: (items collect: [ :each | each name ] as: Array)
				equals: #( 'Inspect' 'Go to code' ).
			items do: [ :each | self assert: (self isEnabled: each) ] ]
]

{ #category : 'tests' }
MMCComparisonNavigationMenuTest >> testMenuWithoutSelectionIsInspectThenGoToCodeBothDisabledOnBothSides [

	| presenter |
	presenter := self treePresenter.
	#( #A #B ) do: [ :side |
			| items |
			items := self itemsOf:
				         (self navigationOf: presenter side: side) contextMenu.
			self
				assert: (items collect: [ :each | each name ] as: Array)
				equals: #( 'Inspect' 'Go to code' ).
			items do: [ :each | self deny: (self isEnabled: each) ] ]
]
