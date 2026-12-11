"
The 'Layers' tab: a summary table (scope, fine coverage, mean depth, max depth, surface, files: one row for the model and one for the current file, read-only fields), the Wrap lines check box (unchecked by default: one source line is one visual line) and the Open in browser button, the legend, then the SOURCE TEXT of the current file (read-only, selectable, same widget and font as the flat view) on which the layers are drawn: a background tint per run of characters according to the coverage depth (a run covered by a leaf region is also underlined), a flame diagram (MMCFlameRuler) at the right of the text with one rectangle per region and per nesting level, and the vertical scroll bar of the text (MMCScrollbarRuler) at the far right of the panel, right of the diagram. The text, its tints, its diagram and its scroll bar live in the same Rubric widget, so they scroll together and stay aligned. Nothing is built before the tab is displayed.
"
Class {
	#name : 'MMCLayersPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'legendPresenter',
		'legendMorph',
		'openButton',
		'gutterRuler',
		'sourceText',
		'tintPlan',
		'tintColorBlock',
		'underlineBlock',
		'tintMorphs',
		'emphasisMorphs',
		'emphasis',
		'textShown',
		'summaryHeaders',
		'summaryRows',
		'wrapCheckBox',
		'scrollbarRuler',
		'codePanel',
		'zoomControls'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCLayersPresenter class >> summaryColumns [
	"The titles of the columns of the summary table."

	^ #( 'Scope' 'Fine coverage' 'Mean depth' 'Max depth' 'Surface'
	     'Files' )
]

{ #category : 'accessing' }
MMCLayersPresenter class >> summaryScopes [
	"The scopes of the rows of the summary table, in order."

	^ #( 'Layered coverage' 'Current file' )
]

{ #category : 'emphasis' }
MMCLayersPresenter >> applyEmphasis [
	"Put the emphasis segments on the text (a border around each interval of the emphasized entity). Nothing without widget."

	| widget |
	self removeEmphasisMorphs.
	widget := self sourceWidget.
	(widget isNil or: [ emphasis isNil ]) ifTrue: [ ^ self ].
	emphasis second do: [ :interval |
			| morph |
			morph := MMCCodePanelPresenter
				         outlineSegmentFrom: interval first
				         to: interval last + 1
				         color: emphasis third
				         fillColor: (emphasis third alpha: 0.15).
			widget addSegment: morph.
			emphasisMorphs add: morph ]
]

{ #category : 'updating' }
MMCLayersPresenter >> applyTints [
	"Put the tints on the text: one overlay morph draws all of them (the translucent background of each run, plus a solid underline for the characters covered by a leaf region), only for the visible lines (see MMCTintOverlayMorph). Nothing without widget or plan."

	| widget overlay |
	self removeTintMorphs.
	widget := self sourceWidget.
	(widget isNil or: [ tintPlan isNil ]) ifTrue: [ ^ self ].
	overlay := MMCTintOverlayMorph new.
	overlay
		tints: tintPlan tints
		colors: tintColorBlock
		underlines: underlineBlock.
	widget textArea addMorphBack: overlay.
	tintMorphs add: overlay
]

{ #category : 'accessing' }
MMCLayersPresenter >> codePanel [
	"The reusable code panel showing the source text (line numbers, zoom)."

	^ codePanel
]

{ #category : 'initialization' }
MMCLayersPresenter >> defaultLayout [

	| lineHeight |
	lineHeight := MMCFontMetrics lineHeight.
	^ SpBoxLayout newTopToBottom
		  add: self summaryLayout
		  height:
			  lineHeight + (MMCFontMetrics scaled: 8) * (summaryRows size + 1);
		  add: (SpBoxLayout newLeftToRight
				   add: wrapCheckBox;
				   add: zoomControls width: zoomControls preferredWidth;
				   add: openButton
				   width:
					   (MMCFontMetrics buttonWidthFor: 'Open in browser' minimum: 110);
				   yourself)
		  height: (lineHeight + (MMCFontMetrics scaled: 10) max:
				   zoomControls preferredHeight);
		  add: legendPresenter height: legendMorph height;
		  add: codePanel;
		  yourself
]

{ #category : 'accessing' }
MMCLayersPresenter >> dimmedAlpha: aNumber [

	gutterRuler dimmedAlpha: aNumber
]

{ #category : 'emphasis' }
MMCLayersPresenter >> emphasizedEntity: anEntity [
	"Emphasize anEntity in the bars (the others are dimmed); the text is not touched (see emphasizedEntity:intervals:color:)."

	gutterRuler emphasizedEntity: anEntity
]

{ #category : 'emphasis' }
MMCLayersPresenter >> emphasizedEntity: anEntity intervals: aCollection color: aColor [
	"Emphasize anEntity: its bars are opaque and the others dimmed, and the text of each interval of aCollection (inclusive character intervals) gets a stronger tint and a border of color aColor. nil anEntity: nothing emphasized. Answer true when the emphasis changed."

	| new |
	new := anEntity ifNotNil: [
			       {
				       anEntity.
				       aCollection asArray.
				       aColor } ].
	(emphasis notNil and: [
			 new notNil and: [
					 emphasis first == anEntity and: [
						 emphasis second = new second and: [ emphasis third = aColor ] ] ] ])
		ifTrue: [ ^ false ].
	(emphasis isNil and: [ new isNil ]) ifTrue: [
			self emphasizedEntity: nil.
			^ false ].
	emphasis := new.
	self emphasizedEntity: anEntity.
	self applyEmphasis.
	^ true
]

{ #category : 'tints' }
MMCLayersPresenter >> fillSource [
	"Put the text, the tints and the emphasis in the widget when they are not there yet (nothing without widget)."

	self sourceWidget ifNil: [ ^ self ].
	self syncText.
	tintMorphs isEmpty ifTrue: [ self applyTints ].
	emphasisMorphs isEmpty ifTrue: [ self applyEmphasis ]
]

{ #category : 'accessing' }
MMCLayersPresenter >> flameFraction [
	"nil in automatic mode (default): the diagram has its natural width, its columns at their default width, next to the text. Otherwise the explicit share (0.2 to 0.85) of the width of the text and the diagram, set by this presenter or by the drag of the handle. Kept while the window is open, whatever the file shown."

	^ gutterRuler flameFraction
]

{ #category : 'accessing' }
MMCLayersPresenter >> flameFraction: aNumberOrNil [
	"Give aNumberOrNil (bounded 0.05 to 0.85) of the width to the diagram, or nil to go back to the automatic natural width: the ruler and the text are laid out again at once (geometry and tints are kept). The user does the same by dragging the handle, the bar between the text and the diagram (double click: automatic), see MMCFlameRuler."

	gutterRuler flameFraction: aNumberOrNil
]

{ #category : 'accessing' }
MMCLayersPresenter >> flameRuler [
	"The flame diagram ruler (right of the source text)."

	^ gutterRuler
]

{ #category : 'accessing' }
MMCLayersPresenter >> geometry [
	"The geometry shown, nil when none."

	^ gutterRuler geometry
]

{ #category : 'accessing' }
MMCLayersPresenter >> gutterRuler [
	"The flame diagram ruler (right of the source text)."

	^ gutterRuler
]

{ #category : 'initialization' }
MMCLayersPresenter >> initializePresenters [

	self initializeSummary.
	openButton := self newButton.
	openButton
		label: 'Open in browser';
		help:
			'Export the layered view of the current file as a standalone HTML page (zoom, tooltips, highlight) and open it in the web browser. Disabled without readable file.';
		enabled: false.
	wrapCheckBox := self newCheckBox.
	wrapCheckBox
		label: 'Wrap lines';
		help:
			'Wrap the long lines of the source text at the width of the panel. Off: one source line is one visual line.';
		state: false;
		whenChangedDo: [ :state | self wrapChanged: state ].
	legendMorph := MMCLayerLegendMorph new.
	legendPresenter := self instantiate: SpMorphPresenter.
	legendPresenter morph: legendMorph.
	"The source text is the reusable read-only code panel. By default one source line is exactly one visual line: no word wrap, whatever the width (see wrapChanged:). The flame rectangles are aligned on the lines of the paragraph. Line numbers and zoom come from the panel."
	codePanel := self instantiate: MMCCodePanelPresenter.
	codePanel wrapLines: false.
	codePanel showLineNumbers: true.
	codePanel whenZoomChangedDo: [ self zoomChanged ].
	zoomControls := self instantiate: MMCZoomControlsPresenter.
	zoomControls zoom: codePanel zoom.
	gutterRuler := MMCFlameRuler new.
	scrollbarRuler := MMCScrollbarRuler new.
	tintMorphs := OrderedCollection new.
	emphasisMorphs := OrderedCollection new.
	codePanel whenWidgetBuiltDo: [ self sourceWidgetBuilt ]
]

{ #category : 'initialization' }
MMCLayersPresenter >> initializeSummary [
	"The table of the layered figures: a row of titles, then one row per scope (see summaryScopes) made of its name and one read-only field per figure. A column of the grid is as wide as its widest widget: the titles are padded with spaces up to the width of the figures (see summaryColumnWidth:), so that these are readable whatever the font."

	summaryHeaders := self class summaryColumns withIndexCollect: [
			                  :each
			                  :column |
			                  self newLabel
				                  label:
					                  (self paddedSummaryTitle: each column: column);
				                  addStyle: 'bold';
				                  yourself ].
	summaryRows := self class summaryScopes collect: [ :scope |
			               (1 to: self class summaryColumns size) collect: [
					               :column |
					               column = 1
						               ifTrue: [
								               self newLabel
									               label: scope;
									               yourself ]
						               ifFalse: [
								               self newTextInput
									               beNotEditable;
									               yourself ] ] ]
]

{ #category : 'accessing' }
MMCLayersPresenter >> legendMorph [

	^ legendMorph
]

{ #category : 'accessing' }
MMCLayersPresenter >> onBackgroundClicked: aBlock [
	"aBlock is evaluated when the empty area of the flame is clicked."

	gutterRuler onBackgroundClicked: aBlock
]

{ #category : 'accessing' }
MMCLayersPresenter >> onOpenInBrowser: aBlock [
	"Set the zero-argument block evaluated by the Open in browser button."

	openButton action: aBlock
]

{ #category : 'accessing' }
MMCLayersPresenter >> onSelect: aBlock [
	"aBlock is evaluated with the entity of the clicked rectangle."

	gutterRuler onSelect: aBlock
]

{ #category : 'accessing' }
MMCLayersPresenter >> openButton [

	^ openButton
]

{ #category : 'accessing' }
MMCLayersPresenter >> openEnabled: aBoolean [
	"Enable or disable the Open in browser button."

	openButton enabled: aBoolean
]

{ #category : 'summary' }
MMCLayersPresenter >> paddedSummaryTitle: aString column: aColumn [
	"aString followed by the spaces that make it as wide as the figures of its column (the first and last columns are not padded)."

	| missing count |
	(aColumn between: 2 and: self class summaryColumns size - 1)
		ifFalse: [ ^ aString ].
	missing := (self summaryColumnWidth: aColumn)
	           - (MMCFontMetrics textWidth: aString).
	count := (missing / (MMCFontMetrics textWidth: ' ')) ceiling max: 0.
	^ aString , (String new: count withAll: Character space)
]

{ #category : 'wrapping' }
MMCLayersPresenter >> refreshAfterWrapChange [
	"Lay out the widget again and redraw the rulers: the lines of the paragraph (and so the place of the rectangles) changed."

	MMCFlameRulerInstaller refreshLayoutOf: self sourceWidget
]

{ #category : 'tints' }
MMCLayersPresenter >> removeEmphasisMorphs [

	emphasisMorphs do: [ :each | each delete ].
	emphasisMorphs := OrderedCollection new
]

{ #category : 'tints' }
MMCLayersPresenter >> removeTintMorphs [

	tintMorphs do: [ :each | each delete ].
	tintMorphs := OrderedCollection new
]

{ #category : 'scrolling' }
MMCLayersPresenter >> scrollToPosition: aPosition [
	"Scroll the source text so that the line of the character aPosition is visible (a quarter of the height below the top when it was not). Nothing while the text is not laid out. Answer true when the text scrolled."

	| widget paragraph lines index line pane offset height target |
	widget := self sourceWidget.
	widget ifNil: [ ^ false ].
	paragraph := widget textArea paragraph.
	lines := paragraph ifNotNil: [ :each | each lines ].
	(lines isNil or: [ lines isEmpty ]) ifTrue: [ ^ false ].
	index := (MMCLineSpans
		          firstPositions:
		          (lines collect: [ :each | each first ]) asArray
		          size: sourceText size) lineOfPosition: aPosition.
	line := lines at: index.
	pane := widget scrollPane.
	offset := pane offset y.
	height := pane height.
	(line top >= offset and: [ line bottom <= (offset + height) ])
		ifTrue: [ ^ false ].
	target := (line top - (height // 4) max: 0) min:
		          pane vLeftoverScrollRange.
	pane scrollBy: 0 @ (offset - target).
	^ true
]

{ #category : 'accessing' }
MMCLayersPresenter >> scrollbarRuler [
	"The ruler holding the vertical scroll bar of the text, at the far right of the panel."

	^ scrollbarRuler
]

{ #category : 'accessing' }
MMCLayersPresenter >> showGeometry: aGeometry [
	"Show aGeometry as a flame diagram at the right of the source text."

	gutterRuler geometry: aGeometry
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

{ #category : 'tints' }
MMCLayersPresenter >> showSource: aString tints: aPlan colors: aColorBlock underlines: anUnderlineBlock [
	"Show aString (the text of the file; nil: nothing) with the background tints of aPlan (a MMCLayerTintPlan). aColorBlock answers the color of the tint of a MMCLayerTint, anUnderlineBlock the color of the underline of a fine one. The text of the widget is only replaced when it changed, and only once the widget exists (laying out a big text while the widget is being built is much slower): the tints are put at once when the widget exists, else when it is built. The emphasis is reset (it must be given again: its intervals belong to the previous file)."

	self removeEmphasisMorphs.
	self removeTintMorphs.
	emphasis := nil.
	sourceText := aString.
	tintPlan := aPlan.
	tintColorBlock := aColorBlock.
	underlineBlock := anUnderlineBlock.
	self syncText.
	self applyTints
]

{ #category : 'summary' }
MMCLayersPresenter >> showSummaryRows: aCollection [
	"Show the rows of the summary table. Each element of aCollection is an Array of the texts of a row (scope, fine coverage, mean depth, max depth, surface, files, see MMCLayerSummaryFormatter class>>rowFor:scope:files:); it goes to the row of its scope (the first text). A scope without row is shown empty."

	summaryRows do: [ :cells |
			| row |
			row := aCollection
				       detect: [ :each | each first = cells first label ]
				       ifNone: [ nil ].
			2 to: cells size do: [ :column |
					(cells at: column) text:
						(row ifNil: [ '' ] ifNotNil: [ :texts | texts at: column ]) ] ]
]

{ #category : 'accessing' }
MMCLayersPresenter >> sourcePresenter [
	"The inner SpTextPresenter of the code panel showing the source text."

	^ codePanel textPresenter
]

{ #category : 'tints' }
MMCLayersPresenter >> sourceWidget [
	"The Rubric widget of the source text, or nil while it is not built."

	^ codePanel textWidget
]

{ #category : 'events' }
MMCLayersPresenter >> sourceWidgetBuilt [
	"The Rubric widget of the source text exists: put the flame diagram at its right, the scroll bar at the far right and follow the cursor (see MMCFlameRulerInstaller). The text and the tints are put a little later (next UI cycle): the style (font) of the widget is applied right after this event and lays out again a text already there, which would double the cost of the big files."

	| widget |
	widget := self sourceWidget.
	widget ifNil: [ ^ self ].
	MMCFlameRulerInstaller
		installOn: widget
		left: nil
		right: gutterRuler
		scrollbar: scrollbarRuler.
	UIManager default defer: [ self fillSource ]
]

{ #category : 'summary' }
MMCLayersPresenter >> summaryColumnWidth: aColumn [
	"Width of a column of the summary table: the one of its title or, when wider, of the widest figure it holds (with the current font) plus the padding of a field."

	| sample |
	sample := aColumn = 2
		          ifTrue: [ '100.0 %' ]
		          ifFalse: [
				          aColumn = 3
					          ifTrue: [ '10.00' ]
					          ifFalse: [ '9999999' ] ].
	^ (MMCFontMetrics textWidth: (self class summaryColumns at: aColumn))
		  max:
		  (MMCFontMetrics textWidth: sample) + (MMCFontMetrics scaled: 14)
]

{ #category : 'summary' }
MMCLayersPresenter >> summaryLayout [
	"The grid of the summary table: titles on the first row, one row per scope. The columns have the width of their widgets, except the last one (files) which takes the rest."

	| grid columns |
	columns := self class summaryColumns size.
	grid := SpGridLayout new.
	grid
		beColumnNotHomogeneous;
		beRowNotHomogeneous;
		columnSpacing: (MMCFontMetrics scaled: 6);
		rowSpacing: (MMCFontMetrics scaled: 3).
	summaryHeaders withIndexDo: [ :each :column |
		grid add: each atPoint: column @ 1 ].
	summaryRows withIndexDo: [ :cells :row |
			cells withIndexDo: [ :each :column |
				grid add: each atPoint: column @ (row + 1) ] ].
	1 to: columns - 1 do: [ :column | grid column: column expand: false ].
	grid column: columns expand: true.
	1 to: summaryRows size + 1 do: [ :row | grid row: row expand: false ].
	^ grid
]

{ #category : 'summary' }
MMCLayersPresenter >> summaryPresenters [
	"The presenters of the summary table: one Array per scope, its label then its read-only fields."

	^ summaryRows
]

{ #category : 'summary' }
MMCLayersPresenter >> summaryTexts [
	"The texts shown by the summary table: one Array per scope (scope, fine coverage, mean depth, max depth, surface, files)."

	^ summaryRows collect: [ :cells |
			  cells withIndexCollect: [ :each :column |
					  column = 1
						  ifTrue: [ each label ]
						  ifFalse: [ each text ] ] ]
]

{ #category : 'tints' }
MMCLayersPresenter >> syncText [
	"Put the text in the widget when it exists and does not show it yet."

	self sourceWidget ifNil: [ ^ self ].
	textShown = sourceText ifTrue: [ ^ self ].
	codePanel text: (sourceText ifNil: [ '' ]).
	textShown := sourceText
]

{ #category : 'accessing' }
MMCLayersPresenter >> typeNameBlock: aBlock [

	gutterRuler typeNameBlock: aBlock
]

{ #category : 'accessing' }
MMCLayersPresenter >> viewportHeight [
	"Height available to the diagram: the one of the source text once displayed, else a default."

	| widget |
	widget := self sourceWidget.
	^ (widget notNil and: [ widget height > 50 ])
		  ifTrue: [ widget height ]
		  ifFalse: [ 600 ]
]

{ #category : 'wrapping' }
MMCLayersPresenter >> wrapChanged: aBoolean [
	"The Wrap lines check box changed: the text is wrapped at the width of the panel (true) or one source line is one visual line (false). The paragraph is composed again by the widget; the flame diagram and the tints follow its lines (the ruler reads the lines of the paragraph, see refreshAfterWrapChange)."

	codePanel wrapLines: aBoolean.
	self refreshAfterWrapChange
]

{ #category : 'wrapping' }
MMCLayersPresenter >> wrapCheckBox [

	^ wrapCheckBox
]

{ #category : 'wrapping' }
MMCLayersPresenter >> wrapLines [
	"Whether the long lines of the source text are wrapped (false by default)."

	^ wrapCheckBox state
]

{ #category : 'wrapping' }
MMCLayersPresenter >> wrapLines: aBoolean [
	"Check or uncheck Wrap lines (the text follows)."

	wrapCheckBox state: aBoolean
]

{ #category : 'zoom' }
MMCLayersPresenter >> zoomChanged [
	"The zoom of the code panel was applied (the panel laid the text out again): put the emphasis segments again (one morph per interval) and sync the scroll bar."

	self applyEmphasis.
	scrollbarRuler syncScrollbar
]

{ #category : 'accessing' }
MMCLayersPresenter >> zoomControls [
	"The zoom controls of the code panel."

	^ zoomControls
]
