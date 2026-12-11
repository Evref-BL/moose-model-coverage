"
Immutable value: whether two models can be compared, and why not when they cannot.
- isComparable: true when the comparison can be done.
- reason: nil when comparable, otherwise one of #nilModel, #missingRootFolder, #rootFolderNotFound, #differentRootFolders, #noFileInModel, #noCommonFile.
- message: short English text describing the problem.
- sides: the model(s) concerned, #A, #B or #both.
- details: a Dictionary of complementary values (for example #pathA, #pathB), empty when there is none.
Created with MMCComparisonVerdict comparable or MMCComparisonVerdict incomparable:message:.
"
Class {
	#name : 'MMCComparisonVerdict',
	#superclass : 'Object',
	#instVars : [
		'isComparable',
		'reason',
		'message',
		'sides',
		'details'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCComparisonVerdict class >> comparable [

	^ self new
		  setComparable: true
		  reason: nil
		  message: 'Comparable'
		  sides: #both
		  details: Dictionary new
]

{ #category : 'instance creation' }
MMCComparisonVerdict class >> incomparable: aReason message: aString [

	^ self
		  incomparable: aReason
		  message: aString
		  sides: #both
		  details: Dictionary new
]

{ #category : 'instance creation' }
MMCComparisonVerdict class >> incomparable: aReason message: aString sides: aSide details: aDictionary [

	^ self new
		  setComparable: false
		  reason: aReason
		  message: aString
		  sides: aSide
		  details: aDictionary
]

{ #category : 'accessing' }
MMCComparisonVerdict >> details [

	^ details copy
]

{ #category : 'testing' }
MMCComparisonVerdict >> isComparable [

	^ isComparable
]

{ #category : 'accessing' }
MMCComparisonVerdict >> message [

	^ message
]

{ #category : 'private' }
MMCComparisonVerdict >> printOn: aStream [

	super printOn: aStream.
	aStream nextPutAll: '('.
	isComparable
		ifTrue: [ aStream nextPutAll: 'comparable' ]
		ifFalse: [
				aStream
					print: reason;
					space;
					nextPutAll: message ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
MMCComparisonVerdict >> reason [

	^ reason
]

{ #category : 'private' }
MMCComparisonVerdict >> setComparable: aBoolean reason: aReason message: aString sides: aSide details: aDictionary [

	isComparable := aBoolean.
	reason := aReason.
	message := aString.
	sides := aSide.
	details := aDictionary copy
]

{ #category : 'accessing' }
MMCComparisonVerdict >> sides [

	^ sides
]
