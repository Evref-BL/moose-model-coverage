"
A line of text of MMCStubTextArea (the protocol of the lines of a Rubric paragraph read by MMCTintOverlayMorph). Test helper.
"
Class {
	#name : 'MMCStubTextLine',
	#superclass : 'Object',
	#instVars : [
		'first',
		'last',
		'top',
		'bottom',
		'left',
		'actualWidth'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'accessing' }
MMCStubTextLine >> actualWidth [ ^ actualWidth
]

{ #category : 'accessing' }
MMCStubTextLine >> bottom [ ^ bottom
]

{ #category : 'accessing' }
MMCStubTextLine >> first [ ^ first
]

{ #category : 'initialization' }
MMCStubTextLine >> first: aFirst last: aLast top: aTop bottom: aBottom left: aLeft width: aWidth [
	first := aFirst.
	last := aLast.
	top := aTop.
	bottom := aBottom.
	left := aLeft.
	actualWidth := aWidth
]

{ #category : 'accessing' }
MMCStubTextLine >> last [ ^ last
]

{ #category : 'accessing' }
MMCStubTextLine >> left [ ^ left
]

{ #category : 'accessing' }
MMCStubTextLine >> top [ ^ top
]
