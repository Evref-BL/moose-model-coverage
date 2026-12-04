"
The vertical scroll bar of the source text of the Layers panel, put in its own ruler at the far right of the whole panel (right of the flame diagram) instead of between the text and the diagram. It drives the scroll pane of the text (the scroll is shared with the text and the diagram): its value and thumb follow the pane, and dragging it scrolls the pane. The pane own vertical scroll bar is never shown (see MMCLayersPresenter>>sourceWidgetBuilt). The strip is always reserved, so that the layout does not depend on the scrolled content.
"
Class {
	#name : 'MMCScrollbarRuler',
	#superclass : 'RubScrolledTextSideRuler',
	#instVars : [
		'scrollbar'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCScrollbarRuler class >> key [

	^ #flameScrollbar
]

{ #category : 'layout' }
MMCScrollbarRuler >> computedWidthFrom: aRectangle [
	"The thickness of a scroll bar (always reserved)."

	^ self scrollPane
		  ifNil: [ 0 ]
		  ifNotNil: [ :pane | pane scrollBarThickness ]
]

{ #category : 'events' }
MMCScrollbarRuler >> handlesMouseWheel: anEvent [
	"The wheel over the scroll bar scrolls the text, like over the text."

	^ true
]

{ #category : 'layout' }
MMCScrollbarRuler >> layoutScrollbar [
	"Fill the ruler with the scroll bar (above the horizontal scroll bar of the pane when it shows), and follow the pane."

	| pane box |
	pane := self scrollPane.
	pane ifNil: [ ^ self ].
	box := self bounds.
	box := box bottom: box bottom - pane currentHScrollBarThickness.
	self scrollbar bounds = box ifFalse: [ self scrollbar bounds: box ].
	self syncScrollbar
]

{ #category : 'accessing' }
MMCScrollbarRuler >> level [
	"Lower than the one of the flame ruler (2): the rulers on the right are laid out from the lowest level, which is the furthest right."

	^ 1
]

{ #category : 'layout' }
MMCScrollbarRuler >> manageLayoutInBounds: aRectangle [

	| rest |
	rest := super manageLayoutInBounds: aRectangle.
	self layoutScrollbar.
	^ rest
]

{ #category : 'events' }
MMCScrollbarRuler >> mouseWheel: anEvent [
	"The scroll pane of the text scrolls; its offset change moves the thumb (see #scrollerOffsetChanged)."

	self scrollPane ifNotNil: [ :pane | pane mouseWheel: anEvent ]
]

{ #category : 'accessing' }
MMCScrollbarRuler >> scrollbar [
	"The scroll bar, created on first use: it drives the scroll pane of the text."

	^ scrollbar ifNil: [
			  scrollbar := RubScrollBar new
				               model: self scrollPane;
				               setValueSelector: #vScrollbarValue:;
				               yourself.
			  self addMorph: scrollbar.
			  scrollbar ]
]

{ #category : 'events' }
MMCScrollbarRuler >> scrollerOffsetChanged [

	super scrollerOffsetChanged.
	self syncScrollbar
]

{ #category : 'accessing' }
MMCScrollbarRuler >> side [
	"At the right of the diagram: this ruler is laid out first (see level)."

	^ #right
]

{ #category : 'layout' }
MMCScrollbarRuler >> syncScrollbar [
	"Put the value, the thumb and the steps of the scroll bar as the pane would, without notifying the pane. The bar is hidden when there is nothing to scroll."

	| pane pageDelta |
	pane := self scrollPane.
	pane ifNil: [ ^ self ].
	pageDelta := pane vPageDelta.
	self scrollbar
		scrollDelta: pageDelta / 10 pageDelta: pageDelta;
		interval: pane vScrollbarInterval;
		value: pane vScrollbarValue.
	self scrollbar visible: pane vLeftoverScrollRange > 0
]
