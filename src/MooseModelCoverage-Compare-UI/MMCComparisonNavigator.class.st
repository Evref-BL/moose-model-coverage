"
I navigate the divergence zones of one MMCFileComparison, optionally restricted to the zones involving a type. No wrapping: next stops on the last zone and previous on the first. The current zone is nil until a zone is selected.
"
Class {
	#name : 'MMCComparisonNavigator',
	#superclass : 'Object',
	#instVars : [
		'fileComparison',
		'typeName',
		'currentZone'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonNavigator class >> on: aFileComparison [
	"Answer a navigator on all the zones of aFileComparison (nil answers a navigator without zone)."

	^ self new setFileComparison: aFileComparison
]

{ #category : 'instance creation' }
MMCComparisonNavigator class >> on: aFileComparison typeName: aTypeName [

	^ (self on: aFileComparison)
		  typeName: aTypeName;
		  yourself
]

{ #category : 'navigation' }
MMCComparisonNavigator >> canGoNext [
	"True when a zone follows the current one (or when there is a zone and none is selected)."

	^ self nextZone notNil
]

{ #category : 'navigation' }
MMCComparisonNavigator >> canGoPrevious [

	^ self previousZone notNil
]

{ #category : 'accessing' }
MMCComparisonNavigator >> currentZone [
	"The selected zone, nil at start."

	^ currentZone
]

{ #category : 'accessing' }
MMCComparisonNavigator >> fileComparison [

	^ fileComparison
]

{ #category : 'navigation' }
MMCComparisonNavigator >> next [
	"Select the next zone (the first one at start); stay on the last one, no wrapping. Answer the current zone."

	self nextZone ifNotNil: [ :zone | currentZone := zone ].
	^ currentZone
]

{ #category : 'navigation' }
MMCComparisonNavigator >> nextZone [
	"The zone next would select, nil when none."

	| zones index |
	zones := self zones.
	currentZone ifNil: [
		^ zones ifEmpty: [ nil ] ifNotEmpty: [ zones first ] ].
	index := zones indexOf: currentZone.
	index = 0 ifTrue: [ ^ nil ].
	^ index < zones size
		  ifTrue: [ zones at: index + 1 ]
		  ifFalse: [ nil ]
]

{ #category : 'presentation' }
MMCComparisonNavigator >> positionText [
	"'zone 3 / 12', or 'no zone' when no zone is selected."

	| index |
	currentZone ifNil: [ ^ 'no zone' ].
	index := self zones indexOf: currentZone.
	index = 0 ifTrue: [ ^ 'no zone' ].
	^ 'zone ' , index printString , ' / ' , self zones size printString
]

{ #category : 'navigation' }
MMCComparisonNavigator >> previous [
	"Select the previous zone; stay on the first one, no wrapping. Does nothing at start. Answer the current zone."

	self previousZone ifNotNil: [ :zone | currentZone := zone ].
	^ currentZone
]

{ #category : 'navigation' }
MMCComparisonNavigator >> previousZone [
	"The zone previous would select, nil when none (always nil at start)."

	| zones index |
	currentZone ifNil: [ ^ nil ].
	zones := self zones.
	index := zones indexOf: currentZone.
	^ index > 1
		  ifTrue: [ zones at: index - 1 ]
		  ifFalse: [ nil ]
]

{ #category : 'navigation' }
MMCComparisonNavigator >> selectZone: aZone [
	"Select aZone when it belongs to the (filtered) zones, otherwise do nothing. nil clears the selection."

	aZone ifNil: [
			currentZone := nil.
			^ self ].
	(self zones includes: aZone) ifTrue: [ currentZone := aZone ]
]

{ #category : 'presentation' }
MMCComparisonNavigator >> selectionInterval [
	"Interval of the current zone in the file text, nil when no zone is selected."

	^ currentZone ifNotNil: [ :zone | zone interval ]
]

{ #category : 'initialization' }
MMCComparisonNavigator >> setFileComparison: aFileComparison [

	fileComparison := aFileComparison
]

{ #category : 'accessing' }
MMCComparisonNavigator >> typeName [

	^ typeName
]

{ #category : 'accessing' }
MMCComparisonNavigator >> typeName: aTypeNameOrNil [
	"Restrict the zones to those involving the type (nil = all). The current zone is reset."

	typeName := aTypeNameOrNil.
	currentZone := nil
]

{ #category : 'presentation' }
MMCComparisonNavigator >> zoneLabelFor: aZone [
	"'onlyA lines 12-18 [Foo, Bar]' (types omitted when there is none)."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: aZone side asString;
				  nextPutAll: ' lines ';
				  print: aZone firstLine;
				  nextPut: $-;
				  print: aZone lastLine.
			  aZone typeNames ifNotEmpty: [ :names |
					  stream
						  nextPutAll: ' [';
						  nextPutAll: (', ' join: names);
						  nextPut: $] ] ]
]

{ #category : 'accessing' }
MMCComparisonNavigator >> zones [
	"Zones of the file (those whose typeNames include the type when one is set), sorted by position."

	| all |
	fileComparison ifNil: [ ^ #(  ) ].
	all := fileComparison divergenceZones.
	typeName ifNil: [ ^ all ].
	^ all select: [ :each | each typeNames includes: typeName ]
]
