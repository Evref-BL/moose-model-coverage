"
Pure double of an MMCComparisonFileRow with hand chosen values, used to test the tree of files without building models.
"
Class {
	#name : 'MMCComparisonFileRowStub',
	#superclass : 'Object',
	#instVars : [
		'relativeName',
		'depthA',
		'depthB',
		'ratioA'
	],
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'instance creation' }
MMCComparisonFileRowStub class >> named: aRelativeName depthA: a depthB: b [
	^ self new
		  relativeName: aRelativeName;
		  depthA: a;
		  depthB: b;
		  yourself
]

{ #category : 'instance creation' }
MMCComparisonFileRowStub class >> named: aRelativeName depthA: a depthB: b ratioA: r [
	^ (self named: aRelativeName depthA: a depthB: b)
		  ratioA: r;
		  yourself
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> depthA [
	^ depthA
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> depthA: aNumberOrNil [
	depthA := aNumberOrNil
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> depthB [
	^ depthB
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> depthB: aNumberOrNil [
	depthB := aNumberOrNil
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> ratioA [
	^ ratioA
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> ratioA: aNumberOrNil [
	ratioA := aNumberOrNil
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> relativeName [
	^ relativeName
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> relativeName: aString [
	relativeName := aString
]

{ #category : 'sorting' }
MMCComparisonFileRowStub >> sortKeyFor: aColumnSymbol [
	"Same keys as MMCComparisonFileRow for the columns the stub knows, nil elsewhere."

	aColumnSymbol = #file ifTrue: [ ^ relativeName asLowercase ].
	aColumnSymbol = #ratioA ifTrue: [ ^ ratioA ].
	aColumnSymbol = #depthA ifTrue: [ ^ depthA ].
	aColumnSymbol = #depthB ifTrue: [ ^ depthB ].
	^ nil
]

{ #category : 'accessing' }
MMCComparisonFileRowStub >> textFor: aColumnSymbol [
	aColumnSymbol = #file ifTrue: [ ^ relativeName ].
	aColumnSymbol = #ratioA ifTrue: [ ^ ratioA printString ].
	aColumnSymbol = #depthA ifTrue: [ ^ depthA ifNil: [ '-' ] ifNotNil: [ :d | d printString ] ].
	aColumnSymbol = #depthB ifTrue: [ ^ depthB ifNil: [ '-' ] ifNotNil: [ :d | d printString ] ].
	^ '-'
]
