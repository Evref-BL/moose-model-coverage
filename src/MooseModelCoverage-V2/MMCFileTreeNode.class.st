"
A node of the file tree of the coverage window: a folder (no file, children) or a file leaf (the FileReference of the inventory). Build the tree with MMCFileTreeNode class>>rootsOf:naming:.
"
Class {
	#name : 'MMCFileTreeNode',
	#superclass : 'Object',
	#instVars : [
		'name',
		'children',
		'parent',
		'folders',
		'payload'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCFileTreeNode class >> compactedRoots: aCollectionOfRoots [
	"Answer the roots of aCollectionOfRoots (see #rootsOf:naming:) with their chains of single folders merged (see #compact), sorted on the merged names. The nodes are modified."

	aCollectionOfRoots do: [ :each |
		each isFolder ifTrue: [ each compact ] ].
	^ aCollectionOfRoots asArray sort: [ :a :b | a precedes: b ]
]

{ #category : 'building' }
MMCFileTreeNode class >> rootsOf: aFileCollection naming: aBlock [
	"Answer the top level nodes of the tree of aFileCollection. aBlock gives the relative name of a file, with / separators; its empty segments are ignored."
	| top |
	top := self new.
	aFileCollection do: [ :each |
		top addFile: each segments: (self segmentsOf: (aBlock value: each)) ].
	top sortChildren.
	top children do: [ :each | each parent: nil ].
	^ top children asArray
]

{ #category : 'building' }
MMCFileTreeNode class >> segmentsOf: aRelativeName [
	"The non empty segments of aRelativeName, split on /."
	^ (aRelativeName splitOn: '/') reject: [ :each | each isEmpty ]
]

{ #category : 'building' }
MMCFileTreeNode >> addFile: aFile segments: aCollection [
	"Add the leaf of aFile under the folders named by all the segments but the last one, which names the leaf. Answer the leaf."
	^ self addPayload: aFile segments: aCollection
]

{ #category : 'building' }
MMCFileTreeNode >> addPayload: anObject segments: aCollection [
	"Add a leaf carrying anObject under the folders named by all the segments but the last one, which names the leaf. Answer the leaf, nil when there is no segment."
	| folder leaf |
	aCollection isEmpty ifTrue: [ ^ nil ].
	folder := self.
	aCollection allButLast do: [ :each |
		folder := folder folderNamed: each ].
	leaf := self class new
		        name: aCollection last;
		        payload: anObject;
		        parent: folder;
		        yourself.
	folder children add: leaf.
	^ leaf
]

{ #category : 'accessing' }
MMCFileTreeNode >> children [

	^ children ifNil: [ children := OrderedCollection new ]
]

{ #category : 'accessing' }
MMCFileTreeNode >> children: aCollection [
	children := aCollection
]

{ #category : 'compacting' }
MMCFileTreeNode >> compact [
	"Merge, in the whole subtree, every folder whose only child is a folder with that child (names joined by /, like the compact folders of VSCode), then sort the children on the merged names. Answer the receiver."

	| only |
	children ifNil: [ ^ self ].
	children do: [ :each | each isFolder ifTrue: [ each compact ] ].
	(children size = 1 and: [
		 self isFolder and: [ children first isFolder ] ]) ifTrue: [
			only := children first.
			name := name , '/' , only name.
			children := only children.
			children do: [ :each | each parent: self ] ].
	children sort: [ :a :b | a precedes: b ]
]

{ #category : 'accessing' }
MMCFileTreeNode >> file [
	"The file of a leaf, see #payload."
	^ payload
]

{ #category : 'accessing' }
MMCFileTreeNode >> file: aFile [
	payload := aFile
]

{ #category : 'enumerating' }
MMCFileTreeNode >> fileNodeNamed: aRelativeName [
	"The file node of the receiver (or below) whose relative name is aRelativeName, nil when none."
	^ self files
		  detect: [ :each | each relativeName = aRelativeName ]
		  ifNone: [ nil ]
]

{ #category : 'enumerating' }
MMCFileTreeNode >> files [
	"The leaves of the receiver (itself when it is a file), in tree order, recursively."
	self isFile ifTrue: [ ^ { self } ].
	^ self children flatCollect: [ :each | each files ]
]

{ #category : 'building' }
MMCFileTreeNode >> folderNamed: aString [
	"Answer the child folder named aString, created when absent."

	^ (folders ifNil: [ folders := Dictionary new ])
		  at: aString
		  ifAbsentPut: [
				  | folder |
				  folder := self class new
					            name: aString;
					            parent: self;
					            yourself.
				  self children add: folder.
				  folder ]
]

{ #category : 'testing' }
MMCFileTreeNode >> isFile [
	^ payload notNil
]

{ #category : 'testing' }
MMCFileTreeNode >> isFolder [
	^ payload isNil
]

{ #category : 'accessing' }
MMCFileTreeNode >> name [

	^ name
]

{ #category : 'accessing' }
MMCFileTreeNode >> name: aString [

	name := aString
]

{ #category : 'enumerating' }
MMCFileTreeNode >> nodeNamed: aRelativeName [
	"The node (file or folder) of the receiver (or below) whose relative name is aRelativeName, nil when none."
	self relativeName = aRelativeName ifTrue: [ ^ self ].
	^ self children
		  detect: [ :each | (each nodeNamed: aRelativeName) notNil ]
		  ifFound: [ :each | each nodeNamed: aRelativeName ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MMCFileTreeNode >> parent [

	^ parent
]

{ #category : 'accessing' }
MMCFileTreeNode >> parent: aNode [

	parent := aNode
]

{ #category : 'building' }
MMCFileTreeNode >> pathFromRoot [
	"Answer the nodes from the top level folder down to the receiver."

	| path node |
	path := OrderedCollection new.
	node := self.
	[ node notNil ] whileTrue: [
			path addFirst: node.
			node := node parent ].
	^ path asArray
]

{ #category : 'accessing' }
MMCFileTreeNode >> payload [
	"What a leaf carries (a file, a comparison row...), nil for a folder."
	^ payload
]

{ #category : 'accessing' }
MMCFileTreeNode >> payload: anObject [
	payload := anObject
]

{ #category : 'building' }
MMCFileTreeNode >> precedes: aNode [
	"Folders come before files, then the names in alphabetical order (ignoring case)."

	self isFolder = aNode isFolder ifFalse: [ ^ self isFolder ].
	^ name asLowercase <= aNode name asLowercase
]

{ #category : 'accessing' }
MMCFileTreeNode >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: name asString;
		nextPut: $)
]

{ #category : 'accessing' }
MMCFileTreeNode >> relativeName [
	"The path of the node from its top level folder, with / separators."
	^ parent
		  ifNil: [ name ]
		  ifNotNil: [ :each | each relativeName , '/' , name ]
]

{ #category : 'building' }
MMCFileTreeNode >> sortChildren [
	"Sort the whole subtree, see #precedes:."

	children ifNil: [ ^ self ].
	children sort: [ :a :b | a precedes: b ].
	children do: [ :each | each sortChildren ]
]
