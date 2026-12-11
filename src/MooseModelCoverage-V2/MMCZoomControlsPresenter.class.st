"
Small zoom controls: '-' button, the current percent (click resets to 100 %), '+' button. Wired to a MMCZoomModel and refreshed when it changes. One text line high.
"
Class {
	#name : 'MMCZoomControlsPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'zoomModel',
		'outButton',
		'labelButton',
		'inButton'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCZoomControlsPresenter class >> on: aZoomModel [
	"Controls driving aZoomModel."

	^ self new
		  zoom: aZoomModel;
		  yourself
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> defaultLayout [
	"One line: the three buttons with a width fitting their label."

	^ SpBoxLayout newLeftToRight
		  spacing: 2;
		  add: outButton
		  width: (MMCFontMetrics buttonWidthFor: '-' minimum: 24);
		  add: labelButton
		  width: (MMCFontMetrics buttonWidthFor: '300 %' minimum: 48);
		  add: inButton
		  width: (MMCFontMetrics buttonWidthFor: '+' minimum: 24);
		  yourself
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> initializePresenters [
	"The three buttons: '-', the current percent (reset on click) and '+'."

	outButton := self newButton.
	outButton
		label: '-';
		help: 'Zoom out';
		action: [ self zoomModel zoomOut ].
	labelButton := self newButton.
	labelButton
		help: 'Reset zoom';
		action: [ self zoomModel reset ].
	inButton := self newButton.
	inButton
		label: '+';
		help: 'Zoom in';
		action: [ self zoomModel zoomIn ].
	self refresh
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> preferredHeight [
	"The height of the row: one text line plus a small scaled padding."

	^ MMCFontMetrics lineHeight + (MMCFontMetrics scaled: 8)
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> preferredWidth [
	"The width of the three buttons and their spacing."

	^ (MMCFontMetrics buttonWidthFor: '-' minimum: 24)
	  + (MMCFontMetrics buttonWidthFor: '300 %' minimum: 48)
	  + (MMCFontMetrics buttonWidthFor: '+' minimum: 24) + 4
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> refresh [
	"Show the current label and enable the buttons according to the limits."

	labelButton label: self zoomModel label.
	outButton enabled: self zoomModel canZoomOut.
	inButton enabled: self zoomModel canZoomIn
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> zoom: aZoomModel [
	"Drive aZoomModel and follow its changes."

	zoomModel := aZoomModel.
	zoomModel whenChangedDo: [ self refresh ].
	self refresh
]

{ #category : 'initialization' }
MMCZoomControlsPresenter >> zoomModel [
	"The zoom model driven by the controls (a default one until set)."

	^ zoomModel ifNil: [ zoomModel := MMCZoomModel new ]
]
