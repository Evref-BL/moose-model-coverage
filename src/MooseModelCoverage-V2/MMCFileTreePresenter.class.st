"
Reusable panel showing a tree of MMCFileTreeNode (folders and files). It owns the SpTreeTablePresenter and the policies shared by every view that lists files: expand every folder once the tree is displayed, an update guard (selection events caused by the program are ignored), the intended selected node that is selected again after each rebuild, expansion or deferred realignment (FastTable keeps the selection by row index, which selects a wrong row after expandAll or a sort), and onSelect: called with FILE nodes only (clicking a folder never changes the file). The owner supplies the columns with configureTree: and the nodes with roots:selecting:. emptyMessage: shows a message above the tree when there is no root.
"
Class {
	#name : 'MMCFileTreePresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'treePresenter',
		'messagePresenter',
		'emptyMessage',
		'intendedNode',
		'intendedNodeBlock',
		'isUpdating',
		'selectBlock',
		'clearBlock',
		'realignmentCondition'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'selection' }
MMCFileTreePresenter >> alignWidgetOn: aNode [
	"Make the row selected in the FastTable the row of aNode. Does nothing without widget or when aNode has no row."

	| table source row |
	aNode ifNil: [ ^ self ].
	treePresenter hasAdapter ifFalse: [ ^ self ].
	table := treePresenter adapter widget.
	source := table dataSource.
	row := (1 to: source numberOfRows)
		       detect: [ :each | (source elementAt: each) data == aNode ]
		       ifNone: [ ^ self ].
	table selectedIndex = row ifFalse: [ table selectIndex: row ]
]

{ #category : 'initialization' }
MMCFileTreePresenter >> configureTree: aBlock [
	"Let the owner configure the tree table (columns, header, resizing, whenBuiltDo:...): aBlock is evaluated with the SpTreeTablePresenter. The children of a node are already set."

	aBlock value: treePresenter
]

{ #category : 'initialization' }
MMCFileTreePresenter >> connectPresenters [

	treePresenter whenSelectionChangedDo: [ :selection |
		self treeSelectionChangedTo: selection selectedItem ]
]

{ #category : 'initialization' }
MMCFileTreePresenter >> contextMenu: aBlock [
	"Set the context menu of the tree: aBlock answers the menu (see SpAbstractWidgetPresenter>>contextMenu:)."

	treePresenter contextMenu: aBlock
]

{ #category : 'initialization' }
MMCFileTreePresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: messagePresenter expand: false;
		  add: treePresenter;
		  yourself
]

{ #category : 'selection' }
MMCFileTreePresenter >> deferRealignment [
	"The roots are rebuilt during a click on the tree, and FastTable then reapplies its old row index: realign the selection on the intended node when the event is over, when the realignment condition allows it."

	treePresenter hasAdapter ifFalse: [ ^ self ].
	self application defer: [
			(realignmentCondition isNil or: [ realignmentCondition value ])
				ifTrue: [ self realign ] ]
]

{ #category : 'initialization' }
MMCFileTreePresenter >> emptyMessage: aStringOrNil [
	"The message shown above the tree when it has no root, nil for none."

	emptyMessage := aStringOrNil.
	self updateMessage
]

{ #category : 'selection' }
MMCFileTreePresenter >> expandAll [
	"Unfold every folder once the tree is displayed (ignored without widget) and select the intended node again. The selection is cleared during the expansion: FastTable updates the selection at each expanded item, which is superlinear with a selected leaf."

	treePresenter hasAdapter ifFalse: [ ^ self ].
	self guardedDo: [
			treePresenter unselectAll.
			treePresenter expandAll ].
	self realign
]

{ #category : 'selection' }
MMCFileTreePresenter >> guardedDo: aBlock [
	"Evaluate aBlock with the selection events ignored, restoring the previous state."

	| previous |
	previous := isUpdating.
	isUpdating := true.
	aBlock ensure: [ isUpdating := previous ]
]

{ #category : 'initialization' }
MMCFileTreePresenter >> initializePresenters [
	"The tree (children of a node are its children), and the message shown instead of an empty list."

	isUpdating := false.
	treePresenter := self instantiate: SpTreeTablePresenter.
	treePresenter children: [ :each | each children ].
	messagePresenter := self newLabel.
	messagePresenter visible: false
]

{ #category : 'selection' }
MMCFileTreePresenter >> intendedNode [

	^ intendedNodeBlock
		  ifNil: [ intendedNode ]
		  ifNotNil: [ :block | intendedNode := block value ]
]

{ #category : 'selection' }
MMCFileTreePresenter >> intendedNode: aNodeOrNil [
	"The node that has to be selected, without selecting it (see #realign)."

	intendedNode := aNodeOrNil
]

{ #category : 'initialization' }
MMCFileTreePresenter >> intendedNodeBlock: aBlock [
	"aBlock answers the node that has to be selected, evaluated each time the selection is aligned (instead of the last node given to intendedNode:)."

	intendedNodeBlock := aBlock
]

{ #category : 'selection' }
MMCFileTreePresenter >> isUpdating [
	"True while the program rebuilds, expands or selects: the selection events are ignored."

	^ isUpdating
]

{ #category : 'accessing' }
MMCFileTreePresenter >> messagePresenter [

	^ messagePresenter
]

{ #category : 'initialization' }
MMCFileTreePresenter >> onClear: aBlock [
	"aBlock is evaluated when the user leaves the tree without selection (not for a selection made by the program)."

	clearBlock := aBlock
]

{ #category : 'initialization' }
MMCFileTreePresenter >> onSelect: aBlock [
	"aBlock is evaluated with the FILE node the user selects (never a folder, never a selection made by the program)."

	selectBlock := aBlock
]

{ #category : 'selection' }
MMCFileTreePresenter >> realign [
	"Select the intended node again and align the row of the FastTable on it, without echo. FastTable keeps the selection by row index and reapplies it after an expansion, a sort or a rebuild of the roots."

	| node |
	node := self intendedNode.
	node ifNil: [ ^ self ].
	self guardedDo: [
			self selectPathOf: node.
			self alignWidgetOn: node ]
]

{ #category : 'initialization' }
MMCFileTreePresenter >> realignmentCondition: aBlock [
	"aBlock answers whether the deferred realignment (see #deferRealignment) has to take place."

	realignmentCondition := aBlock
]

{ #category : 'accessing' }
MMCFileTreePresenter >> roots [

	^ treePresenter roots
]

{ #category : 'selection' }
MMCFileTreePresenter >> roots: aCollectionOfNodes [

	self roots: aCollectionOfNodes selecting: nil
]

{ #category : 'selection' }
MMCFileTreePresenter >> roots: aCollectionOfNodes selecting: aNodeOrNil [
	"Show the tree of aCollectionOfNodes, every folder unfolded once the widget exists, and select aNodeOrNil (one of its nodes, nil for none) without reacting to the selection. The selection is aligned again once the current event is over (see #deferRealignment)."

	self guardedDo: [
			treePresenter roots: aCollectionOfNodes.
			treePresenter hasAdapter ifTrue: [ treePresenter expandAll ].
			intendedNode := aNodeOrNil.
			aNodeOrNil
				ifNil: [ treePresenter unselectAll ]
				ifNotNil: [
				self selectPathOf: aNodeOrNil ] ].
	self updateMessage.
	self deferRealignment
]

{ #category : 'selection' }
MMCFileTreePresenter >> selectNode: aNodeOrNil [
	"Select aNodeOrNil without reacting to the selection (the program, not the user, selects it); nil clears the selection. The node becomes the intended one."

	intendedNode := aNodeOrNil.
	self guardedDo: [
			aNodeOrNil
				ifNil: [ treePresenter unselectAll ]
				ifNotNil: [
				self selectPathOf: aNodeOrNil ] ]
]

{ #category : 'private' }
MMCFileTreePresenter >> selectPathOf: aNode [
	"Select aNode in the table. With widget the path is unfolded; without widget (selectPathByItems: would wait for the widget) the selection is set at once."

	treePresenter hasAdapter
		ifTrue: [ treePresenter selectPathByItems: aNode pathFromRoot ]
		ifFalse: [ treePresenter selectItem: aNode ]
]

{ #category : 'accessing' }
MMCFileTreePresenter >> selectedFileNode [
	"The selected node when it is a file, nil otherwise."

	^ self selectedNode ifNotNil: [ :node |
			  node isFile
				  ifTrue: [ node ]
				  ifFalse: [ nil ] ]
]

{ #category : 'accessing' }
MMCFileTreePresenter >> selectedNode [
	"The selected node of the tree (file or folder), nil when none."

	^ treePresenter selectedItem
]

{ #category : 'accessing' }
MMCFileTreePresenter >> treePresenter [
	"The inner SpTreeTablePresenter."

	^ treePresenter
]

{ #category : 'selection' }
MMCFileTreePresenter >> treeSelectionChangedTo: aNodeOrNil [
	"The selection of the table changed. Ignored while the program updates the tree; a folder never changes the selected file."

	isUpdating ifTrue: [ ^ self ].
	aNodeOrNil ifNil: [ ^ clearBlock ifNotNil: [ :block | block value ] ].
	aNodeOrNil isFolder ifTrue: [ ^ self ].
	intendedNode := aNodeOrNil.
	selectBlock ifNotNil: [ :block | block value: aNodeOrNil ]
]

{ #category : 'selection' }
MMCFileTreePresenter >> updateMessage [
	"Show the empty message when there is no root."

	messagePresenter label: (emptyMessage ifNil: [ '' ]).
	messagePresenter visible:
		(emptyMessage notNil and: [ treePresenter roots isEmpty ])
]

{ #category : 'selection' }
MMCFileTreePresenter >> userSelect: aNode [
	"Select aNode as the user would: the selection event is not ignored (onSelect: is evaluated for a file)."

	treePresenter selectItem: aNode
]
