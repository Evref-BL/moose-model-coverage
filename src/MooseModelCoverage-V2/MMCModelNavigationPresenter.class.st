"
Navigation view of ONE Moose model: a tree table of the entities of an MMCModelNavigator (roots = entities anchored in a file) over a status label showing the empty states (no navigator, no root). Extracted from MMCCoveragePresenter with the same look: column 'Entity' (text '<type> <label>', grey when the entity has no region of its own) and a 20px warning-icon column for entities without SourceAnchor.
Usage: (MMCModelNavigationPresenter on: aNavigator) onSelect: [ :entity | ... ]; yourself.
API: navigator: (nil allowed), refresh, selectEntity: (no callback), selectedEntity, onSelect: (user selections only), uncoveredColorBlock:, warningIconBlock:, emptyMessage:, emptyRootsMessage:, contextMenuBlock: (answers a menu, given the selected entity), treePresenter.
The 'Whole model' check box is optional (hidden by default, see showsWholeModelToggle:); it is only exposed, its behaviour belongs to the owner.
"
Class {
	#name : 'MMCModelNavigationPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'navigator',
		'treePresenter',
		'statusPresenter',
		'wholeModelTogglePresenter',
		'emptyMessage',
		'emptyRootsMessage',
		'selectBlock',
		'uncoveredColorBlock',
		'warningIconBlock',
		'contextMenuBlock',
		'isSynchronizing',
		'showsWholeModelToggle',
		'extraMenuItemsBlock',
		'inspectAction',
		'showsStatus',
		'realignWrapper'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCModelNavigationPresenter class >> on: aNavigatorOrNil [

	^ self new
		  navigator: aNavigatorOrNil;
		  yourself
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> alignTreeWidgetOn: anEntity [
	"Make the row selected in the FastTable widget the row of anEntity (FastTable may reapply its old row index on a rebuilt tree). Does nothing without widget or when anEntity has no row."

	| table source row |
	anEntity ifNil: [ ^ self ].
	treePresenter hasAdapter ifFalse: [ ^ self ].
	table := treePresenter adapter widget.
	source := table dataSource.
	row := (1 to: source numberOfRows)
		       detect: [ :each | (source elementAt: each) data == anEntity ]
		       ifNone: [ ^ self ].
	table selectedIndex = row ifFalse: [ table selectIndex: row ]
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> childrenOf: anEntity [

	^ navigator
		  ifNil: [ #(  ) ]
		  ifNotNil: [ navigator childrenOf: anEntity ]
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> colorFor: anEntity [
	"Answer nil (default color) for an entity with a region of its own, the uncovered color otherwise."

	^ (navigator isCovered: anEntity)
		  ifTrue: [ nil ]
		  ifFalse: [ self uncoveredColor ]
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> contextMenu [
	"Answer a NEW menu for the entity selected in the tree (nil selection allowed): the one of #contextMenuBlock: when set (full override), the default menu otherwise (see #defaultContextMenu)."

	^ contextMenuBlock
		  ifNil: [ self defaultContextMenu ]
		  ifNotNil: [ contextMenuBlock cull: self selectedEntity ]
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> contextMenuBlock: aBlock [
	"aBlock is evaluated with the selected entity (or nil) at each popup and answers a SpMenuPresenter, or nil for no menu."

	contextMenuBlock := aBlock
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> defaultContextMenu [
	"Answer a new menu with one group: Inspect (enabled when an entity is selected), then the items of #extraMenuItemsBlock: (each answered element is either a SpMenuItemPresenter or a one-argument block configuring a new item, like the argument of SpMenuGroupPresenter>>addItem:). A fresh menu is built at each popup so that the enabled states follow the selection."

	| entity extras menu |
	entity := self selectedEntity.
	extras := extraMenuItemsBlock
		          ifNil: [ #(  ) ]
		          ifNotNil: [ extraMenuItemsBlock cull: entity ].
	menu := SpMenuPresenter new.
	menu addGroup: [ :group |
			group addItem: [ :item |
					item
						name: 'Inspect';
						enabled: entity notNil;
						action: [ self inspectSelectedEntity ] ].
			(extras ifNil: [ #(  ) ]) do: [ :each |
					each isBlock
						ifTrue: [ group addItem: each ]
						ifFalse: [ group addMenuItem: each ] ] ].
	^ menu
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> deferTreeRealignmentOn: anEntity [
	"Realign the selection on anEntity once the current click event is over (next UI cycle), for an owner that rebuilds the tree in its select callback."

	anEntity ifNil: [ ^ self ].
	treePresenter hasAdapter ifFalse: [ ^ self ].
	self application defer: [
		isSynchronizing ifFalse: [ self realignTreeSelectionOn: anEntity ] ]
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> emptyMessage [

	^ emptyMessage
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> emptyMessage: aString [
	"Message shown when there is no navigator."

	emptyMessage := aString.
	self updateStatus
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> emptyRootsMessage [

	^ emptyRootsMessage
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> emptyRootsMessage: aString [
	"Message shown when the navigator has no root."

	emptyRootsMessage := aString.
	self updateStatus
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> entityLabelFor: anEntity [
	"Answer '<type> <label>' for anEntity."

	^ (navigator typeNameOf: anEntity) , ' '
	  , (navigator labelOf: anEntity)
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> extraMenuItemsBlock: aBlock [
	"aBlock is evaluated with the selected entity (or nil) at each popup of the default menu and answers a collection of items added after Inspect, in the same group: SpMenuItemPresenters or one-argument blocks configuring an item (name:, enabled:, action:). Ignored when #contextMenuBlock: is set."

	extraMenuItemsBlock := aBlock
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> initialize [

	isSynchronizing := false.
	showsWholeModelToggle := false.
	showsStatus := true.
	emptyMessage := 'No Moose model'.
	emptyRootsMessage := 'No entity of the model is anchored in this file'.
	super initialize
]

{ #category : 'initialization' }
MMCModelNavigationPresenter >> initializePresenters [
	"Build the tree table (roots set by #refresh), the optional check box and the status label."

	treePresenter := self instantiate: SpTreeTablePresenter.
	treePresenter
		addColumn: (SpStringTableColumn new
				 title: 'Entity';
				 evaluated: [ :each | self entityLabelFor: each ];
				 displayColor: [ :each | self colorFor: each ];
				 yourself);
		addColumn: (SpImageTableColumn new
				 title: '';
				 evaluated: [ :each | self warningIconFor: each ];
				 width: (MMCFontMetrics scaled: 20);
				 yourself);
		children: [ :each | self childrenOf: each ];
		contextMenu: [ self contextMenu ].
	treePresenter hideColumnHeaders.
	treePresenter whenSelectionChangedDo: [ :selection |
		self treeSelectionChanged ].
	wholeModelTogglePresenter := self newCheckBox.
	wholeModelTogglePresenter label: 'Whole model'.
	statusPresenter := self newLabel.
	self rebuildLayout
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> inspectAction [

	^ inspectAction ifNil: [ [ :entity | entity inspect ] ]
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> inspectAction: aBlock [
	"aBlock is evaluated with the entity by the Inspect item of the default menu (default: entity inspect)."

	inspectAction := aBlock
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> inspectSelectedEntity [
	"Evaluate the inspect action (default: open the Pharo inspector) on the selected entity; do nothing without selection. The selection state is untouched."

	| entity |
	entity := self selectedEntity.
	entity ifNil: [ ^ self ].
	self inspectAction value: entity
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> isSynchronizing [

	^ isSynchronizing
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> navigator [

	^ navigator
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> navigator: aNavigatorOrNil [
	"Set the navigator (nil allowed: empty state) and refresh the tree."

	navigator := aNavigatorOrNil.
	self refresh
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> onSelect: aBlock [
	"aBlock is evaluated with the entity when the USER selects an entity in the tree (not by #selectEntity: nor #refresh)."

	selectBlock := aBlock
]

{ #category : 'selection' }
MMCModelNavigationPresenter >> realignTreeSelectionOn: anEntity [
	"Select anEntity again and align the FastTable row on it, without echo (inside the #realignWrapper: when set)."

	| realign |
	realign := [
		           self synchronizingDo: [
				           self selectPathOf: anEntity.
				           self alignTreeWidgetOn: anEntity ] ].
	realignWrapper
		ifNil: [ realign value ]
		ifNotNil: [ realignWrapper value: realign ]
]

{ #category : 'selection' }
MMCModelNavigationPresenter >> realignWrapper: aBlock [
	"aBlock is evaluated with a zero-argument block performing the realignment of #realignTreeSelectionOn: and decides how it runs. An owner that has its own synchronisation flag (its tree event handler ignores the events of the realignment) runs it inside, then does what must follow (e.g. put the entity forward)."

	realignWrapper := aBlock
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> rebuildLayout [
	"Vertical layout: the optional check box on top, the tree (expanding), then the status label when shown."

	| box |
	box := SpBoxLayout newTopToBottom.
	showsWholeModelToggle ifTrue: [
		box add: wholeModelTogglePresenter expand: false ].
	box add: treePresenter.
	showsStatus ifTrue: [ box add: statusPresenter expand: false ].
	self layout: box
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> refresh [
	"Recompute the roots from the navigator, clear the selection (without callback) and update the status message."

	self synchronizingDo: [
			treePresenter roots:
				(navigator ifNil: [ #(  ) ] ifNotNil: [ navigator roots asArray ]).
			treePresenter unselectAll ].
	self updateStatus
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> selectEntity: anEntity [
	"Select anEntity in the tree (and unfold its ancestors when displayed) without firing the select callback. Clear the selection when anEntity is nil or not visible."

	self synchronizingDo: [
			self selectPathOf: anEntity.
			(anEntity notNil and: [ self selectedEntity ~~ anEntity ]) ifTrue: [
				self selectPathOf: anEntity ] ]
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> selectPathOf: anEntity [
	"Select the path of anEntity in the current tree, clear the selection when it is nil or not visible."

	| path |
	path := (anEntity notNil and: [ navigator notNil ]) ifTrue: [
		        navigator pathTo: anEntity ].
	path ifNil: [ ^ treePresenter unselectAll ].
	treePresenter hasAdapter ifTrue: [
			1 to: path size - 1 do: [ :each |
			treePresenter expandPath: (path first: each) ] ].
	treePresenter selectPath: path
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> selectedEntity [
	"Answer the entity selected in the tree, or nil. The selection may be stale while the roots are rebuilt: nil then."

	^ [ treePresenter selection selectedItem ]
		  on: SubscriptOutOfBounds
		  do: [ :error | nil ]
]

{ #category : 'context menu' }
MMCModelNavigationPresenter >> showsStatus: aBoolean [
	"Whether the status label is part of the layout of this presenter (default true, below the tree). An owner that places #statusPresenter itself passes false."

	showsStatus := aBoolean.
	self rebuildLayout
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> showsWholeModelToggle [

	^ showsWholeModelToggle
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> showsWholeModelToggle: aBoolean [

	showsWholeModelToggle := aBoolean.
	self rebuildLayout
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> statusPresenter [

	^ statusPresenter
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> synchronizingDo: aBlock [
	"Evaluate aBlock without echo to the select callback."

	| was |
	was := isSynchronizing.
	isSynchronizing := true.
	aBlock ensure: [ isSynchronizing := was ]
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> treePresenter [

	^ treePresenter
]

{ #category : 'synchronisation' }
MMCModelNavigationPresenter >> treeSelectionChanged [

	| entity |
	isSynchronizing ifTrue: [ ^ self ].
	entity := self selectedEntity.
	(entity notNil and: [ selectBlock notNil ]) ifTrue: [
		selectBlock cull: entity ]
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> uncoveredColor [

	^ uncoveredColorBlock
		  ifNil: [ Color gray: 0.55 ]
		  ifNotNil: [ uncoveredColorBlock value ]
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> uncoveredColorBlock: aBlock [
	"aBlock answers the color of the label of an entity without region of its own (default: opaque grey)."

	uncoveredColorBlock := aBlock
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> updateStatus [
	"Show the message of the empty states: no navigator, no root."

	statusPresenter label:
		(navigator ifNil: [ emptyMessage ] ifNotNil: [
				 navigator roots isEmpty
					 ifTrue: [ emptyRootsMessage ]
					 ifFalse: [ '' ] ]).
	wholeModelTogglePresenter enabled: navigator notNil
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> warningIconBlock: aBlock [
	"aBlock is evaluated with an entity without SourceAnchor and answers its icon (default: the small warning icon)."

	warningIconBlock := aBlock
]

{ #category : 'tree' }
MMCModelNavigationPresenter >> warningIconFor: anEntity [
	"Answer the small warning icon when anEntity has no SourceAnchor (it cannot be shown in the text), nil otherwise."

	^ (navigator hasSourceAnchor: anEntity)
		  ifTrue: [ nil ]
		  ifFalse: [
				  warningIconBlock
					  ifNil: [ Smalltalk ui icons iconNamed: #smallWarning ]
					  ifNotNil: [ warningIconBlock cull: anEntity ] ]
]

{ #category : 'accessing' }
MMCModelNavigationPresenter >> wholeModelTogglePresenter [
	"The optional 'Whole model' check box (displayed only after #showsWholeModelToggle: true). Its behaviour is left to the owner."

	^ wholeModelTogglePresenter
]
