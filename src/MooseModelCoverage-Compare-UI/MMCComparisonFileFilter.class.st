"
I filter and sort the files of a comparison into MMCComparisonFileRows. Mode: #all #divergent #identical #excluded; typeName (nil = every type); nameFragment (case-insensitive substring, empty = all); sortColumn (nil = default divergence ranking) and ascending flag.
"
Class {
	#name : 'MMCComparisonFileFilter',
	#superclass : 'Object',
	#instVars : [
		'mode',
		'typeName',
		'nameFragment',
		'sortColumn',
		'ascending'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'private' }
MMCComparisonFileFilter >> acceptsName: aRelativeName [

	self nameFragment ifEmpty: [ ^ true ].
	^ aRelativeName asLowercase includesSubstring:
		  self nameFragment asLowercase
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> ascending [

	^ ascending ifNil: [ true ]
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> ascending: aBoolean [

	ascending := aBoolean
]

{ #category : 'private' }
MMCComparisonFileFilter >> file: aFileComparison involvesType: aTypeName [

	^ (aFileComparison typeComparisonFor: aTypeName)
		  ifNil: [ false ]
		  ifNotNil: [ :each | each divergenceSize > 0 ]
]

{ #category : 'private' }
MMCComparisonFileFilter >> filesFrom: aCoverageComparison [
	"File comparisons of the mode and of the type, in default ranking order."

	| files |
	files := self filesOfModeFrom: aCoverageComparison.
	typeName ifNil: [ ^ files ].
	^ files select: [ :each | self file: each involvesType: typeName ]
]

{ #category : 'private' }
MMCComparisonFileFilter >> filesOfModeFrom: aCoverageComparison [

	self mode = #divergent ifTrue: [
		^ aCoverageComparison divergentComparisons ].
	self mode = #identical ifTrue: [
		^ aCoverageComparison identicalComparisons ].
	self mode = #excluded ifTrue: [
		^ aCoverageComparison excludedComparisons ].
	^ aCoverageComparison rankedByDivergence asOrderedCollection
		  addAll: aCoverageComparison excludedComparisons;
		  yourself
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> mode [
	"#all #divergent #identical or #excluded."

	^ mode ifNil: [ #all ]
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> mode: aSymbol [

	mode := aSymbol
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> nameFragment [

	^ nameFragment ifNil: [ '' ]
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> nameFragment: aString [

	nameFragment := aString
]

{ #category : 'sorting' }
MMCComparisonFileFilter >> resetSort [
	"Back to the default divergence ranking."

	sortColumn := nil.
	ascending := true
]

{ #category : 'filtering' }
MMCComparisonFileFilter >> rowsFrom: aCoverageComparison [
	"Answer the MMCComparisonFileRows of the files already computed in aCoverageComparison, filtered and sorted. Empty when it is not comparable."

	| rows |
	aCoverageComparison isComparable ifFalse: [ ^ OrderedCollection new ].
	rows := (self filesFrom: aCoverageComparison) collect: [ :each |
		        MMCComparisonFileRow on: each ].
	rows := rows select: [ :each | self acceptsName: each relativeName ].
	^ self sorted: rows
]

{ #category : 'sorting' }
MMCComparisonFileFilter >> sortBy: aColumnSymbol ascending: aBoolean [

	sortColumn := aColumnSymbol.
	ascending := aBoolean
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> sortColumn [
	"Column symbol (see MMCComparisonFileRow>>sortKeyFor:), nil for the default divergence ranking."

	^ sortColumn
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> sortColumn: aSymbolOrNil [

	sortColumn := aSymbolOrNil
]

{ #category : 'private' }
MMCComparisonFileFilter >> sorted: aCollectionOfRows [
	"Rows sorted on the sort column (nil keys last, whatever the direction); unchanged without sort column. The sort is stable thanks to the position."

	| indexed withKey withoutKey |
	sortColumn ifNil: [ ^ aCollectionOfRows asOrderedCollection ].
	indexed := aCollectionOfRows asOrderedCollection.
	withKey := indexed select: [ :each |
		           (each sortKeyFor: sortColumn) notNil ].
	withoutKey := indexed select: [ :each |
		              (each sortKeyFor: sortColumn) isNil ].
	withKey := withKey asArray sorted: [ :a :b |
			           | keyA keyB |
			           keyA := a sortKeyFor: sortColumn.
			           keyB := b sortKeyFor: sortColumn.
			           self ascending
				           ifTrue: [ keyA <= keyB ]
				           ifFalse: [ keyA >= keyB ] ].
	^ (withKey , withoutKey asArray) asOrderedCollection
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> typeName [
	"Type restricting the files (nil = every type)."

	^ typeName
]

{ #category : 'accessing' }
MMCComparisonFileFilter >> typeName: aStringOrNil [

	typeName := aStringOrNil
]
