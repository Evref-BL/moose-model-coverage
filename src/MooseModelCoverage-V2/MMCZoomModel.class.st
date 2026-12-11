"
A zoom level (percent of the normal size) in uniform steps, shared by the views that zoom a text. A pure value object: subscribers (blocks receiving the model) are told only when the percent really changes.
"
Class {
	#name : 'MMCZoomModel',
	#superclass : 'Object',
	#instVars : [
		'percent',
		'subscribers'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'constants' }
MMCZoomModel class >> defaultPercent [
	"The normal size, in percent."

	^ 100
]

{ #category : 'constants' }
MMCZoomModel class >> maximumPercent [
	"The largest zoom, in percent."

	^ 300
]

{ #category : 'constants' }
MMCZoomModel class >> minimumPercent [
	"The smallest zoom, in percent."

	^ 60
]

{ #category : 'constants' }
MMCZoomModel class >> step [
	"The uniform distance between two zoom levels, in percent."

	^ 10
]

{ #category : 'zooming' }
MMCZoomModel >> canZoomIn [
	"True when a larger zoom exists."

	^ self percent < self class maximumPercent
]

{ #category : 'zooming' }
MMCZoomModel >> canZoomOut [
	"True when a smaller zoom exists."

	^ self percent > self class minimumPercent
]

{ #category : 'zooming' }
MMCZoomModel >> isDefault [
	"True at the normal size."

	^ self percent = self class defaultPercent
]

{ #category : 'accessing' }
MMCZoomModel >> label [
	"The zoom as text, e.g. '120 %'."

	^ self percent printString , ' %'
]

{ #category : 'events' }
MMCZoomModel >> notifyChanged [
	"Tell the subscribers that the percent changed."

	subscribers ifNil: [ ^ self ].
	subscribers copy do: [ :each | each cull: self ]
]

{ #category : 'accessing' }
MMCZoomModel >> percent [
	"The current zoom, in percent."

	^ percent ifNil: [ percent := self class defaultPercent ]
]

{ #category : 'accessing' }
MMCZoomModel >> percent: aNumber [
	"Set the zoom to aNumber percent, clamped to the allowed range and snapped to the nearest step. Subscribers are told only when the value changes."

	| snapped old |
	snapped := (aNumber max: self class minimumPercent) min:
		           self class maximumPercent.
	snapped := self class minimumPercent
	           +
		           ((snapped - self class minimumPercent / self class step)
			            rounded * self class step).
	snapped := snapped min: self class maximumPercent.
	old := self percent.
	snapped = old ifTrue: [ ^ self ].
	percent := snapped.
	self notifyChanged
]

{ #category : 'zooming' }
MMCZoomModel >> reset [
	"Back to the normal size."

	self percent: self class defaultPercent
]

{ #category : 'accessing' }
MMCZoomModel >> scaledSize: aNumber [
	"Answer aNumber scaled by the zoom, rounded, at least 1."

	^ (aNumber * self percent / 100) rounded max: 1
]

{ #category : 'events' }
MMCZoomModel >> whenChangedDo: aBlock [
	"Evaluate aBlock (with the model) each time the percent changes. Several subscribers are supported."

	subscribers ifNil: [ subscribers := OrderedCollection new ].
	subscribers add: aBlock
]

{ #category : 'zooming' }
MMCZoomModel >> zoomIn [
	"One step larger (nothing at the maximum)."

	self percent: self percent + self class step
]

{ #category : 'zooming' }
MMCZoomModel >> zoomOut [
	"One step smaller (nothing at the minimum)."

	self percent: self percent - self class step
]
