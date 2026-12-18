"
Immutable value: a non blocking remark about a comparison.
- kind: #sameModel, #fileOnlyInA, #fileOnlyInB, #unreadableInA, #unreadableInB, #textsDiffer, #outOfBoundsAnchors or #externalFile.
- side: #A, #B or #both.
- file: the relative name of the file concerned, nil when the warning is about the whole comparison.
- message: short English text (it contains the count for #outOfBoundsAnchors).
"
Class {
	#name : 'MMCComparisonWarning',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'side',
		'file',
		'message'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCComparisonWarning class >> kind: aKind side: aSide file: aRelativeNameOrNil message: aString [

	^ self new
		  setKind: aKind
		  side: aSide
		  file: aRelativeNameOrNil
		  message: aString;
		  yourself
]

{ #category : 'accessing' }
MMCComparisonWarning >> file [

	^ file
]

{ #category : 'accessing' }
MMCComparisonWarning >> kind [

	^ kind
]

{ #category : 'accessing' }
MMCComparisonWarning >> message [

	^ message
]

{ #category : 'private' }
MMCComparisonWarning >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: kind;
		space;
		print: side.
	file ifNotNil: [
			aStream
				space;
				nextPutAll: file ].
	aStream nextPut: $)
]

{ #category : 'private' }
MMCComparisonWarning >> setKind: aKind side: aSide file: aRelativeNameOrNil message: aString [

	kind := aKind.
	side := aSide.
	file := aRelativeNameOrNil.
	message := aString
]

{ #category : 'accessing' }
MMCComparisonWarning >> side [

	^ side
]
