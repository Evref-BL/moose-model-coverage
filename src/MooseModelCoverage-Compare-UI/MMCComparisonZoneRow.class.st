"
A row of the compact zone list: a divergence zone, its label and its 1-based index in the (filtered) zones.
"
Class {
	#name : 'MMCComparisonZoneRow',
	#superclass : 'Object',
	#instVars : [
		'zone',
		'label',
		'index'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonZoneRow class >> zone: aZone label: aString index: anInteger [

	^ self new setZone: aZone label: aString index: anInteger
]

{ #category : 'accessing' }
MMCComparisonZoneRow >> index [
	"1-based index in the filtered zones."

	^ index
]

{ #category : 'accessing' }
MMCComparisonZoneRow >> label [

	^ label
]

{ #category : 'accessing' }
MMCComparisonZoneRow >> printOn: aStream [

	aStream nextPutAll: label
]

{ #category : 'accessing' }
MMCComparisonZoneRow >> setZone: aZone label: aString index: anInteger [

	zone := aZone.
	label := aString.
	index := anInteger
]

{ #category : 'accessing' }
MMCComparisonZoneRow >> zone [

	^ zone
]
