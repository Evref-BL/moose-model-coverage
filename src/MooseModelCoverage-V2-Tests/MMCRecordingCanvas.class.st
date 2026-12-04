"
A canvas that only records the rectangles filled (the protocol used by MMCTintOverlayMorph>>drawOn:), with the clipping rectangle given. Test helper.
"
Class {
	#name : 'MMCRecordingCanvas',
	#superclass : 'Object',
	#instVars : [
		'clipRect',
		'fills'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'instance creation' }
MMCRecordingCanvas class >> clipRect: aRectangle [
	^ self new setClipRect: aRectangle
]

{ #category : 'accessing' }
MMCRecordingCanvas >> clipRect [ ^ clipRect
]

{ #category : 'drawing' }
MMCRecordingCanvas >> fillRectangle: aRectangle color: aColor [
	fills add: aRectangle -> aColor
]

{ #category : 'accessing' }
MMCRecordingCanvas >> fills [ "Associations rectangle -> color, in drawing order." ^ fills
]

{ #category : 'initialization' }
MMCRecordingCanvas >> setClipRect: aRectangle [
	clipRect := aRectangle.
	fills := OrderedCollection new
]
