"
The 'Layers' page of the source panel of MMCCoveragePresenter: metrics text above, legend, and the scrollable MMCLayerMorph.
"
Class {
	#name : 'MMCLayersPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'metricsPresenter',
		'legendPresenter',
		'scrollPresenter',
		'layerMorph',
		'legendMorph',
		'scrollPane'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'initialization' }
MMCLayersPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: metricsPresenter height: MMCFontMetrics lineHeight * 2 + 8;
		  add: legendPresenter height: legendMorph height;
		  add: scrollPresenter;
		  yourself
]

{ #category : 'accessing' }
MMCLayersPresenter >> emphasizedEntity: anEntity [

	layerMorph emphasizedEntity: anEntity
]

{ #category : 'initialization' }
MMCLayersPresenter >> initializePresenters [

	metricsPresenter := self newText.
	metricsPresenter beNotEditable.
	layerMorph := MMCLayerMorph new.
	legendMorph := MMCLayerLegendMorph new.
	scrollPane := ScrollPane new.
	scrollPane hideHScrollBarIndefinitely: true.
	scrollPane scroller addMorph: layerMorph.
	legendPresenter := self instantiate: SpMorphPresenter.
	legendPresenter morph: legendMorph.
	scrollPresenter := self instantiate: SpMorphPresenter.
	scrollPresenter morph: scrollPane
]

{ #category : 'accessing' }
MMCLayersPresenter >> layerMorph [

	^ layerMorph
]

{ #category : 'accessing' }
MMCLayersPresenter >> legendMorph [

	^ legendMorph
]

{ #category : 'accessing' }
MMCLayersPresenter >> metricsPresenter [

	^ metricsPresenter
]

{ #category : 'accessing' }
MMCLayersPresenter >> metricsText: aString [

	metricsPresenter text: aString
]

{ #category : 'accessing' }
MMCLayersPresenter >> onSelect: aBlock [

	layerMorph onSelect: aBlock
]

{ #category : 'accessing' }
MMCLayersPresenter >> scrollPane [

	^ scrollPane
]

{ #category : 'accessing' }
MMCLayersPresenter >> showGeometry: aGeometry [
	"Show aGeometry in the scrollable morph, back at the top (the content lives in the coordinates of the scroller, from 0@0)."

	layerMorph geometry: aGeometry.
	layerMorph position: 0 @ 0.
	scrollPane setScrollDeltas.
	scrollPane vScrollValue: 0
]

{ #category : 'accessing' }
MMCLayersPresenter >> showLegendTypes: typeAssociations depths: depthAssociations [
	"The legend height follows its content: the layout is rebuilt when it changes."

	| previous |
	previous := legendMorph height.
	legendMorph showTypes: typeAssociations depths: depthAssociations.
	previous = legendMorph height ifFalse: [
		self layout: self defaultLayout ]
]

{ #category : 'accessing' }
MMCLayersPresenter >> viewportHeight [
	"Height available to the bands: the one of the scroll pane once displayed, else a default."

	^ scrollPane height > 50
		  ifTrue: [ scrollPane height ]
		  ifFalse: [ 600 ]
]
