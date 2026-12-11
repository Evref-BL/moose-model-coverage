"
A reusable read-only code pane shared by the views of the coverage tools (coverage window, layers tab, comparison window): a read-only SpTextPresenter (#textPresenter, the inner presenter) with

- highlights: opaque colored segments (SpTextPresenterDecorator forHighlight) kept in #decorators. They are built from specs (#highlightSpecs:, dictionaries with #firstIndex, #endIndex exclusive and #color) or one by one (#addHighlightFrom:endIndex:color:), and put on the Rubric widget by #applyHighlights, which does nothing while the widget is not built (the highlights are then put when the widget is built, after the owner hooks of #whenWidgetBuiltDo:). #clearHighlights removes them from the widget and forgets them: it is done BEFORE the text changes (#text: removes the decorations of the widget first), changing a text that is decorated is quadratic and very slow;
- #showInterval: (select and scroll to the interval) and #selectionInterval:/#selectionInterval (no scroll);
- #wrapLines:/#wrapLines;
- a context menu: Inspect (enabled when #entityAtPositionBlock: answers an entity for the position under the mouse; #inspectBlock: receives it, default: inspect it), Copy (enabled when text is selected), then the items of #contextMenuExtraItemsBlock:;
- #whenWidgetBuiltDo: hooks called with the Rubric widget when it exists (rulers, theme detection...).

The class side offers #decoratorFrom:endIndex:color: and #applyDecorators:to: for the other small read-only texts (legend, banner) which use the same pattern.
"
Class {
	#name : 'MMCCodePanelPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'textPresenter',
		'decorators',
		'widgetBuiltBlocks',
		'entityAtPositionBlock',
		'inspectBlock',
		'extraMenuItemsBlock',
		'cursorMovedBlocks',
		'showsLineNumbers',
		'zoom',
		'baseFont',
		'zoomChangedBlocks',
		'outlineSpec',
		'outlineColor',
		'outlineMorphs'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'decorations' }
MMCCodePanelPresenter class >> applyDecorators: aCollection to: aTextPresenter [
	"Replace the decorations of the small text aTextPresenter (a legend, a banner...) by the decorators of aCollection. Without widget nothing is done: the owner calls this again when the widget is built (#whenBuiltDo:). Change the text BEFORE (decorations on a text that changes are quadratic and very slow)."

	aTextPresenter hasAdapter ifFalse: [ ^ self ].
	aTextPresenter removeAllTextSegmentDecorations.
	aCollection do: [ :each |
		aTextPresenter addTextSegmentDecoration: each ]
]

{ #category : 'decorations' }
MMCCodePanelPresenter class >> decoratorFrom: aFirstIndex endIndex: anEndIndex color: aColor [
	"Answer a highlight decorator of aColor on the interval aFirstIndex to: anEndIndex. The end index is EXCLUSIVE (Rubric text segment)."

	^ SpTextPresenterDecorator forHighlight
		  highlightColor: aColor;
		  interval: (aFirstIndex to: anEndIndex);
		  yourself
]

{ #category : 'outline' }
MMCCodePanelPresenter class >> normalizeOutlineIntervals: aCollection textSize: aSizeOrNil [
	"Answer the outline intervals to draw, as an Array of {first. last} (1-based, inclusive): the elements that are not an interval of integers (first and last answer integers, nil ignored) or are empty (last < first) are dropped, first is raised to 1, last is lowered to aSizeOrNil (no upper clamp when nil) and a clamped interval that became empty is dropped; the result is sorted by start and the overlapping or adjacent intervals are merged into one. Pure: needs no UI."

	| clean merged |
	aCollection ifNil: [ ^ #(  ) ].
	clean := OrderedCollection new.
	aCollection do: [ :each |
			| first last |
			each ifNotNil: [
					first := [ each first ]
						         on: Error
						         do: [ :error | nil ].
					last := [ each last ]
						        on: Error
						        do: [ :error | nil ].
					(first isInteger and: [ last isInteger ]) ifTrue: [
							first := first max: 1.
							aSizeOrNil ifNotNil: [ last := last min: aSizeOrNil ].
							first <= last ifTrue: [
									clean add: {
											first.
											last } ] ] ] ].
	clean := clean asSortedCollection: [ :a :b |
		         a first < b first or: [
			         a first = b first and: [ a last <= b last ] ] ].
	merged := OrderedCollection new.
	clean do: [ :each |
			(merged notEmpty and: [ each first <= (merged last last + 1) ])
				ifTrue: [
				merged last at: 2 put: (merged last last max: each last) ]
				ifFalse: [ merged add: each copy ] ].
	^ merged asArray
]

{ #category : 'outline' }
MMCCodePanelPresenter class >> outlineSegmentFrom: aFirstIndex to: anEndIndex color: aColor [
	"Answer a Rubric segment morph drawing a 2 px border of aColor around aFirstIndex to: anEndIndex (EXCLUSIVE end), transparent inside: the text and the highlights stay visible. Not yet on a widget (see Rubric addSegment:)."

	^ self
		  outlineSegmentFrom: aFirstIndex
		  to: anEndIndex
		  color: aColor
		  fillColor: Color transparent
]

{ #category : 'outline' }
MMCCodePanelPresenter class >> outlineSegmentFrom: aFirstIndex to: anEndIndex color: aColor fillColor: aFillColor [
	"Answer a decorative Rubric segment morph with a 2 px border of aColor and the fill aFillColor around aFirstIndex to: anEndIndex (EXCLUSIVE end). Not yet on a widget (see Rubric addSegment:).
	RubSegmentMorph keeps its own borderWidth and borderColor instance variables, read by #containsPoint: and #lineSegmentsDo:, which Morph>>borderWidth: and #borderColor: never write (they only touch the border style): with a transparent fill, a mouse move over the segment raised nil + 1. They are set here too. The morph is locked so that it is transparent to mouse events (hover and click reach the text area)."

	| morph |
	morph := RubPlainSegmentMorph from: aFirstIndex to: anEndIndex.
	morph
		color: aFillColor;
		borderColor: aColor;
		borderWidth: 2.
	morph
		instVarNamed: 'borderWidth' put: 2;
		instVarNamed: 'borderColor' put: aColor.
	morph lock.
	^ morph
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> addHighlightFrom: aFirstIndex endIndex: anEndIndex color: aColor [
	"Add an opaque highlight of aColor on aFirstIndex to: anEndIndex (EXCLUSIVE end, see #highlightSpecs:). It is put on the widget by #applyHighlights."

	decorators add: (self class
			 decoratorFrom: aFirstIndex
			 endIndex: anEndIndex
			 color: aColor)
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> applyHighlights [
	"Put the highlights on the text widget, then the outline again (removing the decorations of the widget removes every Rubric segment, the outline ones too). Without a widget nothing is done: they are put when the widget is built (a deferred action would pile up on each refresh)."

	textPresenter hasAdapter ifFalse: [ ^ self ].
	decorators do: [ :each |
		textPresenter addTextSegmentDecoration: each ].
	self applyOutline
]

{ #category : 'outline' }
MMCCodePanelPresenter >> applyOutline [
	"Put the outline on the text widget: the previous segments are removed first (idempotent), then one segment per interval, with an exclusive end. Without widget, outline or color nothing is drawn: the outline is drawn when the widget is built.
	Rubric adds a segment BEHIND the previous ones (#addSegment: uses #addMorphBack:): the outline morphs, added after the highlights, would lie under them, hidden by the opaque fills of a comparison. Each one is therefore moved to the front of the submorphs of its text area (the first submorph is drawn last), explicitly: Morph>>#comeToFront would act on the scrolled morph, the top renderer. The morph is locked and transparent inside, so it hides nothing."

	| widget |
	self removeOutlineMorphs.
	widget := self textWidget.
	(widget isNil or: [ outlineSpec isNil or: [ outlineColor isNil ] ])
		ifTrue: [ ^ self ].
	outlineMorphs := OrderedCollection new.
	self outlineIntervals do: [ :each |
			| morph |
			morph := self class
				         outlineSegmentFrom: each first
				         to: each last + 1
				         color: outlineColor.
			widget addSegment: morph.
			morph owner ifNotNil: [ :area | area addMorphFront: morph ].
			outlineMorphs add: morph ]
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> applyZoom [
	"Put the zoom on the text widget (nothing while there is none): the top visible line is remembered, the highlights removed (they are slow on a changing text), the font of the text area replaced by the scaled base font, the widget laid out again, the same top line scrolled back, the highlights put again, then the subscribers told."

	| widget topLine |
	widget := self textWidget.
	widget ifNil: [ ^ self ].
	self baseFont.
	topLine := self topVisibleLineIn: widget.
	self removeHighlightsFromWidget.
	widget textArea font: self fontForZoom.
	MMCFlameRulerInstaller refreshLayoutOf: widget.
	self scrollTopLine: topLine of: widget.
	self applyHighlights.
	MMCFlameRulerInstaller refreshLayoutOf: widget.
	zoomChangedBlocks copy do: [ :each | each cull: self ]
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> baseFont [
	"The font of the text area before any zoom, captured once per widget so repeated zooms never compound."

	^ baseFont ifNil: [
		  baseFont := self textWidget textArea textStyle defaultFont ]
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> clearHighlights [
	"Remove the decorations from the text widget and forget the highlights. Must be done before changing the text (quadratic and very slow otherwise)."

	self removeHighlightsFromWidget.
	self forgetHighlights
]

{ #category : 'outline' }
MMCCodePanelPresenter >> clearOutline [
	"Remove the outline from the text and forget it."

	outlineSpec := nil.
	outlineColor := nil.
	self removeOutlineMorphs
]

{ #category : 'events' }
MMCCodePanelPresenter >> contextMenuAt: aPosition [
	"Answer a new menu for a right click at aPosition (1-based, nil when the mouse is over no character): Inspect (first; only when an entity block is set, see #entityAtPositionBlock:; enabled when an entity is found at aPosition; it inspects that entity without moving the selection) then Copy (enabled when text is selected), then the extra items (see #contextMenuExtraItemsBlock:)."

	| menu entity extras |
	entity := self entityAtPosition: aPosition.
	extras := extraMenuItemsBlock
		          ifNil: [ #(  ) ]
		          ifNotNil: [ extraMenuItemsBlock cull: aPosition ].
	menu := SpMenuPresenter new.
	menu addGroup: [ :group |
			entityAtPositionBlock ifNotNil: [
					group addItem: [ :item |
							item
								name: 'Inspect';
								enabled: entity notNil;
								action: [ entity ifNotNil: [ self inspectEntity: entity ] ] ] ].
			group addItem: [ :item |
					item
						name: 'Copy';
						enabled: self textHasSelection;
						action: [ self copySelection ] ].
			(extras ifNil: [ #(  ) ]) do: [ :each |
					each isBlock
						ifTrue: [ group addItem: each ]
						ifFalse: [ group addMenuItem: each ] ] ].
	^ menu
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> contextMenuExtraItemsBlock: aBlock [
	"Set the block answering the extra items of the context menu (after Copy), or nil. It is evaluated at each popup with the text position under the mouse (nil when none); it answers a collection (or nil: no extras) of SpMenuItemPresenter or of one-argument blocks configuring a new item, like the argument of SpMenuGroupPresenter>>addItem:."

	extraMenuItemsBlock := aBlock
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> copySelection [
	"Copy the selection of the text widget to the clipboard; nothing without widget."

	textPresenter hasAdapter ifFalse: [ ^ self ].
	textPresenter adapter widget textArea editor copySelection
]

{ #category : 'accessing' }
MMCCodePanelPresenter >> decorators [
	"The highlight decorators of the text (in order, the very collection: do not modify it)."

	^ decorators
]

{ #category : 'initialization' }
MMCCodePanelPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: textPresenter;
		  yourself
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> entityAtPosition: aPosition [
	"The entity at aPosition according to #entityAtPositionBlock:, nil without block."

	^ entityAtPositionBlock ifNotNil: [ :block | block value: aPosition ]
]

{ #category : 'events' }
MMCCodePanelPresenter >> entityAtPositionBlock: aBlock [
	"Set the one-argument block answering the entity (or nil) at a 1-based text position; it adds the Inspect item to the context menu (enabled when an entity is found). Without it there is no Inspect item."

	entityAtPositionBlock := aBlock
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> fontForZoom [
	"The base font at the current zoom: same family, size scaled (the base font itself at 100 %)."

	| base |
	base := self baseFont.
	zoom isDefault ifTrue: [ ^ base ].
	^ LogicalFont
		  familyName: base familyName
		  pointSize: (zoom scaledSize: base pointSize)
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> forgetHighlights [
	"Forget the highlights without touching the widget (see #clearHighlights), before building new ones with #addHighlightFrom:endIndex:color:."

	decorators := OrderedCollection new
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> highlightSpecs: aCollection [
	"Replace the highlights (not put on the widget: see #applyHighlights) by one opaque highlight per spec. A spec is a dictionary with #firstIndex (1-based), #endIndex (EXCLUSIVE, as the end of a Rubric text segment) and #color, the shape of the specs of a color plan."

	self forgetHighlights.
	aCollection do: [ :spec |
			self
				addHighlightFrom: (spec at: #firstIndex)
				endIndex: (spec at: #endIndex)
				color: (spec at: #color) ]
]

{ #category : 'events' }
MMCCodePanelPresenter >> initializePresenters [
	"A read-only text, empty, without highlight, without outline, without line numbers, at 100 %. Its widget, when built, calls the owner hooks then puts the highlights (and the outline)."

	decorators := OrderedCollection new.
	outlineMorphs := OrderedCollection new.
	widgetBuiltBlocks := OrderedCollection new.
	cursorMovedBlocks := OrderedCollection new.
	zoomChangedBlocks := OrderedCollection new.
	showsLineNumbers := false.
	zoom := MMCZoomModel new.
	zoom whenChangedDo: [ self applyZoom ].
	textPresenter := self newText.
	textPresenter beNotEditable.
	textPresenter contextMenu: [
		self contextMenuAt: self mouseTextPosition ].
	textPresenter whenBuiltDo: [ self textWidgetBuilt ]
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> inspectBlock: aBlock [
	"Set the one-argument block evaluated with the entity to inspect (default: open the Pharo inspector on it). It is read when the item is run."

	inspectBlock := aBlock
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> inspectEntity: anEntity [

	inspectBlock
		ifNil: [ anEntity inspect ]
		ifNotNil: [ :block | block value: anEntity ]
]

{ #category : 'line numbers' }
MMCCodePanelPresenter >> installLineNumbersOn: aTextWidget [
	"Add the line number ruler to aTextWidget (Rubric ignores it when already there)."

	aTextWidget withRuler: MMCLineNumberRuler new
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> mouseTextPosition [
	"Answer the text position under the mouse (nil when none, see #textPositionAtGlobalPoint:). Rubric builds the context menu on the mouse down of the right click, so the hand is still on the clicked point."

	textPresenter hasAdapter ifFalse: [ ^ nil ].
	^ self textPositionAtGlobalPoint:
		  textPresenter adapter widget textArea currentHand position
]

{ #category : 'outline' }
MMCCodePanelPresenter >> outlineColor [
	"The color of the outline, nil when there is none."

	^ outlineColor
]

{ #category : 'outline' }
MMCCodePanelPresenter >> outlineIntervals [
	"The intervals currently outlined, {first. last} sorted, merged and clamped to the current text (empty when none)."

	outlineSpec ifNil: [ ^ #(  ) ].
	^ self class
		  normalizeOutlineIntervals: outlineSpec
		  textSize: self textSize
]

{ #category : 'outline' }
MMCCodePanelPresenter >> outlineIntervals: aCollection color: aColor [
	"Outline (a 2 px border, transparent inside) each interval of aCollection, {first. last} or first to: last (1-based, inclusive characters), in aColor. It replaces the previous outline. The intervals are normalised (see #normalizeOutlineIntervals:textSize: on the class side: sorted, adjacent ones merged, empty or invalid ones ignored, clamped to the text when drawn). The outline is drawn at once when the widget exists, else when it is built, and drawn again after each text replacement (the segments of Rubric vanish with the old text): see #text:, #applyHighlights. A nil or empty collection, or a nil color, clears the outline."

	| spec |
	spec := self class
		        normalizeOutlineIntervals: aCollection
		        textSize: nil.
	(spec isEmpty or: [ aColor isNil ]) ifTrue: [ ^ self clearOutline ].
	outlineSpec := spec.
	outlineColor := aColor.
	self applyOutline
]

{ #category : 'outline' }
MMCCodePanelPresenter >> outlineMorphs [
	"The segment morphs of the outline now on the widget (a copy; empty without widget or outline)."

	^ (outlineMorphs ifNil: [ #(  ) ]) asArray
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> refreshHighlights [
	"Put the current highlights again on the widget (the decorations of the widget are removed first). Idempotent."

	self removeHighlightsFromWidget.
	self applyHighlights
]

{ #category : 'highlights' }
MMCCodePanelPresenter >> removeHighlightsFromWidget [
	"Remove every Rubric segment of the widget: the highlights and the outline morphs (the outline is drawn again by #applyHighlights)."

	self removeOutlineMorphs.
	textPresenter hasAdapter ifTrue: [
		textPresenter removeAllTextSegmentDecorations ]
]

{ #category : 'outline' }
MMCCodePanelPresenter >> removeOutlineMorphs [
	"Take the outline segments off the widget (the segments are kept in the specification: see #applyOutline)."

	(outlineMorphs ifNil: [ ^ self ]) do: [ :each | each delete ].
	outlineMorphs := OrderedCollection new
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> resetZoom [
	"Back to 100 %."

	zoom reset
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> scrollTopLine: anIndex of: aWidget [
	"Scroll the pane of aWidget so that the paragraph line anIndex is at its top (as far as the text allows)."

	| lines pane target |
	lines := aWidget textArea paragraph ifNotNil: [ :each | each lines ].
	(lines isNil or: [ lines isEmpty ]) ifTrue: [ ^ self ].
	pane := aWidget scrollPane.
	target := ((lines at: (anIndex min: lines size)) top max: 0) min:
		          pane vLeftoverScrollRange.
	pane scrollBy: 0 @ (pane offset y - target)
]

{ #category : 'selection' }
MMCCodePanelPresenter >> selectionInterval [
	"The selected interval of the text (inclusive indexes)."

	^ textPresenter selectionInterval
]

{ #category : 'selection' }
MMCCodePanelPresenter >> selectionInterval: anInterval [
	"Select anInterval (inclusive indexes) without scrolling; see #showInterval:."

	textPresenter selectionInterval: anInterval
]

{ #category : 'events' }
MMCCodePanelPresenter >> selectionIntervalIn: aTextArea [
	"Answer the selected interval of the editor: from the first selected index to the last one (an empty interval n to: n - 1 for a caret)."

	| editor |
	editor := aTextArea editor.
	^ (editor markIndex min: editor pointIndex) to:
	  (editor markIndex max: editor pointIndex) - 1
]

{ #category : 'selection' }
MMCCodePanelPresenter >> showInterval: anInterval [
	"Select anInterval (inclusive characters) and scroll to it. The text does not notify any presenter of its owner by itself: nothing feeds back."

	textPresenter selectionInterval: anInterval.
	self textWidget ifNotNil: [ :widget |
			[ widget scrollPane scrollSelectionIntoView ]
				on: Error
				do: [ :error | "no layout yet: nothing to scroll" ] ]
]

{ #category : 'line numbers' }
MMCCodePanelPresenter >> showLineNumbers: aBoolean [
	"Show (true) or hide the line number of each source line at the left of the text. Works before and after the widget exists."

	showsLineNumbers := aBoolean.
	self textWidget ifNotNil: [ :widget |
			aBoolean
				ifTrue: [ self installLineNumbersOn: widget ]
				ifFalse: [ widget withoutRulerNamed: MMCLineNumberRuler key ].
			MMCFlameRulerInstaller refreshLayoutOf: widget ]
]

{ #category : 'text' }
MMCCodePanelPresenter >> showText: aString highlightSpecs: aCollection [
	"Show aString with the highlights of aCollection (see #highlightSpecs:) and the caret at the start: the decorations are removed first, then the text changes, then the new highlights are put (once the widget exists)."

	self clearHighlights.
	self text: aString.
	textPresenter selectionInterval: (1 to: 0).
	self highlightSpecs: aCollection.
	self applyHighlights
]

{ #category : 'line numbers' }
MMCCodePanelPresenter >> showsLineNumbers [
	"True when the line numbers are shown (or will be, once the widget is built)."

	^ showsLineNumbers
]

{ #category : 'events' }
MMCCodePanelPresenter >> subscribe: aBlock toCursorOf: aWidget [

	| textArea |
	textArea := aWidget textArea.
	textArea announcer unsubscribe: aBlock.
	textArea announcer
		when: RubSelectionChanged
		do: [ aBlock cull: (self selectionIntervalIn: textArea) ]
		for: aBlock
]

{ #category : 'text' }
MMCCodePanelPresenter >> text: aString [
	"Show aString. The decorations of the widget are removed BEFORE the text changes (quadratic and very slow otherwise); the highlights are kept: the owner replaces them (#highlightSpecs:, #clearHighlights) and calls #applyHighlights. The selection is not touched: see #selectionInterval: (1 to: 0) to put the caret at the start. The outline (see #outlineIntervals:color:) vanishes with the old text: it is drawn again on the new one."

	self removeHighlightsFromWidget.
	textPresenter text: aString.
	self applyOutline
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> textHasSelection [
	"Answer true when the text widget (built) has a non-empty selection."

	textPresenter hasAdapter ifFalse: [ ^ false ].
	^ [ textPresenter adapter widget textArea editor hasSelection ]
		  on: Error
		  do: [ :error | false ]
]

{ #category : 'context menu' }
MMCCodePanelPresenter >> textPositionAtGlobalPoint: aPoint [
	"Answer the 1-based position of the character under aPoint (world coordinates) in the text widget, or nil without widget, outside the visible text widget, on the blank right of a line, below the last line or on a line break. The area lives in a scrolled transform: globalPointToLocal: gives the paragraph coordinates. characterBlockAtPoint: answers the nearest caret position (the next character when the point is in the right half of a character): it is corrected to the character actually under the point. Never fails."

	textPresenter hasAdapter ifFalse: [ ^ nil ].
	^ [
		  | widget area local paragraph block index next |
		  widget := textPresenter adapter widget.
		  area := widget textArea.
		  (widget bounds containsPoint: aPoint) ifFalse: [ ^ nil ].
		  local := area globalPointToLocal: aPoint.
		  paragraph := area paragraph.
		  block := paragraph characterBlockAtPoint: local.
		  index := block stringIndex.
		  (local x < block left and: [ index > 1 ]) ifTrue: [
				  (paragraph characterBlockForIndex: index - 1) top = block top
					  ifTrue: [ index := index - 1 ] ].
		  (index between: 1 and: area text size) ifFalse: [ ^ nil ].
		  (#( 10 13 ) includes: (area text at: index) asInteger) ifTrue: [
			  ^ nil ].
		  block := paragraph characterBlockForIndex: index.
		  (local y between: block top and: block bottom) ifFalse: [ ^ nil ].
		  next := paragraph characterBlockForIndex: index + 1.
		  (next top = block top and: [ local x >= next left ]) ifTrue: [
			  ^ nil ].
		  index ]
		  on: Error
		  do: [ :error | nil ]
]

{ #category : 'accessing' }
MMCCodePanelPresenter >> textPresenter [
	"The inner read-only SpTextPresenter."

	^ textPresenter
]

{ #category : 'text' }
MMCCodePanelPresenter >> textSize [
	"The size of the text shown (0 when none)."

	^ textPresenter text ifNil: [ 0 ] ifNotNil: [ :each | each size ]
]

{ #category : 'accessing' }
MMCCodePanelPresenter >> textWidget [
	"The Rubric widget of the text, nil while it is not built."

	^ textPresenter hasAdapter
		  ifTrue: [ textPresenter adapter widget ]
		  ifFalse: [ nil ]
]

{ #category : 'events' }
MMCCodePanelPresenter >> textWidgetBuilt [
	"The widget exists: the owner hooks, the line numbers when enabled, the cursor subscriptions, the highlights, and a zoom other than 100 % is applied a little later (the style font of the widget is applied right after this event and would replace it)."

	| widget |
	widget := self textWidget.
	baseFont := nil.
	widgetBuiltBlocks do: [ :each | each cull: widget ].
	showsLineNumbers ifTrue: [ self installLineNumbersOn: widget ].
	cursorMovedBlocks do: [ :each |
		self subscribe: each toCursorOf: widget ].
	self applyHighlights.
	zoom isDefault ifFalse: [
		UIManager default defer: [ self applyZoom ] ]
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> topVisibleLineIn: aWidget [
	"Index of the paragraph line at the top of the pane (1 when not laid out)."

	| lines offset |
	lines := aWidget textArea paragraph ifNotNil: [ :each | each lines ].
	(lines isNil or: [ lines isEmpty ]) ifTrue: [ ^ 1 ].
	offset := aWidget scrollPane offset y.
	^ (lines findFirst: [ :each | each bottom > offset ]) max: 1
]

{ #category : 'events' }
MMCCodePanelPresenter >> whenCursorMovedDo: aBlock [
	"Evaluate aBlock (with the selected interval of the text as argument, if it takes one: from the first selected index to the last one, n to: n - 1 for a caret) each time the cursor or the selection moves (Rubric announces RubSelectionChanged; the Spec selection hook does not see a mere cursor move). Subscribed at once when the widget exists, else when it is built."

	cursorMovedBlocks add: aBlock.
	self textWidget ifNotNil: [ :widget |
		self subscribe: aBlock toCursorOf: widget ]
]

{ #category : 'events' }
MMCCodePanelPresenter >> whenWidgetBuiltDo: aBlock [
	"Evaluate aBlock (with the Rubric widget as argument, if it takes one) when the widget of the text is built (window opening), BEFORE the highlights are put: the block may replace them (theme detection) and install rulers. Blocks are called in the order of registration; they are not called again when the widget is rebuilt by another one: call #textWidget for the current widget."

	widgetBuiltBlocks add: aBlock
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> whenZoomChangedDo: aBlock [
	"Evaluate aBlock (with the panel) after a zoom was applied to the text."

	zoomChangedBlocks add: aBlock
]

{ #category : 'wrapping' }
MMCCodePanelPresenter >> wrapLines [
	"Answer whether the long lines are wrapped."

	^ textPresenter isWrapWord
]

{ #category : 'wrapping' }
MMCCodePanelPresenter >> wrapLines: aBoolean [
	"Wrap the long lines at the width of the panel (true) or show one source line as one visual line (false). The default is the one of SpTextPresenter (wrapped)."

	aBoolean
		ifTrue: [ textPresenter beWrapWord ]
		ifFalse: [ textPresenter beNotWrapWord ]
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> zoom [
	"The zoom model of the text (shared with the controls)."

	^ zoom
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> zoomIn [
	"One zoom step larger."

	zoom zoomIn
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> zoomOut [
	"One zoom step smaller."

	zoom zoomOut
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> zoomPercent [
	"The zoom of the text, in percent."

	^ zoom percent
]

{ #category : 'zoom' }
MMCCodePanelPresenter >> zoomPercent: aNumber [
	"Zoom the text to aNumber percent (clamped, in steps)."

	zoom percent: aNumber
]
