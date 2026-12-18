"
Thin Spec2 view of a coverage comparison (MMCCoverageComparison). Top: a slim verdict banner, the filters (mode, type, name) with the Infos button on one line, and a short wide band with the ranked files (tree). Middle, five columns separated by two movable dividers: navigation of model A | flame of A (left, mirrored), text of the selected file with its legend, flame of B (right) and the vertical scroll bar at the far right (the flames and the scroll bar are rulers of the text widget, only when the texts of A and B are identical) | navigation of model B. Bottom: a compact list of the divergence zones of the file. Summary, Zones, Types, Layers and Warnings live in a separate window (MMCComparisonInfosPresenter) opened by the Infos button (one at a time, closed with this window). All the formatting, filtering and navigation logic lives in the pure classes (MMCComparisonViewState and its helpers); this class only wires widgets. Full computation is done when the presenter is built, if the verdict is comparable. Open with #openOn:and: or build without opening with #forComparison:.
"
Class {
	#name : 'MMCComparisonPresenter',
	#superclass : 'SpPresenter',
	#traits : 'MMCTThemed + MMCTTitledPanels',
	#classTraits : 'MMCTThemed classTrait + MMCTTitledPanels classTrait',
	#instVars : [
		'comparison',
		'state',
		'isRefreshing',
		'bannerPresenter',
		'legendPresenter',
		'legendDecorators',
		'bannerDecorators',
		'fileRoots',
		'sortColumn',
		'sortAscending',
		'fileColumnKeys',
		'navigationAPresenter',
		'navigationBPresenter',
		'compactZonesPresenter',
		'infosButton',
		'infosPresenter',
		'infosWindow',
		'flameRulerA',
		'flameRulerB',
		'scrollbarRuler',
		'codePanel',
		'fileTreePresenter',
		'filterBar',
		'zoomControls'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonPresenter class >> example [
	"Open the view on a comparison between two Moose models: replace the two nils by your models, e.g. self openOn: modelA and: modelB. As written it opens the incomparable banner (no model), which computes nothing."

	<script>
	^ self openOn: nil and: nil
]

{ #category : 'instance creation' }
MMCComparisonPresenter class >> forComparison: aCoverageComparison [
	"Answer a not opened presenter on aCoverageComparison. When its verdict is comparable every common file is computed first (computeAll); an incomparable comparison only shows its banner."

	^ self on: aCoverageComparison
]

{ #category : 'instance creation' }
MMCComparisonPresenter class >> openOn: aModelA and: aModelB [
	"Compare the coverage of aModelA and aModelB (MMCCoverageComparison between:and:), open the view and answer the presenter."

	^ (self forComparison:
			   (MMCCoverageComparison between: aModelA and: aModelB))
		  open;
		  yourself
]

{ #category : 'updating' }
MMCComparisonPresenter >> applyBannerDecorators [
	"Put the banner decorators once the banner widget exists."

	MMCCodePanelPresenter
		applyDecorators: bannerDecorators
		to: bannerPresenter
]

{ #category : 'updating' }
MMCComparisonPresenter >> applyDecorators [
	"Put the text highlights (code panel) and the legend decorators on their widgets. Without a widget nothing is done: they are put when the widget is built."

	codePanel applyHighlights.
	self applyLegendDecorators
]

{ #category : 'updating' }
MMCComparisonPresenter >> applyLegendDecorators [
	"Put the legend decorators once the legend widget exists."

	MMCCodePanelPresenter
		applyDecorators: legendDecorators
		to: legendPresenter
]

{ #category : 'layout' }
MMCComparisonPresenter >> bannerHeight [
	"Height of the slim banner strip (its lines and a small padding)."

	^ MMCFontMetrics lineHeight * self bannerLineCount
	  + (MMCFontMetrics scaled: 12)
]

{ #category : 'banner' }
MMCComparisonPresenter >> bannerLineCount [
	"Lines of the banner text (at least one, at most eight)."

	^ (self bannerLines size max: 1) min: 8
]

{ #category : 'banner' }
MMCComparisonPresenter >> bannerLines [
	"Lines of the slim banner: the verdict; when the comparison is impossible also the detail lines (the reasons); a pointer to the Infos window when there are warnings."

	| header lines |
	header := state header.
	lines := OrderedCollection with: header bannerText.
	header isComparable ifFalse: [ lines addAll: header detailLines ].
	header hasWarnings ifTrue: [
			lines add: header warningLines size printString
				, ' warning(s): see Infos (Warnings tab)' ].
	^ lines
]

{ #category : 'accessing' }
MMCComparisonPresenter >> bannerPresenter [

	^ bannerPresenter
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildBanner [
	"The banner is a read-only text: its first line is highlighted (red tint) when the comparison is impossible."

	bannerPresenter := self newText.
	bannerPresenter beNotEditable.
	bannerPresenter beWrapWord
]

{ #category : 'building' }
MMCComparisonPresenter >> buildCompactZones [
	"The compact list of the divergence zones of the selected file, at the bottom of the window."

	compactZonesPresenter := self newList.
	compactZonesPresenter display: [ :row | row label ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> buildDecorators [
	"One opaque highlight per colored segment of the plan, in the code panel (the end index of the specs is already exclusive). An outline already shown (the selected entity, kept by a theme change) takes the outline color of the current theme."

	codePanel highlightSpecs: (state colorPlanFor: theme) decoratorSpecs.
	codePanel outlineIntervals isEmpty ifFalse: [
			codePanel
				outlineIntervals: codePanel outlineIntervals
				color: (MMCColorPalette outlineColorForTheme: theme) ]
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildFilesTable [
	"The ranked files as a tree (folders > files) in the reusable MMCFileTreePresenter: seven columns for the files, then the Max Depth of the layers in A and in B (aggregated on the folders), sortable by header click."

	fileRoots := #(  ).
	sortColumn := nil.
	sortAscending := true.
	fileColumnKeys := IdentityDictionary new.
	fileTreePresenter := self instantiate: MMCFileTreePresenter.
	fileTreePresenter emptyMessage: 'No file to show'.
	fileTreePresenter configureTree: [ :tree |
		#( #file 'File' #ratioA 'Ratio A' #ratioB 'Ratio B' #delta 'Delta'
		   #jaccard 'Jaccard' #divergence 'Divergence' #state 'State' #depthA
		   'Depth A' #depthB 'Depth B' ) pairsDo: [ :key :title |
				| column |
				column := self columnFor: key titled: title.
				fileColumnKeys at: column put: key.
				tree addColumn: column ].
		tree
			beResizable;
			whenBuiltDo: [ :announcement |
				self installSortingStrategiesOn: announcement widget ] ]
]

{ #category : 'building' }
MMCComparisonPresenter >> buildFilters [
	"Mode and type drop lists and the name filter (the reusable filter bar), and the Infos button, meant for one line above the files."

	filterBar := self instantiate: MMCFileFilterBarPresenter.
	filterBar useModeList
		items: #( #all #divergent #identical #excluded );
		display: [ :each | each asString capitalized ];
		help: 'Kind of files to show'.
	filterBar useTypeList
		display: [ :each | each ifNil: [ 'All types' ] ];
		help: 'Restrict the files and the zones to a type'.
	infosButton := self newButton.
	infosButton
		label: 'Infos';
		help:
			'Open the window with the summary, the zones, the types, the layers and the warnings';
		action: [ self showInfos ]
]

{ #category : 'building' }
MMCComparisonPresenter >> buildLegend [
	"The legend line: the texts of the legend entries, each highlighted in its color, then (not highlighted) the note on the flames when they are unavailable."

	| entries text |
	entries := (state colorPlanFor: theme) legendEntries.
	legendDecorators := OrderedCollection new.
	text := String new writeStream.
	entries do: [ :entry |
			| start label |
			text position > 0 ifTrue: [ text nextPutAll: '   ' ].
			start := text position + 1.
			label := entry at: #text.
			text nextPutAll: label.
			legendDecorators add: (MMCCodePanelPresenter
					 decoratorFrom: start
					 endIndex: start + label size
					 color: (entry at: #color)) ].
	self flamesNote ifNotNil: [ :note |
			text position > 0 ifTrue: [ text nextPutAll: '   ' ].
			text nextPutAll: note ].
	legendPresenter text: text contents
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildNavigations [
	"The navigation trees of model A and of model B (fed by the navigators of the view state). Both use the default context menu of the component (Inspect), plus Go to code."

	navigationAPresenter := self navigationOnSide: #A.
	navigationBPresenter := self navigationOnSide: #B
]

{ #category : 'building' }
MMCComparisonPresenter >> buildTextWidgets [
	"The read-only text of the selected file, in the reusable code panel (one source line is one visual line: the flame rectangles are aligned on the lines; line numbers and zoom come from the panel, the flames follow its relayout), the zoom controls and the legend line."

	codePanel := self instantiate: MMCCodePanelPresenter.
	codePanel wrapLines: false.
	codePanel showLineNumbers: true.
	zoomControls := self instantiate: MMCZoomControlsPresenter.
	zoomControls zoom: codePanel zoom.
	codePanel whenWidgetBuiltDo: [ self textWidgetBuilt ].
	legendPresenter := self newText.
	legendPresenter beNotEditable.
	legendPresenter whenBuiltDo: [ self applyLegendDecorators ].
	bannerPresenter whenBuiltDo: [ self applyBannerDecorators ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> clearDecorators [
	"Remove the decorations of the text (code panel) and legend widgets. Must be done before changing the text (quadratic and very slow otherwise)."

	codePanel clearHighlights.
	MMCCodePanelPresenter applyDecorators: #(  ) to: legendPresenter.
	legendDecorators := OrderedCollection new
]

{ #category : 'navigation' }
MMCComparisonPresenter >> clearEntitySelection [
	"The empty area of a flame was clicked: back to the no-selection state on both sides (navigations without callback, flames, text outline). The text, its caret and the current file are kept."

	(navigationAPresenter selectedEntity isNil and: [
		 navigationBPresenter selectedEntity isNil ]) ifTrue: [ ^ self ].
	navigationAPresenter selectEntity: nil.
	navigationBPresenter selectEntity: nil.
	self entitySelected: nil side: #A
]

{ #category : 'infos' }
MMCComparisonPresenter >> closeInfos [
	"Close the infos window opened by this presenter, if any (no other window)."

	| window |
	window := infosWindow.
	infosWindow := nil.
	infosPresenter := nil.
	(window notNil and: [ window isOpen ]) ifTrue: [ window close ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> codePanel [
	"The reusable code pane showing the text and its highlights (its #wrapLines: is false, one source line is one visual line)."

	^ codePanel
]

{ #category : 'layout' }
MMCComparisonPresenter >> codePanelLayout [
	"The one-line zoom row, the code panel with the text of the file (the flames and the scroll bar are rulers of its widget) and the legend line."

	^ SpBoxLayout newTopToBottom
		  add: (SpBoxLayout newLeftToRight
				   add: zoomControls width: zoomControls preferredWidth;
				   add: SpBoxLayout new;
				   yourself)
		  height: zoomControls preferredHeight;
		  add: codePanel;
		  add: legendPresenter height: MMCFontMetrics lineHeight * 2;
		  yourself
]

{ #category : 'initialization' }
MMCComparisonPresenter >> columnFor: aKey titled: aTitle [
	"A string column showing the text of the node for aKey, sorted with the sort key of the node (nodes without value last). The table only sorts the roots; the whole tree is sorted by sortFilesBy:ascending:. Its width is set by sizeColumn:forKey:titled:."

	| column |
	column := SpStringTableColumn new
		          title: aTitle;
		          evaluated: [ :node | node textFor: aKey ];
		          compareFunction: [ :a :b | self row: a sortsBefore: b on: aKey ];
		          yourself.
	self sizeColumn: column forKey: aKey titled: aTitle.
	^ column
]

{ #category : 'layout' }
MMCComparisonPresenter >> columnsLayout [
	"Three panels separated by two movable dividers (sliders at 0.2 and 0.8 of the width): navigation of A | code between the flames | navigation of B."

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 0.2;
		  first: (self
				   titled: 'Model A: ' , comparison labelA
				   around: navigationAPresenter);
		  second: (SpPanedLayout newLeftToRight
				   positionOfSlider: 0.75;
				   first: (self titled: 'Code' around: self codePanelLayout);
				   second: (self
						    titled: 'Model B: ' , comparison labelB
						    around: navigationBPresenter);
				   yourself);
		  yourself
]

{ #category : 'accessing' }
MMCComparisonPresenter >> compactZonesPresenter [

	^ compactZonesPresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> comparison [

	^ comparison
]

{ #category : 'initialization' }
MMCComparisonPresenter >> connectPresenters [
	"Wire the events of the filters, the table and the compact zones."

	filterBar
		onChange: [ self filterChanged ];
		onTypeChange: [ self typeChanged ].
	fileTreePresenter
		onSelect: [ :node | self fileSelectionChangedTo: node ];
		onClear: [ self fileSelectionChangedTo: nil ].
	compactZonesPresenter whenSelectionChangedDo: [ :selection |
		self zoneSelectionChangedTo: selection selectedItem ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> decorators [
	"The highlight decorators of the text of the selected file."

	^ codePanel decorators
]

{ #category : 'layout' }
MMCComparisonPresenter >> defaultLayout [
	"Slim banner, the filters on one line with the Infos button, the short wide band of the files, the five columns (navigation A | flame A + text + flame B | navigation B) and the compact list of the zones at the bottom."

	^ SpBoxLayout newTopToBottom
		  add: bannerPresenter height: self bannerHeight;
		  add: self filtersLayout height: self filtersRowHeight;
		  add: (self titled: 'Files' around: fileTreePresenter)
		  height: (MMCFontMetrics frameHeightForLines: 7);
		  add: self columnsLayout;
		  add:
			  (self titled: 'Divergence zones' around: compactZonesPresenter)
		  height:
			  (MMCFontMetrics frameHeightForLines: 5)
			  + (MMCFontMetrics scaled: 16);
		  yourself
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> emptyMessageForSide: aSide [
	"Why the navigation of aSide is empty."

	state selectedFile ifNil: [ ^ 'No file selected' ].
	^ 'Model ' , aSide asString , ' unavailable for this file'
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> enableAccordingToVerdict [
	"Filters, tables, lists and buttons are disabled when the comparison is impossible (only the banner stays)."

	| comparable |
	comparable := state header isComparable.
	{
		self modePresenter.
		self typePresenter.
		self namePresenter.
		self filesPresenter.
		infosButton.
		compactZonesPresenter.
		navigationAPresenter.
		navigationBPresenter } do: [ :each | each enabled: comparable ].
	self refreshZoneSelection
]

{ #category : 'navigation' }
MMCComparisonPresenter >> entitySelected: anEntity side: aSide [
	"The user selected anEntity in the navigation of aSide: emphasize it in the flame of that side, outline its regions of the current file in the shared text (see #outlineEntity:side:) and select its first interval (scrolled to). Nothing feeds back: the text and the trees do not notify."

	| interval |
	isRefreshing ifTrue: [ ^ self ].
	flameRulerA ifNotNil: [ :ruler |
		ruler emphasizedEntity: (aSide == #A ifTrue: [ anEntity ]) ].
	flameRulerB ifNotNil: [ :ruler |
		ruler emphasizedEntity: (aSide == #B ifTrue: [ anEntity ]) ].
	self outlineEntity: anEntity side: aSide.
	interval := state entityRegionsInfoFor: anEntity side: aSide.
	(interval notNil and: [ aSide == #A or: [ state textsAreConsistent ] ])
		ifTrue: [ self showInterval: interval ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> fileNodeNamed: aRelativeName [
	"The node of the file named aRelativeName, nil when it is not listed."

	fileRoots do: [ :each |
		(each fileNodeNamed: aRelativeName) ifNotNil: [ :node | ^ node ] ].
	^ nil
]

{ #category : 'accessing' }
MMCComparisonPresenter >> fileRoots [
	"The top level nodes (MMCComparisonFileNode) of the files tree."

	^ fileRoots
]

{ #category : 'actions' }
MMCComparisonPresenter >> fileSelectionChangedTo: aFileNodeOrNil [
	"The user selected a node of the tree (or none). A folder does not change the displayed file."

	isRefreshing ifTrue: [ ^ self ].
	aFileNodeOrNil ifNil: [
			state select: nil.
			^ self refreshFile ].
	aFileNodeOrNil isFolder ifTrue: [ ^ self ].
	state selectFileNamed: aFileNodeOrNil relativeName.
	self refreshFile
]

{ #category : 'updating' }
MMCComparisonPresenter >> fileText [
	"Text of the selected file (side A, else side B, else empty)."

	| file |
	file := state selectedFile ifNil: [ ^ '' ].
	file coverageA isReadable ifTrue: [ ^ file coverageA text ].
	file coverageB isReadable ifTrue: [ ^ file coverageB text ].
	^ ''
]

{ #category : 'accessing' }
MMCComparisonPresenter >> fileTreePresenter [

	^ fileTreePresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> filesPresenter [
	"The tree table of the files component."

	^ fileTreePresenter treePresenter
]

{ #category : 'actions' }
MMCComparisonPresenter >> filesSortedBy: aColumnSymbol direction: aDirectionSymbol [
	"A header of the tree was clicked: aDirectionSymbol is #ascending, #descending or #unsorted (default order)."

	aDirectionSymbol = #unsorted
		ifTrue: [ self resetFilesSort ]
		ifFalse: [
				self
					sortFilesBy: aColumnSymbol
					ascending: aDirectionSymbol = #ascending ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> fillBanner [
	"Show the banner lines; the first one is tinted red when the comparison is impossible."

	| lines |
	lines := self bannerLines.
	bannerPresenter text: (String cr join: lines).
	bannerDecorators := OrderedCollection new.
	state header isComparable ifTrue: [ ^ self ].
	bannerDecorators add: (MMCCodePanelPresenter
			 decoratorFrom: 1
			 endIndex: lines first size + 1
			 color: (Color red alpha: 0.45))
]

{ #category : 'updating' }
MMCComparisonPresenter >> fillFilters [
	"The type drop list is built from the type rows, with 'All types' first."

	self typePresenter items: (OrderedCollection new
			 add: nil;
			 addAll: (state typeRows collect: [ :each | each typeName ]);
			 yourself).
	self typePresenter selectIndex: 1.
	self modePresenter selectItem: state filter mode
]

{ #category : 'actions' }
MMCComparisonPresenter >> filterChanged [
	"The mode or the name filter changed: refresh the rows."

	isRefreshing ifTrue: [ ^ self ].
	state filter mode: (self modePresenter selectedItem ifNil: [ #all ]).
	state filter nameFragment: filterBar nameText trimmed.
	self refreshRows
]

{ #category : 'layout' }
MMCComparisonPresenter >> filtersLayout [
	"The filter bar (mode, type and name) and the Infos button on ONE line."

	^ SpBoxLayout newLeftToRight
		  spacing: (MMCFontMetrics scaled: 4);
		  add: filterBar;
		  add: infosButton
		  width: (MMCFontMetrics buttonWidthFor: 'Infos' minimum: 80);
		  yourself
]

{ #category : 'layout' }
MMCComparisonPresenter >> filtersRowHeight [
	"The height of the filters line: ONE text line plus a small scaled padding."

	^ MMCFontMetrics lineHeight + (MMCFontMetrics scaled: 8)
]

{ #category : 'flames' }
MMCComparisonPresenter >> flamePalette [
	"Palette on the type names of both sides of the selected file."

	| names |
	names := Set new.
	#( #A #B ) do: [ :side |
			(state coverageOfSide: side) ifNotNil: [ :coverage |
				names addAll: coverage typeNames ] ].
	^ MMCColorPalette forTypeNames: names asArray theme: theme
]

{ #category : 'flames' }
MMCComparisonPresenter >> flameRulerA [
	"The flame ruler of model A (left, mirrored), nil until the text widget is built."

	^ flameRulerA
]

{ #category : 'flames' }
MMCComparisonPresenter >> flameRulerB [
	"The flame ruler of model B (right), nil until the text widget is built."

	^ flameRulerB
]

{ #category : 'navigation' }
MMCComparisonPresenter >> flameSelected: anEntity side: aSide [
	"A frame of the flame of aSide was clicked: select its entity in the navigation of that side (without callback), emphasize it and jump to its first interval."

	anEntity ifNil: [ ^ self ].
	(aSide == #A
		 ifTrue: [ navigationAPresenter ]
		 ifFalse: [ navigationBPresenter ]) selectEntity: anEntity.
	self entitySelected: anEntity side: aSide
]

{ #category : 'flames' }
MMCComparisonPresenter >> flamesNote [
	"Short message when the file is comparable but the flames cannot be shown, nil otherwise."

	| file |
	file := state selectedFile.
	(file isNil or: [ file isComparable not ]) ifTrue: [ ^ nil ].
	state textsAreConsistent ifTrue: [ ^ nil ].
	^ ((state coverageOfSide: #A) notNil and: [
		   (state coverageOfSide: #B) notNil ])
		  ifTrue: [ 'Texts differ: flames unavailable' ]
		  ifFalse: [ 'One side unreadable: flames unavailable' ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> folderNodeNamed: aPath [
	"The folder node at aPath (a/b), nil when none."

	fileRoots do: [ :each |
			(each nodeNamed: aPath) ifNotNil: [ :node |
				node isFolder ifTrue: [ ^ node ] ] ].
	^ nil
]

{ #category : 'flames' }
MMCComparisonPresenter >> geometryOfSide: aSide palette: aPalette [
	"Layer geometry of aSide fit to the height of the text widget, colored like the layers view (type and depth, heat by depth)."

	| lineHeight bandWidth |
	lineHeight := MMCFontMetrics lineHeight.
	bandWidth := MMCFontMetrics scaled: 28.
	^ MMCFlameRuler
		  configureGeometry: (aSide == #A
				   ifTrue: [ state geometryA: lineHeight bandWidth: bandWidth ]
				   ifFalse: [ state geometryB: lineHeight bandWidth: bandWidth ])
		  fitHeight: self viewportHeight
		  palette: aPalette
]

{ #category : 'initialization' }
MMCComparisonPresenter >> goToCodeItemsFor: anEntity side: aSide [
	"The extra item of the context menu of the navigation of aSide: Go to code, enabled when anEntity has an interval in the text (see #entitySelected:side:)."

	^ { [ :item |
		  item
			  name: 'Go to code';
			  enabled: (anEntity notNil and: [
						   (state entityRegionsInfoFor: anEntity side: aSide) notNil ]);
			  action: [ self entitySelected: anEntity side: aSide ] ] }
]

{ #category : 'flames' }
MMCComparisonPresenter >> heatColorForDepth: aDepth [
	"From yellow (depth 1) to red (depth 6 and more), like the layers view."

	^ MMCFlameRuler heatColorForDepth: aDepth
]

{ #category : 'accessing' }
MMCComparisonPresenter >> infosButton [

	^ infosButton
]

{ #category : 'infos' }
MMCComparisonPresenter >> infosPresenter [
	"The presenter of the infos window, created on first use WITHOUT opening any window."

	^ infosPresenter ifNil: [
		  infosPresenter := MMCComparisonInfosPresenter on: state ]
]

{ #category : 'infos' }
MMCComparisonPresenter >> infosWindow [
	"The open infos window (window presenter), nil when none."

	^ infosWindow
]

{ #category : 'layout' }
MMCComparisonPresenter >> initialExtent [
	"Base size of the window (wide: five columns), grown with the font height within the screen."

	^ MMCFontMetrics scaledExtent: 1500 @ 900
]

{ #category : 'initialization' }
MMCComparisonPresenter >> initializePresenters [
	"Build the widgets once, then fill them from the view state."

	legendDecorators := OrderedCollection new.
	bannerDecorators := OrderedCollection new.
	self buildBanner.
	self buildFilters.
	self buildFilesTable.
	self buildNavigations.
	self buildTextWidgets.
	self buildCompactZones.
	self fillBanner.
	self fillFilters.
	self refreshRows.
	self selectFirstFile.
	self enableAccordingToVerdict
]

{ #category : 'initialization' }
MMCComparisonPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter initialExtent: self initialExtent.
	"The Morphic adapter expands the whole tree when the widget is built, and FastTable keeps the selection by row index: select the first ranked file again once built."
	aWindowPresenter whenOpenedDo: [ self selectFirstFile ].
	"Closing the comparison closes its own infos window, and only that one."
	aWindowPresenter whenClosedDo: [ self closeInfos ]
]

{ #category : 'flames' }
MMCComparisonPresenter >> installRulers [
	"Put on the widget of the text the flame of A (left, mirrored), the flame of B (right) and the scroll bar at the far right, and make the flames follow the cursor (see MMCFlameRulerInstaller). The rulers exist whatever the file; they draw nothing without geometry (see #refreshFlames). A click on the empty area of a flame clears the selection of both sides."

	| widget |
	widget := self textWidget.
	widget ifNil: [ ^ self ].
	flameRulerA := MMCComparisonFlameRulerA new.
	flameRulerA onSelect: [ :entity |
		self flameSelected: entity side: #A ].
	flameRulerA onBackgroundClicked: [ self clearEntitySelection ].
	flameRulerB := MMCFlameRuler new.
	flameRulerB onSelect: [ :entity |
		self flameSelected: entity side: #B ].
	flameRulerB onBackgroundClicked: [ self clearEntitySelection ].
	scrollbarRuler := MMCScrollbarRuler new.
	MMCFlameRulerInstaller
		installOn: widget
		left: flameRulerA
		right: flameRulerB
		scrollbar: scrollbarRuler.
	self refreshFlames
]

{ #category : 'initialization' }
MMCComparisonPresenter >> installSortingStrategiesOn: aTableMorph [
	"The table only sorts the roots of a tree: a header click is turned into a sort of the whole tree (filesSortedBy:direction:)."

	aTableMorph columns do: [ :each |
			fileColumnKeys at: each model ifPresent: [ :key |
					each sortingStrategy: ((MMCComparisonColumnSortingStrategy
							  column: each
							  sortFunction: each sortFunction)
							 onSort: [ :direction |
								 self filesSortedBy: key direction: direction ];
							 yourself) ] ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> legendDecorators [

	^ legendDecorators
]

{ #category : 'accessing' }
MMCComparisonPresenter >> legendPresenter [

	^ legendPresenter
]

{ #category : 'layout' }
MMCComparisonPresenter >> metricColumnWidthTitled: aTitle [
	"A narrow width for a metric column: the widest of its header (with the sort arrow) and of its longest content (a signed percentage in points), plus the cell padding. Computed from the UI font so it follows the display scale."

	| content header |
	content := (#( '+100.0 pt' '-100.0 pt' '100.0 %' '1000' ) collect: [ :each | MMCFontMetrics textWidth: each ]) max.
	header := (MMCFontMetrics textWidth: aTitle) + (MMCFontMetrics scaled: 24).
	^ (content max: header) + (MMCFontMetrics scaled: 12)
]

{ #category : 'accessing' }
MMCComparisonPresenter >> modePresenter [

	^ filterBar modePresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> namePresenter [

	^ filterBar namePresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> navigationAPresenter [

	^ navigationAPresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> navigationBPresenter [

	^ navigationBPresenter
]

{ #category : 'initialization' }
MMCComparisonPresenter >> navigationOnSide: aSide [
	"Answer a new navigation tree for aSide."

	^ (self instantiate: MMCModelNavigationPresenter)
		  emptyMessage: 'No file selected';
		  onSelect: [ :entity | self entitySelected: entity side: aSide ];
		  extraMenuItemsBlock: [ :entity |
			  self goToCodeItemsFor: entity side: aSide ];
		  yourself
]

{ #category : 'navigation' }
MMCComparisonPresenter >> outlineEntity: anEntity side: aSide [
	"Outline in the code panel all the regions of anEntity in the current file for aSide (the text is shared: a selection on side B outlines the regions of B). Cleared when there is no entity, no region, or the text shown is not the one of that side (side B with texts that differ). The color is the outline color of the theme."

	| intervals |
	intervals := (anEntity notNil and: [
		              aSide == #A or: [ state textsAreConsistent ] ])
		             ifTrue: [
		             state entityIntervalsFor: anEntity side: aSide ]
		             ifFalse: [ #(  ) ].
	intervals isEmpty ifTrue: [ ^ codePanel clearOutline ].
	codePanel
		outlineIntervals: intervals
		color: (MMCColorPalette outlineColorForTheme: theme)
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> refreshFile [
	"Show the selected file: clear the decorations BEFORE changing the text (quadratic otherwise) and the outline of the previous selection (the navigations are rebuilt with no selection), then the text, the highlights, the legend, the zones, the navigations of the two models and the flames; the infos window, when open, follows."

	self clearDecorators.
	codePanel clearOutline.
	codePanel text: self fileText.
	codePanel selectionInterval: (1 to: 0).
	self buildDecorators.
	self buildLegend.
	self applyDecorators.
	self refreshZones.
	self refreshNavigations.
	self refreshFlames.
	self refreshInfos
]

{ #category : 'flames' }
MMCComparisonPresenter >> refreshFlames [
	"Give the flames the geometry of the selected file on each side, only when the texts of A and B are identical (else no flame: see #flamesNote). Same palette for both sides (built on the types of both) so that a type has the same color on A and on B."

	| consistent palette |
	flameRulerA ifNil: [ ^ self ].
	consistent := state textsAreConsistent.
	consistent ifFalse: [
			flameRulerA geometry: nil.
			flameRulerB geometry: nil.
			^ self ].
	palette := self flamePalette.
	flameRulerA geometry: (self geometryOfSide: #A palette: palette).
	flameRulerB geometry: (self geometryOfSide: #B palette: palette)
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> refreshHighlights [
	"Rebuild the highlights and the flame colors of the current file (after a theme change); the text is not changed."

	self clearDecorators.
	self buildDecorators.
	self buildLegend.
	self applyDecorators.
	self refreshFlames
]

{ #category : 'infos' }
MMCComparisonPresenter >> refreshInfos [
	"The selected file changed: the infos (zones) follow, when the presenter exists."

	infosPresenter ifNotNil: [ :each | each refresh ]
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> refreshNavigations [
	"Feed the two navigation trees with the navigators of the selected file (the empty message tells why a tree is empty)."

	{
		(navigationAPresenter -> #A).
		(navigationBPresenter -> #B) } do: [ :each |
			each key emptyMessage: (self emptyMessageForSide: each value).
			each key navigator: (state navigatorFor: each value) ].
	flameRulerA ifNotNil: [ :ruler | ruler emphasizedEntity: nil ].
	flameRulerB ifNotNil: [ :ruler | ruler emphasizedEntity: nil ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> refreshRows [
	"Rebuild the tree of the ranked files from the filter (the sort chosen on the columns is kept), all folders expanded, keeping the selected file when it is still listed, then refresh the file view."

	| previous node |
	previous := state selectedFile ifNotNil: [ :file | file relativeName ].
	fileRoots := MMCComparisonFileNode
		             rootsFrom: state rows
		             sortedBy: sortColumn
		             ascending: sortAscending.
	isRefreshing := true.
	[
		node := previous ifNotNil: [ self fileNodeNamed: previous ].
		(previous notNil and: [ node isNil ]) ifTrue: [ state select: nil ].
		fileTreePresenter roots: fileRoots selecting: node ] ensure: [
		isRefreshing := false ].
	self refreshFile
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> refreshZoneSelection [
	"Select the current zone of the navigator in the compact list (nothing when none) and, when there is one, its interval in the text."

	| index |
	index := state zoneIndexOfCurrent.
	isRefreshing := true.
	[
		index = 0
			ifTrue: [ compactZonesPresenter unselectAll ]
			ifFalse: [ compactZonesPresenter selectIndex: index ] ] ensure: [
		isRefreshing := false ].
	state selectionInterval ifNotNil: [ :interval |
		self showInterval: interval ]
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> refreshZones [
	"List the zones of the navigator (those of the selected type, when one is set) in the compact list, and select the current one."

	isRefreshing := true.
	[ compactZonesPresenter items: state zoneRows ] ensure: [
		isRefreshing := false ].
	self refreshZoneSelection
]

{ #category : 'actions' }
MMCComparisonPresenter >> resetFilesSort [
	"Back to the default order: folders first by name, then the files in their ranking order."

	sortColumn := nil.
	sortAscending := true.
	self refreshRows
]

{ #category : 'actions' }
MMCComparisonPresenter >> row: aRow sortsBefore: anotherRow on: aKey [
	"Compare two rows on the sort key aKey; rows without value are last."

	| a b |
	a := aRow sortKeyFor: aKey.
	b := anotherRow sortKeyFor: aKey.
	a ifNil: [ ^ false ].
	b ifNil: [ ^ true ].
	^ a <= b
]

{ #category : 'updating' }
MMCComparisonPresenter >> selectFirstFile [
	"Select the first ranked file (nothing when there is none)."

	state rows ifEmpty: [ ^ self ].
	isRefreshing := true.
	[
		| first |
		first := state rows first.
		state select: first.
		(self fileNodeNamed: first relativeName) ifNotNil: [ :node |
				fileTreePresenter selectNode: node.
				fileTreePresenter realign ] ] ensure: [ isRefreshing := false ].
	self refreshFile
]

{ #category : 'accessing' }
MMCComparisonPresenter >> selectNode: aFileNode [
	"Select aFileNode in the tree as the user would (a file shows its coverage; a folder changes nothing else)."

	fileTreePresenter userSelect: aFileNode
]

{ #category : 'accessing' }
MMCComparisonPresenter >> selectedFileNode [
	"The selected node when it is a file, nil otherwise."

	^ self selectedNode ifNotNil: [ :node |
			  node isFile
				  ifTrue: [ node ]
				  ifFalse: [ nil ] ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> selectedNode [
	"The selected node of the tree (file or folder), nil when none."

	^ fileTreePresenter selectedNode
]

{ #category : 'theme' }
MMCComparisonPresenter >> setModelBeforeInitialization: aCoverageComparison [
	"Keep the comparison, compute every common file when it is comparable, and build the pure view state."

	comparison := aCoverageComparison.
	aCoverageComparison isComparable ifTrue: [
		aCoverageComparison computeAll ].
	state := MMCComparisonViewState on: aCoverageComparison.
	self initializeTheme.
	isRefreshing := false
]

{ #category : 'infos' }
MMCComparisonPresenter >> showInfos [
	"Open the infos window, or reuse it when it is already open. Answer the window presenter."

	(infosWindow notNil and: [ infosWindow isOpen ]) ifTrue: [
		^ infosWindow ].
	infosWindow := self infosPresenter asWindow.
	infosWindow
		title: 'Comparison infos';
		initialExtent: (MMCFontMetrics scaledExtent: 900 @ 600);
		whenClosedDo: [
				infosWindow := nil.
				infosPresenter := nil ].
	infosWindow open.
	^ infosWindow
]

{ #category : 'text' }
MMCComparisonPresenter >> showInterval: anInterval [
	"Select anInterval (inclusive characters) in the shared text and scroll to it (see MMCCodePanelPresenter>>showInterval:)."

	codePanel showInterval: anInterval
]

{ #category : 'layout' }
MMCComparisonPresenter >> sizeColumn: aColumn forKey: aKey titled: aTitle [
	"The File column (tree and names) stays expandable and takes the remaining space; State has a medium fixed width and every metric column a narrow fixed one."

	aKey = #file ifTrue: [ ^ aColumn beExpandable ].
	aColumn
		width: (aKey = #state
				 ifTrue: [ self stateColumnWidth ]
				 ifFalse: [ self metricColumnWidthTitled: aTitle ]);
		beNotExpandable
]

{ #category : 'actions' }
MMCComparisonPresenter >> sortFilesBy: aColumnSymbol ascending: aBoolean [
	"Sort the tree of the files on aColumnSymbol (#file #ratioA ... #depthA #depthB), inside each folder. Nil keys are last in both directions."

	sortColumn := aColumnSymbol.
	sortAscending := aBoolean.
	self refreshRows
]

{ #category : 'accessing' }
MMCComparisonPresenter >> state [
	"The pure view state (MMCComparisonViewState)."

	^ state
]

{ #category : 'layout' }
MMCComparisonPresenter >> stateColumnWidth [
	"A medium width for the State column, fitting its longest words."

	^ (#( 'State' 'comparable' 'unreadable A' 'unreadable B' 'textsDiffer' ) collect: [ :each | MMCFontMetrics textWidth: each ]) max
	  + (MMCFontMetrics scaled: 24) + (MMCFontMetrics scaled: 12)
]

{ #category : 'accessing' }
MMCComparisonPresenter >> textPresenter [
	"The inner SpTextPresenter of the code panel (read-only text; its widget takes the rulers)."

	^ codePanel textPresenter
]

{ #category : 'text' }
MMCComparisonPresenter >> textWidget [
	"The Rubric widget of the text, nil while it is not built."

	^ codePanel textWidget
]

{ #category : 'theme' }
MMCComparisonPresenter >> textWidgetBuilt [
	"The text widget exists (the code panel then puts the highlights): when the theme is not forced take the one of its background and rebuild the highlights and the legend, then put the legend decorations and the flames and the scroll bar."

	self detectThemeFromTextWidget ifTrue: [
			self buildDecorators.
			self buildLegend ].
	self applyLegendDecorators.
	self installRulers
]

{ #category : 'theme' }
MMCComparisonPresenter >> themeChanged [
	"The theme changed (see #applyTheme:): rebuild the highlights and the flame colors."

	self refreshHighlights
]

{ #category : 'actions' }
MMCComparisonPresenter >> typeChanged [
	"The type changed: restrict the files and the navigated zones to it (nil = all types)."

	isRefreshing ifTrue: [ ^ self ].
	state typeName: self typePresenter selectedItem.
	self refreshRows
]

{ #category : 'accessing' }
MMCComparisonPresenter >> typePresenter [

	^ filterBar typePresenter
]

{ #category : 'flames' }
MMCComparisonPresenter >> viewportHeight [
	"Height of the text widget once displayed, else a default."

	| widget |
	widget := self textWidget.
	^ (widget notNil and: [ widget height > 50 ])
		  ifTrue: [ widget height ]
		  ifFalse: [ 600 ]
]

{ #category : 'initialization' }
MMCComparisonPresenter >> windowTitle [
	"Coverage comparison: <A> vs <B>."

	^ 'Coverage comparison: ' , comparison labelA , ' vs '
	  , comparison labelB
]

{ #category : 'refreshing' }
MMCComparisonPresenter >> zoneSelectionChangedTo: aZoneRowOrNil [
	"The user clicked a zone of the compact list: select it in the navigator and its interval in the text."

	(isRefreshing or: [ aZoneRowOrNil isNil ]) ifTrue: [ ^ self ].
	(state selectZoneAt: aZoneRowOrNil index) ifNotNil: [ :interval |
		self showInterval: interval ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> zoomControls [
	"The zoom controls of the code panel (one zoom for the text and both flames)."

	^ zoomControls
]
