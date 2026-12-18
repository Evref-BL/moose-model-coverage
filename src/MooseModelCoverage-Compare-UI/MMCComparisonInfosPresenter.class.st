"
The 'Comparison infos' window of the comparison view: the summary (verdict, details of the header, pointer to the warnings) on top and a notebook (Zones of the selected file, Types, Layers, Warnings) below. Thin view of an MMCComparisonViewState: build with #on: aViewState, call #refresh when the selected file of the state changed (the zones follow the file; the other pages do not).
"
Class {
	#name : 'MMCComparisonInfosPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'state',
		'summaryPresenter',
		'notebookPresenter',
		'zonesPresenter',
		'typesPresenter',
		'layersPresenter',
		'warningsPresenter'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'building' }
MMCComparisonInfosPresenter >> buildNotebook [
	"Zones, Types, Layers and Warnings."

	zonesPresenter := self newList.
	zonesPresenter display: [ :zone | state navigator zoneLabelFor: zone ].
	typesPresenter := self newTable.
	#( 'Type' #typeName 'Only A' #onlyA 'Only B' #onlyB 'Both' #both
	   'Divergence' #divergence 'Share' #shareText ) pairsDo: [
			:title
			:selector |
			typesPresenter addColumn: (SpStringTableColumn new
					 title: title;
					 evaluated: [ :row | (row perform: selector) asString ];
					 yourself) ].
	layersPresenter := self newTable.
	layersPresenter
		addColumn: (SpStringTableColumn new
				 title: 'Layer';
				 evaluated: [ :each | each key asString ];
				 yourself);
		addColumn: (SpStringTableColumn new
				 title: 'Value';
				 evaluated: [ :each | each value asString ];
				 yourself).
	warningsPresenter := self newList.
	notebookPresenter := self newNotebook.
	notebookPresenter
		addPageTitle: 'Zones' provider: [ zonesPresenter ];
		addPageTitle: 'Types' provider: [ typesPresenter ];
		addPageTitle: 'Layers' provider: [ layersPresenter ];
		addPageTitle: 'Warnings' provider: [ warningsPresenter ]
]

{ #category : 'layout' }
MMCComparisonInfosPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: summaryPresenter
		  height:
			  (MMCFontMetrics frameHeightForLines:
					   (self summaryLines size max: 3)) + MMCFontMetrics lineHeight;
		  add: notebookPresenter;
		  yourself
]

{ #category : 'layout' }
MMCComparisonInfosPresenter >> initialExtent [

	^ MMCFontMetrics scaledExtent: 900 @ 600
]

{ #category : 'initialization' }
MMCComparisonInfosPresenter >> initializePresenters [
	"Build the summary and the notebook, then fill them from the view state."

	summaryPresenter := self newText.
	summaryPresenter
		beNotEditable;
		beWrapWord.
	self buildNotebook.
	self refresh
]

{ #category : 'initialization' }
MMCComparisonInfosPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Comparison infos';
		initialExtent: self initialExtent
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> layersPresenter [

	^ layersPresenter
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> notebookPresenter [

	^ notebookPresenter
]

{ #category : 'refreshing' }
MMCComparisonInfosPresenter >> refresh [
	"Fill the summary and the pages from the view state (the zones are those of the selected file, filtered by the type)."

	| comparable |
	summaryPresenter text: (String cr join: self summaryLines).
	zonesPresenter items: state navigator zones.
	typesPresenter items: state typeRows.
	layersPresenter items: state layerRows.
	warningsPresenter items: state header warningLines.
	comparable := state header isComparable.
	{
		zonesPresenter.
		typesPresenter.
		layersPresenter } do: [ :each | each enabled: comparable ]
]

{ #category : 'initialization' }
MMCComparisonInfosPresenter >> setModelBeforeInitialization: aViewState [

	state := aViewState
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> state [

	^ state
]

{ #category : 'refreshing' }
MMCComparisonInfosPresenter >> summaryLines [
	"Verdict, detail lines of the header, and a pointer to the warnings when there are some."

	| header lines |
	header := state header.
	lines := OrderedCollection with: header bannerText.
	lines addAll: header detailLines.
	header hasWarnings ifTrue: [
			lines add: header warningLines size printString
				, ' warning(s): see the Warnings tab' ].
	^ lines
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> summaryPresenter [

	^ summaryPresenter
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> typesPresenter [

	^ typesPresenter
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> warningsPresenter [

	^ warningsPresenter
]

{ #category : 'accessing' }
MMCComparisonInfosPresenter >> zonesPresenter [

	^ zonesPresenter
]
