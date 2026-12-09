"
Thin Spec2 view of a coverage comparison (MMCCoverageComparison): a banner on top (verdict, figures), on the left the filters and the ranked files, in the center the text of the selected file with the four-color highlight and the zone navigation, on the right a notebook (Zones, Types, Layers, Warnings). All the formatting, filtering and navigation logic lives in the pure classes (MMCComparisonViewState and its helpers); this class only wires widgets. Full computation is done when the presenter is built, if the verdict is comparable. Open with #openOn:and: or build without opening with #forComparison:.
"
Class {
	#name : 'MMCComparisonPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'comparison',
		'state',
		'theme',
		'themeIsForced',
		'decorators',
		'isRefreshing',
		'bannerPresenter',
		'modePresenter',
		'typePresenter',
		'namePresenter',
		'filesPresenter',
		'previousButton',
		'nextButton',
		'positionPresenter',
		'textPresenter',
		'legendPresenter',
		'notebookPresenter',
		'zonesPresenter',
		'typesPresenter',
		'layersPresenter',
		'warningsPresenter',
		'legendDecorators',
		'bannerDecorators',
		'fileRoots',
		'sortColumn',
		'sortAscending',
		'fileColumnKeys'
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

	bannerPresenter hasAdapter ifFalse: [ ^ self ].
	bannerDecorators do: [ :each |
		bannerPresenter addTextSegmentDecoration: each ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> applyDecorators [
	"Put the text and legend decorators on their widgets. Without a widget nothing is done: they are put when the widget is built."

	textPresenter hasAdapter ifTrue: [
		decorators do: [ :each |
			textPresenter addTextSegmentDecoration: each ] ].
	self applyLegendDecorators
]

{ #category : 'updating' }
MMCComparisonPresenter >> applyLegendDecorators [
	"Put the legend decorators once the legend widget exists."

	legendPresenter hasAdapter ifFalse: [ ^ self ].
	legendPresenter removeAllTextSegmentDecorations.
	legendDecorators do: [ :each |
		legendPresenter addTextSegmentDecoration: each ]
]

{ #category : 'theme' }
MMCComparisonPresenter >> applyTheme: aSymbol [
	"Use the theme aSymbol (#dark or #light) and rebuild the highlights. Raise an Error, changing nothing, on an unknown theme."

	self validateTheme: aSymbol.
	themeIsForced := true.
	aSymbol = theme ifTrue: [ ^ self ].
	theme := aSymbol.
	self refreshHighlights
]

{ #category : 'initialization' }
MMCComparisonPresenter >> bannerLineCount [
	"Lines of the banner text (at least two, at most eight)."

	^ (self bannerLines size max: 2) min: 8
]

{ #category : 'updating' }
MMCComparisonPresenter >> bannerLines [
	"Lines of the banner: verdict, detail lines, and a pointer to the warnings when there are some."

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

{ #category : 'updating' }
MMCComparisonPresenter >> buildDecorators [
	"One opaque highlight per colored segment of the plan (the end index of the specs is already exclusive)."

	decorators := (state colorPlanFor: theme) decoratorSpecs collect: [
			              :spec |
			              SpTextPresenterDecorator forHighlight
				              highlightColor: (spec at: #color);
				              interval:
					              ((spec at: #firstIndex) to: (spec at: #endIndex));
				              yourself ]
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildFilesTable [
	"The ranked files as a tree (folders > files): seven columns for the files, then the Max Depth of the layers in A and in B (aggregated on the folders), sortable by header click."

	fileRoots := #(  ).
	sortColumn := nil.
	sortAscending := true.
	fileColumnKeys := IdentityDictionary new.
	filesPresenter := self instantiate: SpTreeTablePresenter.
	#( #file 'File' #ratioA 'Ratio A' #ratioB 'Ratio B' #delta 'Delta'
	   #jaccard 'Jaccard' #divergence 'Divergence' #state 'State' #depthA
	   'Depth A' #depthB 'Depth B' ) pairsDo: [ :key :title |
			| column |
			column := self columnFor: key titled: title.
			fileColumnKeys at: column put: key.
			filesPresenter addColumn: column ].
	filesPresenter
		children: [ :node | node children ];
		beResizable;
		whenBuiltDo: [ :announcement |
			self installSortingStrategiesOn: announcement widget ]
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildFilters [
	"Mode and type drop lists and the name filter."

	modePresenter := self newDropList.
	modePresenter
		items: #( #all #divergent #identical #excluded );
		display: [ :each | each asString capitalized ];
		help: 'Kind of files to show'.
	typePresenter := self newDropList.
	typePresenter
		display: [ :each | each ifNil: [ 'All types' ] ];
		help: 'Restrict the files and the zones to a type'.
	namePresenter := self newTextInput.
	namePresenter placeholder: 'Filter files'
]

{ #category : 'updating' }
MMCComparisonPresenter >> buildLegend [
	"The legend line: the texts of the legend entries, each highlighted in its color."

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
			legendDecorators add: (SpTextPresenterDecorator forHighlight
					 highlightColor: (entry at: #color);
					 interval: (start to: start + label size);
					 yourself) ].
	legendPresenter text: text contents
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildNavigation [
	"Previous / Next buttons and the position label."

	previousButton := self newButton.
	previousButton
		label: 'Previous';
		help: 'Previous zone';
		action: [ self goPrevious ].
	nextButton := self newButton.
	nextButton
		label: 'Next';
		help: 'Next zone';
		action: [ self goNext ].
	positionPresenter := self newLabel
]

{ #category : 'initialization' }
MMCComparisonPresenter >> buildNotebook [
	"Right panel: Zones, Types, Layers and Warnings."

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

{ #category : 'initialization' }
MMCComparisonPresenter >> buildTextWidgets [
	"The read-only text of the selected file, and the legend line."

	textPresenter := self newText.
	textPresenter beNotEditable.
	textPresenter whenBuiltDo: [ self textWidgetBuilt ].
	legendPresenter := self newText.
	legendPresenter beNotEditable.
	legendPresenter whenBuiltDo: [ self applyLegendDecorators ].
	bannerPresenter whenBuiltDo: [ self applyBannerDecorators ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> clearDecorators [
	"Remove the decorations of the text and legend widgets. Must be done before changing the text (quadratic and very slow otherwise)."

	textPresenter hasAdapter ifTrue: [
		textPresenter removeAllTextSegmentDecorations ].
	legendPresenter hasAdapter ifTrue: [
		legendPresenter removeAllTextSegmentDecorations ].
	decorators := OrderedCollection new.
	legendDecorators := OrderedCollection new
]

{ #category : 'initialization' }
MMCComparisonPresenter >> columnFor: aKey titled: aTitle [
	"A string column showing the text of the node for aKey, sorted with the sort key of the node (nodes without value last). The table only sorts the roots; the whole tree is sorted by sortFilesBy:ascending:."

	^ SpStringTableColumn new
		  title: aTitle;
		  evaluated: [ :node | node textFor: aKey ];
		  compareFunction: [ :a :b | self row: a sortsBefore: b on: aKey ];
		  yourself
]

{ #category : 'accessing' }
MMCComparisonPresenter >> comparison [

	^ comparison
]

{ #category : 'initialization' }
MMCComparisonPresenter >> connectPresenters [
	"Wire the events of the filters, the table, the buttons and the zones."

	modePresenter whenSelectedItemChangedDo: [ :mode |
		self filterChanged ].
	typePresenter whenSelectedItemChangedDo: [ :type | self typeChanged ].
	namePresenter whenTextChangedDo: [ :text | self filterChanged ].
	filesPresenter whenSelectionChangedDo: [ :selection |
		self fileSelectionChangedTo: selection selectedItem ].
	zonesPresenter whenSelectionChangedDo: [ :selection |
		self zoneSelectionChangedTo: selection selectedItem ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> decorators [
	"The highlight decorators of the text of the selected file."

	^ decorators
]

{ #category : 'initialization' }
MMCComparisonPresenter >> defaultLayout [
	"Banner on top (fixed height); below, three panels separated by two movable dividers: filters and files, text with navigation, and the notebook."

	^ SpBoxLayout newTopToBottom
		  add: (self titled: 'Comparison' around: bannerPresenter)
		  height: (MMCFontMetrics frameHeightForLines: self bannerLineCount);
		  add: (SpPanedLayout newLeftToRight
				   positionOfSlider: 0.3;
				   first: self filesColumnLayout;
				   second: (SpPanedLayout newLeftToRight
						    positionOfSlider: 0.62;
						    first: self textColumnLayout;
						    second: (self titled: 'Details' around: notebookPresenter);
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'updating' }
MMCComparisonPresenter >> detectedThemeFor: aBackgroundColor [
	"Answer #dark or #light for aBackgroundColor; when it is unusable use the background of the current Pharo theme, else keep the current theme."

	| color |
	color := aBackgroundColor.
	(color isNil or: [ color alpha = 0 ]) ifTrue: [
			color := [ Smalltalk ui theme backgroundColor ]
				         on: Error
				         do: [ nil ] ].
	(color isNil or: [ color alpha = 0 ]) ifTrue: [ ^ theme ].
	^ MMCColorPalette themeForBackground: color
]

{ #category : 'updating' }
MMCComparisonPresenter >> enableAccordingToVerdict [
	"Filters, tables and buttons are disabled when the comparison is impossible."

	| comparable |
	comparable := state header isComparable.
	{
		modePresenter.
		typePresenter.
		namePresenter.
		filesPresenter.
		previousButton.
		nextButton.
		zonesPresenter.
		typesPresenter.
		layersPresenter } do: [ :each | each enabled: comparable ].
	self refreshNavigation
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

{ #category : 'initialization' }
MMCComparisonPresenter >> filesColumnLayout [
	"Filters above the ranked files."

	^ SpBoxLayout newTopToBottom
		  add: (SpBoxLayout newLeftToRight
				   add: modePresenter;
				   add: typePresenter;
				   yourself)
		  height: MMCFontMetrics lineHeight * 2;
		  add: namePresenter height: MMCFontMetrics lineHeight * 2;
		  add: (self titled: 'Files' around: filesPresenter);
		  yourself
]

{ #category : 'accessing' }
MMCComparisonPresenter >> filesPresenter [

	^ filesPresenter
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
	bannerDecorators add: (SpTextPresenterDecorator forHighlight
			 highlightColor: (Color red alpha: 0.45);
			 interval: (1 to: lines first size + 1);
			 yourself)
]

{ #category : 'updating' }
MMCComparisonPresenter >> fillFilters [
	"The type drop list is built from the type rows, with 'All types' first."

	typePresenter items: (OrderedCollection new
			 add: nil;
			 addAll: (state typeRows collect: [ :each | each typeName ]);
			 yourself).
	typePresenter selectIndex: 1.
	modePresenter selectItem: state filter mode
]

{ #category : 'updating' }
MMCComparisonPresenter >> fillNotebook [
	"Types, layers and warnings do not depend on the selected file."

	typesPresenter items: state typeRows.
	layersPresenter items: state layerRows.
	warningsPresenter items: state header warningLines
]

{ #category : 'actions' }
MMCComparisonPresenter >> filterChanged [
	"The mode or the name filter changed: refresh the rows."

	isRefreshing ifTrue: [ ^ self ].
	state filter mode: (modePresenter selectedItem ifNil: [ #all ]).
	state filter nameFragment: namePresenter text asString trimmed.
	self refreshRows
]

{ #category : 'accessing' }
MMCComparisonPresenter >> folderNodeNamed: aPath [
	"The folder node at aPath (a/b), nil when none."

	fileRoots do: [ :each |
			(each nodeNamed: aPath) ifNotNil: [ :node |
				node isFolder ifTrue: [ ^ node ] ] ].
	^ nil
]

{ #category : 'actions' }
MMCComparisonPresenter >> goNext [
	"Select the next zone (stays on the last one)."

	state navigator next.
	self refreshNavigation
]

{ #category : 'actions' }
MMCComparisonPresenter >> goPrevious [
	"Select the previous zone (stays on the first one)."

	state navigator previous.
	self refreshNavigation
]

{ #category : 'initialization' }
MMCComparisonPresenter >> initialExtent [
	"Base size of the window, grown with the font height within the screen."

	^ MMCFontMetrics scaledExtent: 1300 @ 760
]

{ #category : 'initialization' }
MMCComparisonPresenter >> initializePresenters [
	"Build the widgets once, then fill them from the view state."

	decorators := OrderedCollection new.
	legendDecorators := OrderedCollection new.
	bannerDecorators := OrderedCollection new.
	self buildBanner.
	self buildFilters.
	self buildFilesTable.
	self buildNavigation.
	self buildTextWidgets.
	self buildNotebook.
	self fillBanner.
	self fillFilters.
	self refreshRows.
	self selectFirstFile.
	self fillNotebook.
	self enableAccordingToVerdict
]

{ #category : 'initialization' }
MMCComparisonPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter initialExtent: self initialExtent.
	"The Morphic adapter expands the whole tree when the widget is built, and FastTable keeps the selection by row index: select the first ranked file again once built."
	aWindowPresenter whenOpenedDo: [ self selectFirstFile ]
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
MMCComparisonPresenter >> layersPresenter [

	^ layersPresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> legendDecorators [

	^ legendDecorators
]

{ #category : 'accessing' }
MMCComparisonPresenter >> legendPresenter [

	^ legendPresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> modePresenter [

	^ modePresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> namePresenter [

	^ namePresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> nextButton [

	^ nextButton
]

{ #category : 'accessing' }
MMCComparisonPresenter >> notebookPresenter [

	^ notebookPresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> positionPresenter [

	^ positionPresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> previousButton [

	^ previousButton
]

{ #category : 'updating' }
MMCComparisonPresenter >> refreshFile [
	"Show the selected file: clear the decorations BEFORE changing the text (quadratic otherwise), then the text, the highlights, the legend, the zones and the navigation."

	self clearDecorators.
	textPresenter text: self fileText.
	textPresenter selectionInterval: (1 to: 0).
	self buildDecorators.
	self buildLegend.
	self applyDecorators.
	self refreshZones.
	self refreshNavigation
]

{ #category : 'updating' }
MMCComparisonPresenter >> refreshHighlights [
	"Rebuild the highlights of the current file (after a theme change); the text is not changed."

	self clearDecorators.
	self buildDecorators.
	self buildLegend.
	self applyDecorators
]

{ #category : 'updating' }
MMCComparisonPresenter >> refreshNavigation [
	"Buttons, position label, selected zone in the list and in the text."

	| navigator |
	navigator := state navigator.
	previousButton enabled: navigator canGoPrevious.
	nextButton enabled: navigator canGoNext.
	positionPresenter label: navigator positionText.
	isRefreshing := true.
	[
		navigator currentZone
			ifNil: [ zonesPresenter unselectAll ]
			ifNotNil: [ :zone | zonesPresenter selectItem: zone ] ] ensure: [
		isRefreshing := false ].
	navigator selectionInterval ifNotNil: [ :interval |
		textPresenter selectionInterval: interval ]
]

{ #category : 'updating' }
MMCComparisonPresenter >> refreshRows [
	"Rebuild the tree of the ranked files from the filter (the sort chosen on the columns is kept), all folders expanded, keeping the selected file when it is still listed, then refresh the file view."

	| previous |
	previous := state selectedFile ifNotNil: [ :file | file relativeName ].
	fileRoots := MMCComparisonFileNode
		             rootsFrom: state rows
		             sortedBy: sortColumn
		             ascending: sortAscending.
	isRefreshing := true.
	[
		filesPresenter roots: fileRoots.
		filesPresenter expandAll.
		previous ifNil: [ filesPresenter unselectAll ] ifNotNil: [
				(self fileNodeNamed: previous)
					ifNotNil: [ :node | filesPresenter selectItem: node ]
					ifNil: [
							state select: nil.
							filesPresenter unselectAll ] ] ] ensure: [
		isRefreshing := false ].
	self refreshFile
]

{ #category : 'updating' }
MMCComparisonPresenter >> refreshZones [
	"List the zones of the navigator (those of the selected type, when one is set)."

	isRefreshing := true.
	[ zonesPresenter items: state navigator zones ] ensure: [
		isRefreshing := false ]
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
			filesPresenter selectItem: node ] ] ensure: [
		isRefreshing := false ].
	self refreshFile
]

{ #category : 'accessing' }
MMCComparisonPresenter >> selectNode: aFileNode [
	"Select aFileNode in the tree as the user would (a file shows its coverage; a folder changes nothing else)."

	filesPresenter selectItem: aFileNode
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

	^ filesPresenter selectedItem
]

{ #category : 'theme' }
MMCComparisonPresenter >> setInitialTheme: aSymbol [
	"Force the theme (nil keeps the detected one). Raise an Error on an unknown theme."

	aSymbol ifNotNil: [ self validateTheme: aSymbol ].
	aSymbol ifNotNil: [ theme := aSymbol ].
	themeIsForced := aSymbol notNil
]

{ #category : 'initialization' }
MMCComparisonPresenter >> setModelBeforeInitialization: aCoverageComparison [
	"Keep the comparison, compute every common file when it is comparable, and build the pure view state."

	comparison := aCoverageComparison.
	aCoverageComparison isComparable ifTrue: [
		aCoverageComparison computeAll ].
	state := MMCComparisonViewState on: aCoverageComparison.
	theme := #dark.
	themeIsForced := false.
	isRefreshing := false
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

{ #category : 'initialization' }
MMCComparisonPresenter >> textColumnLayout [
	"Toolbar, text of the file and legend line."

	^ SpBoxLayout newTopToBottom
		  add: (SpBoxLayout newLeftToRight
				   add: previousButton
				   width: (MMCFontMetrics buttonWidthFor: 'Previous' minimum: 80);
				   add: nextButton
				   width: (MMCFontMetrics buttonWidthFor: 'Next' minimum: 80);
				   add: positionPresenter;
				   yourself)
		  height: MMCFontMetrics lineHeight * 2;
		  add: (self titled: 'Source text' around: textPresenter);
		  add: legendPresenter height: MMCFontMetrics lineHeight * 2;
		  yourself
]

{ #category : 'accessing' }
MMCComparisonPresenter >> textPresenter [

	^ textPresenter
]

{ #category : 'updating' }
MMCComparisonPresenter >> textWidgetBuilt [
	"The text widget exists: when the theme is not forced take the one of its background, then put the decorations."

	themeIsForced ifFalse: [
			| detected |
			detected := self detectedThemeFor: self widgetBackgroundColor.
			detected = theme ifFalse: [
					theme := detected.
					self buildDecorators.
					self buildLegend ] ].
	self applyDecorators
]

{ #category : 'theme' }
MMCComparisonPresenter >> theme [
	"Answer #dark or #light."

	^ theme
]

{ #category : 'initialization' }
MMCComparisonPresenter >> titled: aTitle around: aPresenter [
	"Answer a frame showing aPresenter under the label aTitle."

	^ SpFrameLayout new
		  label: aTitle;
		  child: aPresenter;
		  yourself
]

{ #category : 'actions' }
MMCComparisonPresenter >> typeChanged [
	"The type changed: restrict the files and the navigated zones to it (nil = all types)."

	isRefreshing ifTrue: [ ^ self ].
	state typeName: typePresenter selectedItem.
	self refreshRows
]

{ #category : 'accessing' }
MMCComparisonPresenter >> typePresenter [

	^ typePresenter
]

{ #category : 'accessing' }
MMCComparisonPresenter >> typesPresenter [

	^ typesPresenter
]

{ #category : 'theme' }
MMCComparisonPresenter >> validateTheme: aSymbol [

	(#( #dark #light ) includes: aSymbol) ifFalse: [
		self error: 'Unknown theme ' , aSymbol printString ]
]

{ #category : 'accessing' }
MMCComparisonPresenter >> warningsPresenter [

	^ warningsPresenter
]

{ #category : 'updating' }
MMCComparisonPresenter >> widgetBackgroundColor [
	"Background color of the text widget, nil when there is no widget."

	^ [ textPresenter adapter widget color ]
		  on: Error
		  do: [ nil ]
]

{ #category : 'initialization' }
MMCComparisonPresenter >> windowTitle [
	"Coverage comparison: <A> vs <B>."

	^ 'Coverage comparison: ' , comparison labelA , ' vs '
	  , comparison labelB
]

{ #category : 'actions' }
MMCComparisonPresenter >> zoneSelectionChangedTo: aZoneOrNil [
	"The user clicked a zone: select it in the navigator and in the text."

	(isRefreshing or: [ aZoneOrNil isNil ]) ifTrue: [ ^ self ].
	state navigator selectZone: aZoneOrNil.
	self refreshNavigation
]

{ #category : 'accessing' }
MMCComparisonPresenter >> zonesPresenter [

	^ zonesPresenter
]
