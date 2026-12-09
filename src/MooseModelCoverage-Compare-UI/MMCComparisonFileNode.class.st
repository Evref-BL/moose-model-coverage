"
A node of the tree of the compared files: a folder (no row, children) or a file (its MMCComparisonFileRow, no child). Pure: knows its texts, its sort keys and the Depth aggregated on the files it contains. Trees are built by rootsFrom:sortedBy:ascending:.
"
Class {
	#name : 'MMCComparisonFileNode',
	#superclass : 'Object',
	#instVars : [
		'name',
		'row',
		'children',
		'parent',
		'aggregatedDepths'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonFileNode class >> named: aString row: aRowOrNil [

	^ self new
		  name: aString;
		  row: aRowOrNil;
		  yourself
]

{ #category : 'instance creation' }
MMCComparisonFileNode class >> rootsFrom: aCollectionOfRows [
	"The tree in the default order."

	^ self rootsFrom: aCollectionOfRows sortedBy: nil ascending: true
]

{ #category : 'instance creation' }
MMCComparisonFileNode class >> rootsFrom: aCollectionOfRows sortedBy: aColumnSymbolOrNil ascending: aBoolean [
	"Answer the top level nodes (folders and files) of the tree of aCollectionOfRows, split on the / of their relative names. See sortChildrenOn:ascending: for the order; aColumnSymbolOrNil nil keeps the incoming order of the files inside each folder."

	| top |
	top := self named: '' row: nil.
	aCollectionOfRows do: [ :each |
			top
				addRow: each
				segments:
				((each relativeName splitOn: '/') reject: [ :s | s isEmpty ]) ].
	top sortChildrenOn: aColumnSymbolOrNil ascending: aBoolean.
	top children do: [ :each | each parent: nil ].
	^ top children asArray
]

{ #category : 'building' }
MMCComparisonFileNode >> addRow: aRow segments: aCollectionOfNames [
	"Add the file of aRow below the receiver, creating the folders named by the segments but the last one (the file name)."

	| file |
	aCollectionOfNames isEmpty ifTrue: [ ^ self ].
	aCollectionOfNames size = 1 ifTrue: [
			file := self class named: aCollectionOfNames first row: aRow.
			file parent: self.
			^ self children add: file ].
	(self folderNamed: aCollectionOfNames first)
		addRow: aRow
		segments: aCollectionOfNames allButFirst
]

{ #category : 'columns' }
MMCComparisonFileNode >> aggregatedDepths [
	"The greatest depths {A. B} of the files below a folder, cached."

	^ aggregatedDepths ifNil: [
			  | maxA maxB |
			  maxA := nil.
			  maxB := nil.
			  self children do: [ :each |
					  each depthA ifNotNil: [ :depth |
						  maxA := maxA ifNil: [ depth ] ifNotNil: [ maxA max: depth ] ].
					  each depthB ifNotNil: [ :depth |
						  maxB := maxB ifNil: [ depth ] ifNotNil: [ maxB max: depth ] ] ].
			  aggregatedDepths := {
				                      maxA.
				                      maxB } ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> children [

	^ children ifNil: [ children := OrderedCollection new ]
]

{ #category : 'columns' }
MMCComparisonFileNode >> depthA [
	"Max Depth in A: the one of the file, or for a folder the greatest of the files it contains (recursively); nil when none is available."

	row ifNotNil: [ ^ row depthA ].
	^ self aggregatedDepths first
]

{ #category : 'columns' }
MMCComparisonFileNode >> depthB [
	"Max Depth in B, as depthA."

	row ifNotNil: [ ^ row depthB ].
	^ self aggregatedDepths last
]

{ #category : 'columns' }
MMCComparisonFileNode >> depthText: aNumberOrNil [

	^ aNumberOrNil
		  ifNil: [ '-' ]
		  ifNotNil: [ :depth | depth printString ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> fileNodeNamed: aRelativeName [
	"The file node of the receiver (or below) whose relative name is aRelativeName, nil when none."

	^ self files
		  detect: [ :each | each relativeName = aRelativeName ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> files [
	"The file nodes of the receiver (itself when it is a file), in tree order, recursively."

	self isFile ifTrue: [ ^ { self } ].
	^ self children flatCollect: [ :each | each files ]
]

{ #category : 'building' }
MMCComparisonFileNode >> folderNamed: aString [
	"The sub folder named aString, created when absent."

	^ self children
		  detect: [ :each | each isFolder and: [ each name = aString ] ]
		  ifNone: [
				  | folder |
				  folder := self class named: aString row: nil.
				  folder parent: self.
				  self children add: folder.
				  folder ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> isFile [

	^ row notNil
]

{ #category : 'accessing' }
MMCComparisonFileNode >> isFolder [

	^ row isNil
]

{ #category : 'accessing' }
MMCComparisonFileNode >> name [
	"Folder name or file name (last segment of the relative name)."

	^ name
]

{ #category : 'accessing' }
MMCComparisonFileNode >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MMCComparisonFileNode >> nodeNamed: aRelativeName [
	"The node (file or folder) of the receiver (or below) whose relative name is aRelativeName, nil when none."

	self relativeName = aRelativeName ifTrue: [ ^ self ].
	^ self children
		  detect: [ :each | (each nodeNamed: aRelativeName) notNil ]
		  ifFound: [ :each | each nodeNamed: aRelativeName ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> parent [

	^ parent
]

{ #category : 'accessing' }
MMCComparisonFileNode >> parent: aNodeOrNil [

	parent := aNodeOrNil
]

{ #category : 'accessing' }
MMCComparisonFileNode >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: self relativeName;
		nextPut: $)
]

{ #category : 'accessing' }
MMCComparisonFileNode >> relativeName [
	"Relative name of a file (as in the model) or path of a folder, with / separators."

	row ifNotNil: [ ^ row relativeName ].
	^ parent
		  ifNil: [ name ]
		  ifNotNil: [ :each | each relativeName , '/' , name ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> row [
	"The MMCComparisonFileRow of a file, nil for a folder."

	^ row
]

{ #category : 'accessing' }
MMCComparisonFileNode >> row: aRow [

	row := aRow
]

{ #category : 'building' }
MMCComparisonFileNode >> sort: aCollection on: aColumnSymbol ascending: aBoolean [
	"Stable sort of the nodes on their key, the nodes without key last."

	| indexed withKey withoutKey |
	indexed := aCollection asArray withIndexCollect: [ :each :index |
		           index -> each ].
	withKey := indexed select: [ :each |
		           (each value sortKeyFor: aColumnSymbol) notNil ].
	withoutKey := indexed select: [ :each |
		              (each value sortKeyFor: aColumnSymbol) isNil ].
	withKey := withKey sorted: [ :a :b |
			           | keyA keyB |
			           keyA := a value sortKeyFor: aColumnSymbol.
			           keyB := b value sortKeyFor: aColumnSymbol.
			           keyA = keyB
				           ifTrue: [ a key <= b key ]
				           ifFalse: [
						           aBoolean
							           ifTrue: [ keyA < keyB ]
							           ifFalse: [ keyA > keyB ] ] ].
	^ withKey , withoutKey collect: #value
]

{ #category : 'building' }
MMCComparisonFileNode >> sortChildrenOn: aColumnSymbolOrNil ascending: aBoolean [
	"Order the children (recursively). Without column: the folders first by name, then the files in their incoming order. Column #file: folders then files, both by name. Depth columns: folders (aggregated depth) and files ranked together by depth. Other columns: the folders first by name, then the files by the column. Nil keys always last, in both directions; ties keep the default order."

	| ordered folders files |
	folders := (self children select: #isFolder) asArray sorted: [ :a :b |
		           a name asLowercase <= b name asLowercase ].
	files := (self children select: #isFile) asArray.
	ordered := folders , files.
	aColumnSymbolOrNil ifNil: [
			children := ordered asOrderedCollection.
			^ self sortSubFoldersOn: aColumnSymbolOrNil ascending: aBoolean ].
	(#( #depthA #depthB ) includes: aColumnSymbolOrNil)
		ifTrue: [
				ordered := self
					           sort: ordered
					           on: aColumnSymbolOrNil
					           ascending: aBoolean ]
		ifFalse: [
				ordered := aColumnSymbolOrNil = #file
					           ifTrue: [
							           (self sort: folders on: #file ascending: aBoolean)
							           , (self sort: files on: #file ascending: aBoolean) ]
					           ifFalse: [
							           folders
							           ,
							           (self
								            sort: files
								            on: aColumnSymbolOrNil
								            ascending: aBoolean) ] ].
	children := ordered asOrderedCollection.
	self sortSubFoldersOn: aColumnSymbolOrNil ascending: aBoolean
]

{ #category : 'columns' }
MMCComparisonFileNode >> sortKeyFor: aColumnSymbol [
	"The key used to sort on aColumnSymbol, nil when none (sorted last). A folder has a key only for #file (its name) and for the depths (aggregated)."

	aColumnSymbol = #file ifTrue: [ ^ name asLowercase ].
	aColumnSymbol = #depthA ifTrue: [ ^ self depthA ].
	aColumnSymbol = #depthB ifTrue: [ ^ self depthB ].
	^ row ifNotNil: [ row sortKeyFor: aColumnSymbol ]
]

{ #category : 'building' }
MMCComparisonFileNode >> sortSubFoldersOn: aColumnSymbolOrNil ascending: aBoolean [

	(self children select: #isFolder) do: [ :each |
		each sortChildrenOn: aColumnSymbolOrNil ascending: aBoolean ]
]

{ #category : 'columns' }
MMCComparisonFileNode >> textFor: aColumnSymbol [
	"Text shown in the column aColumnSymbol: for a file the texts of its row (the File column shows the file name, not its path); for a folder its name and the aggregated depths, empty elsewhere."

	aColumnSymbol = #file ifTrue: [ ^ name ].
	row ifNotNil: [ ^ row textFor: aColumnSymbol ].
	aColumnSymbol = #depthA ifTrue: [ ^ self depthText: self depthA ].
	aColumnSymbol = #depthB ifTrue: [ ^ self depthText: self depthB ].
	^ ''
]
