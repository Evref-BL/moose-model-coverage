"
A node of the tree of the compared files: a folder (no row, children) or a file (its MMCComparisonFileRow, no child). Pure: knows its texts, its sort keys and the Depth aggregated on the files it contains. Trees are built by rootsFrom:sortedBy:ascending:.
"
Class {
	#name : 'MMCComparisonFileNode',
	#superclass : 'MMCFileTreeNode',
	#instVars : [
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

{ #category : 'building' }
MMCComparisonFileNode class >> rootsFrom: aCollectionOfRows sortedBy: aColumnSymbolOrNil ascending: aBoolean [
	"Answer the top level nodes (folders and files) of the tree of aCollectionOfRows, split on the / of their relative names. See sortChildrenOn:ascending: for the order; aColumnSymbolOrNil nil keeps the incoming order of the files inside each folder."
	| top |
	top := self named: '' row: nil.
	aCollectionOfRows do: [ :each |
		top addRow: each segments: (self segmentsOf: each relativeName) ].
	top sortChildrenOn: aColumnSymbolOrNil ascending: aBoolean.
	top children do: [ :each | each parent: nil ].
	^ top children asArray
]

{ #category : 'building' }
MMCComparisonFileNode >> addRow: aRow segments: aCollectionOfNames [
	"Add the file of aRow below the receiver, creating the folders named by the segments but the last one (the file name)."
	^ self addPayload: aRow segments: aCollectionOfNames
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
MMCComparisonFileNode >> depthA [
	"Max Depth in A: the one of the file, or for a folder the greatest of the files it contains (recursively); nil when none is available."
	self row ifNotNil: [ :aRow | ^ aRow depthA ].
	^ self aggregatedDepths first
]

{ #category : 'accessing' }
MMCComparisonFileNode >> depthB [
	"Max Depth in B, as depthA."
	self row ifNotNil: [ :aRow | ^ aRow depthB ].
	^ self aggregatedDepths last
]

{ #category : 'columns' }
MMCComparisonFileNode >> depthText: aNumberOrNil [

	^ aNumberOrNil
		  ifNil: [ '-' ]
		  ifNotNil: [ :depth | depth printString ]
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
	self row ifNotNil: [ :aRow | ^ aRow relativeName ].
	^ super relativeName
]

{ #category : 'accessing' }
MMCComparisonFileNode >> row [
	"The MMCComparisonFileRow of a file, nil for a folder."
	^ self payload
]

{ #category : 'accessing' }
MMCComparisonFileNode >> row: aRow [
	self payload: aRow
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

{ #category : 'sorting' }
MMCComparisonFileNode >> sortChildrenOn: aColumnSymbolOrNil ascending: aBoolean [
	"Order the children (recursively). Without column: the folders first by name, then the files in their incoming order. Column #file: folders then files, both by name. Depth columns: folders (aggregated depth) and files ranked together by depth. Other columns: the folders first by name, then the files by the column. Nil keys always last, in both directions; ties keep the default order."

	| ordered folders files |
	folders := (self children select: #isFolder) asArray sorted: [ :a :b |
		           a name asLowercase <= b name asLowercase ].
	files := (self children select: #isFile) asArray.
	ordered := folders , files.
	aColumnSymbolOrNil ifNil: [
			self children: ordered asOrderedCollection.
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
	self children: ordered asOrderedCollection.
	self sortSubFoldersOn: aColumnSymbolOrNil ascending: aBoolean
]

{ #category : 'sorting' }
MMCComparisonFileNode >> sortKeyFor: aColumnSymbol [
	"The key used to sort on aColumnSymbol, nil when none (sorted last). A folder has a key only for #file (its name) and for the depths (aggregated)."
	aColumnSymbol = #file ifTrue: [ ^ self name asLowercase ].
	aColumnSymbol = #depthA ifTrue: [ ^ self depthA ].
	aColumnSymbol = #depthB ifTrue: [ ^ self depthB ].
	^ self row ifNotNil: [ :aRow | aRow sortKeyFor: aColumnSymbol ]
]

{ #category : 'building' }
MMCComparisonFileNode >> sortSubFoldersOn: aColumnSymbolOrNil ascending: aBoolean [

	(self children select: #isFolder) do: [ :each |
		each sortChildrenOn: aColumnSymbolOrNil ascending: aBoolean ]
]

{ #category : 'accessing' }
MMCComparisonFileNode >> textFor: aColumnSymbol [
	"Text shown in the column aColumnSymbol: for a file the texts of its row (the File column shows the file name, not its path); for a folder its name and the aggregated depths, empty elsewhere."
	aColumnSymbol = #file ifTrue: [ ^ self name ].
	self row ifNotNil: [ :aRow | ^ aRow textFor: aColumnSymbol ].
	aColumnSymbol = #depthA ifTrue: [ ^ self depthText: self depthA ].
	aColumnSymbol = #depthB ifTrue: [ ^ self depthText: self depthB ].
	^ ''
]
