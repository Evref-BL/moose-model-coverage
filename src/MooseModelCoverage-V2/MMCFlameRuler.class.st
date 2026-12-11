"
The flame diagram of the Layers tab: a Rubric ruler on the right of the source text. One rectangle per region (MMCFlameFrame), in the column of its nesting level, from the top of the line of its first character to the bottom of the line of its last one. Drawn with the real lines of the paragraph in the scrolling widget of the text, so that it scrolls with it and stays aligned. Names are written vertically; the click selects the entity; the entity of the tree and the line of the cursor are put forward. The vertical scroll bar of the text is not between the text and this ruler but at the right of it (see MMCScrollbarRuler).
"
Class {
	#name : 'MMCFlameRuler',
	#superclass : 'RubScrolledTextSideRuler',
	#instVars : [
		'geometry',
		'emphasizedEntity',
		'dimmedAlpha',
		'selectionAction',
		'typeNameBlock',
		'spans',
		'spansLines',
		'layout',
		'colors',
		'ranges',
		'framesByColumn',
		'labelCache',
		'columnWidth',
		'cursorFrames',
		'cursorPosition',
		'cursorDeepest',
		'flameFraction',
		'widgetBounds',
		'lastHandleClick',
		'dragging',
		'grabOffset',
		'columnIndex',
		'labelCacheFont',
		'mirrored',
		'backgroundAction',
		'pressPoint'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'shared setup' }
MMCFlameRuler class >> configureGeometry: aGeometry fitHeight: aHeight palette: aPalette [
	"Configure aGeometry (nil accepted: answered as is) to be drawn by a flame ruler: fit to aHeight, region color by type and depth in aPalette, heat color by depth. Answer aGeometry."

	| typeName |
	aGeometry ifNil: [ ^ nil ].
	typeName := self typeNameBlock.
	aGeometry
		fitHeight: aHeight;
		colorBlock: [ :region :row |
			aPalette
				colorForType: (typeName value: region entity)
				depth: row - 1 ];
		heatColorBlock: [ :depth | self heatColorForDepth: depth ].
	^ aGeometry
]

{ #category : 'shared setup' }
MMCFlameRuler class >> heatColorForDepth: aDepth [
	"From yellow (depth 1) to red (depth 6 and more): the heat color of a depth, shared by the flames, the tints and the legend of the layers."

	^ Color h: 60 - ((aDepth - 1 min: 5) * 12) s: 0.85 v: 0.95
]

{ #category : 'accessing' }
MMCFlameRuler class >> key [

	^ #flameDiagram
]

{ #category : 'shared setup' }
MMCFlameRuler class >> typeNameBlock [
	"The one-argument block answering the type name of an entity (nil for nil): the key of the palette colors."

	^ [ :entity | entity ifNotNil: [ MMCTypeName ofClass: entity class ] ]
]

{ #category : 'drawing' }
MMCFlameRuler >> accentColor [
	"The heavy border of the emphasized rectangles: black or white, whichever contrasts with the text."

	^ self textArea backgroundColor contrastingBlackAndWhiteColor
]

{ #category : 'colors' }
MMCFlameRuler >> alphaOf: aFrame [
	"1 for a rectangle put forward, dimmedAlpha when another entity is emphasized, a milder dimming when the cursor of the text is elsewhere."

	emphasizedEntity ifNotNil: [
			^ aFrame entity == emphasizedEntity
				  ifTrue: [ 1 ]
				  ifFalse: [ self dimmedAlpha ] ].
	self cursorFrames ifNotNil: [ :covering |
			^ (covering includes: aFrame)
				  ifTrue: [ 1 ]
				  ifFalse: [ 0.55 ] ].
	^ 1
]

{ #category : 'colors' }
MMCFlameRuler >> backdropColor [
	"The opaque color under the rectangles."

	^ self textArea backgroundColor alpha: 1
]

{ #category : 'events' }
MMCFlameRuler >> balloonText [
	"Describe the rectangle under the mouse (nothing on the handle)."

	| point |
	layout ifNil: [ ^ nil ].
	point := self mousePositionForBalloon.
	point ifNil: [ ^ nil ].
	(self isOverResizeHandle: point) ifTrue: [ ^ nil ].
	^ self tooltipAt: point
]

{ #category : 'accessing' }
MMCFlameRuler >> bandCount [
	"Number of columns (same as #columnCount)."

	^ self columnCount
]

{ #category : 'alignment' }
MMCFlameRuler >> barBoundsOf: aRectangleOrFrame [
	"Compatibility with the geometry: the screen rectangle of the frame of the region of a MMCLayerRect (or of a frame). Nil while the text is not laid out."

	| frame |
	frame := aRectangleOrFrame isNil
		         ifTrue: [ nil ]
		         ifFalse: [
				         self frames
					         detect: [ :each |
							         each == aRectangleOrFrame or: [
								         each region == aRectangleOrFrame region ] ]
					         ifNone: [ nil ] ].
	^ frame ifNotNil: [ self boundsOf: frame ]
]

{ #category : 'alignment' }
MMCFlameRuler >> barWidth [
	"Width of a column (same as #columnWidth)."

	^ self columnWidth
]

{ #category : 'alignment' }
MMCFlameRuler >> boundsOf: aFrame [
	"Answer the screen rectangle of aFrame: its column from its place, and from the top of the line of its first character to the bottom of the line of its last character. Nil while the text is not laid out."

	| range |
	range := self frameRanges ifNotNil: [ :all |
		         all at: aFrame ifAbsent: [ nil ] ].
	range ifNil: [ ^ nil ].
	^ self boundsOf: aFrame firstLine: range first lastLine: range last
]

{ #category : 'geometry' }
MMCFlameRuler >> boundsOf: aFrame firstLine: aFirstLine lastLine: aLastLine [
	"The screen rectangle of aFrame whose paragraph lines are aFirstLine to aLastLine (see #boundsOf:). The text must be laid out. The frame keeps the whole width of its column (mirrored or not); its top is in the slice of its first line and its bottom in the slice of its last line when it shares them with other frames of the column (see MMCFlameLayout class>>subBoxTopOf:height:slot:count:), and in the whole line otherwise: every box is 10 % thinner than its slice, centred on it."

	| left first last top bottom |
	left := self columnLeftOf: aFrame column.
	first := spansLines at: aFirstLine.
	last := spansLines at: aLastLine.
	top := MMCFlameLayout
		       subBoxTopOf: first top rounded
		       height: (first height rounded max: 1)
		       slot: aFrame firstLineSlot
		       count: aFrame firstLineCount.
	bottom := MMCFlameLayout
		          subBoxBottomOf: last top rounded
		          height: (last height rounded max: 1)
		          slot: aFrame lastLineSlot
		          count: aFrame lastLineCount.
	^ (left @ top corner: left + self columnWidth @ (bottom max: top + 1))
		  translateBy: self scrollShift
]

{ #category : 'events' }
MMCFlameRuler >> clickTolerance [
	"Pixels the mouse may move between press and release for a click."

	^ 4
]

{ #category : 'colors' }
MMCFlameRuler >> colorOf: aFrame [
	"The color of the type of the entity of aFrame (the palette of the geometry)."

	^ colors at: aFrame region ifAbsent: [ Color gray ]
]

{ #category : 'accessing' }
MMCFlameRuler >> columnCount [
	"Number of columns (nesting levels)."

	^ layout ifNil: [ 0 ] ifNotNil: [ :each | each columnCount ]
]

{ #category : 'alignment' }
MMCFlameRuler >> columnIndex [
	"For each column, an Array of three Arrays: its frames (as in #framesByColumn, by first line) and, in parallel, the first and the last paragraph line of each. The last lines never decrease from a frame to the next (the frames of a column do not nest), which allows binary searches. Computed once per layout of the text; nil while it is not laid out."

	self frameRanges ifNil: [ ^ nil ].
	^ columnIndex ifNil: [
			  columnIndex := self framesByColumn collect: [ :each |
					                 | all |
					                 all := each asArray.
					                 {
						                 all.
						                 (all collect: [ :frame |
							                  (ranges at: frame) first ]).
						                 (all collect: [ :frame |
							                  (ranges at: frame) last ]) } ] ]
]

{ #category : 'geometry' }
MMCFlameRuler >> columnLeftOf: aColumn [
	"The left x of the box of the column aColumn (see MMCFlameLayout class>>leftOfColumn:width:padding:from:right:mirrored:)."

	^ MMCFlameLayout
		  leftOfColumn: aColumn
		  width: self columnWidth
		  padding: self horizontalPadding
		  from: self bounds left
		  right: self bounds right
		  mirrored: self isMirrored
]

{ #category : 'accessing' }
MMCFlameRuler >> columnWidth [
	"Width of a column in pixels: the default one until the first layout (see #computedWidthFrom:)."

	^ columnWidth ifNil: [ MMCFlameLayout defaultColumnWidth ]
]

{ #category : 'cursor' }
MMCFlameRuler >> computeCursorFrames [

	| line covering |
	self frameRanges ifNil: [ ^ nil ].
	line := spans lineOfPosition: cursorPosition.
	covering := IdentitySet new.
	cursorDeepest := nil.
	self frames do: [ :frame |
			| range |
			range := ranges at: frame.
			(line between: range first and: range last) ifTrue: [
					covering add: frame.
					cursorDeepest := frame ] ].
	^ cursorFrames := covering
]

{ #category : 'alignment' }
MMCFlameRuler >> computedWidthFrom: aRectangle [
	"The share of the widget given to the diagram (bounded; the text keeps at least 150 px, the columns at least their minimum width). The columns share this width, up to the maximum width of a column (see MMCFlameLayout class>>maximumColumnWidth): the rest of the ruler stays empty. The width of the widget is kept for the resize handle. The cache of the labels follows the font itself (see #labelFormFor:fill:): it is kept from a layout to the next."

	| chrome total |
	widgetBounds := aRectangle.
	layout isNil ifTrue: [
			columnWidth := nil.
			^ 0 ].
	chrome := self horizontalPadding + 2.
	total := MMCFlameLayout
		         rulerWidthFor: aRectangle width
		         fraction: self flameFraction
		         columns: self columnCount
		         columnMinimum: self minimumColumnWidth
		         textMinimum: (MMCFontMetrics scaled: 150)
		         chrome: chrome.
	columnWidth := MMCFlameLayout
		               columnWidthFor: total - chrome
		               columns: self columnCount
		               minimum: self minimumColumnWidth
		               maximum: self maximumColumnWidth.
	^ total
]

{ #category : 'layout' }
MMCFlameRuler >> currentSpans [
	"Answer the line spans of the current lines of the paragraph (rebuilt when the lines change), or nil while the text is not laid out."

	| lines |
	lines := self paragraph ifNotNil: [ :each | each lines ].
	(lines isNil or: [ lines isEmpty ]) ifTrue: [ ^ nil ].
	(spansLines == lines and: [ spans lineCount = lines size ]) ifFalse: [
			spansLines := lines.
			ranges := nil.
			columnIndex := nil.
			cursorFrames := nil.
			spans := MMCLineSpans
				         firstPositions:
				         (lines collect: [ :each | each first ]) asArray
				         size: self text size ].
	^ spans
]

{ #category : 'cursor' }
MMCFlameRuler >> cursorDeepestFrame [
	"The deepest rectangle covering the line of the cursor, nil when none."

	self cursorFrames ifNil: [ ^ nil ].
	^ cursorDeepest
]

{ #category : 'cursor' }
MMCFlameRuler >> cursorFrames [
	"The rectangles covering the line of the cursor (an IdentitySet), nil when there is no cursor or the text is not laid out."

	cursorPosition ifNil: [ ^ nil ].
	^ cursorFrames ifNil: [ self computeCursorFrames ]
]

{ #category : 'cursor' }
MMCFlameRuler >> cursorPosition [
	"The character position of the cursor of the text, nil when unknown."

	^ cursorPosition
]

{ #category : 'cursor' }
MMCFlameRuler >> cursorPosition: anInteger [
	"Put forward the rectangles covering the line of the character anInteger (nil: none): the deepest one is accented. Nothing but a redraw is done: the text and the tree are not touched."

	cursorPosition = anInteger ifTrue: [ ^ self ].
	cursorPosition := anInteger.
	cursorFrames := nil.
	cursorDeepest := nil.
	self changed
]

{ #category : 'accessing' }
MMCFlameRuler >> dimmedAlpha [

	^ dimmedAlpha ifNil: [ 0.25 ]
]

{ #category : 'accessing' }
MMCFlameRuler >> dimmedAlpha: aNumber [

	dimmedAlpha := aNumber.
	self changed
]

{ #category : 'colors' }
MMCFlameRuler >> displayColorOf: aFrame [
	"The opaque color drawn for aFrame: its color mixed with the background according to its alpha."

	| alpha |
	alpha := self alphaOf: aFrame.
	^ alpha >= 1
		  ifTrue: [ self colorOf: aFrame ]
		  ifFalse: [
		  (self colorOf: aFrame) mixed: alpha with: self backdropColor ]
]

{ #category : 'handle' }
MMCFlameRuler >> dragHandleTo: aPoint [
	"The logic of the drag, without real events: see #resizeTo:."

	self resizeTo: aPoint
]

{ #category : 'drawing' }
MMCFlameRuler >> drawFrame: aFrame in: aBox on: aCanvas [
	"The rectangle with its outline, the accent of a leaf, the heavy border of an emphasized one and its vertical name."

	| fill |
	fill := self displayColorOf: aFrame.
	aCanvas fillRectangle: aBox color: fill.
	aCanvas frameRectangle: aBox color: (Color black alpha: 0.35).
	aFrame isLeaf ifTrue: [
			aCanvas
				frameRectangle: (aBox insetBy: 1)
				color: (Color white alpha: 0.7) ].
	(self isAccented: aFrame) ifTrue: [
		aCanvas frameRectangle: aBox width: 2 color: self accentColor ].
	self
		drawNameOf: aFrame
		fill: fill
		in: aBox
		on: aCanvas
]

{ #category : 'drawing' }
MMCFlameRuler >> drawGroupOutline: aRectangle on: aCanvas [
	"The dashed rounded outline (1 pixel dashes, see MMCFlameLayout class>>groupOutlineDashesOf:) of a group of frames sharing a line, in a subtle semi-transparent grey that suits dark and light themes. Decoration only."

	| dashColor |
	dashColor := self groupOutlineColor.
	(MMCFlameLayout groupOutlineDashesOf: aRectangle) do: [ :each |
		aCanvas fillRectangle: each color: dashColor ]
]

{ #category : 'drawing' }
MMCFlameRuler >> drawHandleOn: aCanvas [
	"The handle: a light band, a line in its middle and a grip (three dots) in the middle of the visible part of the widget (not of the part being redrawn: the grip stays still). Mid-gray inks: visible on light and dark themes."

	| band x middle dot area |
	band := self resizeHandleBounds.
	aCanvas fillRectangle: band color: (Color gray alpha: 0.2).
	x := band center x.
	aCanvas
		fillRectangle: (x @ band top corner: x + 1 @ band bottom)
		color: (Color gray alpha: 0.8).
	area := self owner
		        ifNil: [ band ]
		        ifNotNil: [ :anOwner | band intersect: anOwner bounds ].
	middle := area center.
	dot := (MMCFontMetrics scaled: 2) max: 2.
	-1 to: 1 do: [ :i |
			aCanvas
				fillRectangle:
				(Rectangle
					 center: x @ (middle y + (i * dot * 2))
					 extent: dot @ dot)
				color: (Color gray: 0.7) ]
]

{ #category : 'drawing' }
MMCFlameRuler >> drawNameOf: aFrame fill: aColor in: aBox on: aCanvas [
	"Write the name of the entity vertically (from the bottom to the top) at the top of the visible part of the rectangle, truncated with an ellipsis, or omitted when too short or too narrow for the font (see MMCFlameLayout class>>minimumNameColumnWidthForFontHeight:): the tooltip then names the rectangle."

	| top height text form |
	aBox width < (MMCFlameLayout minimumNameColumnWidthForFontHeight:
		 self labelFont height) ifTrue: [ ^ self ].
	top := aBox top max: self bounds top.
	height := (aBox bottom min: self bounds bottom) - top - 4.
	text := self labelTextOf: aFrame fitting: height.
	text isEmpty ifTrue: [ ^ self ].
	form := self labelFormFor: text fill: aColor.
	aCanvas
		drawImage: form
		at: aBox left + (aBox width - form width // 2) @ (top + 2)
]

{ #category : 'drawing' }
MMCFlameRuler >> drawOn: aCanvas [
	"The rectangles, clipped to the ruler, then the dashed outlines of the groups (frames sharing a line, drawn once each above the boxes), then the handle. Only the frames touching the clipping rectangle are visited (binary searches on the lines and on the frames of each column), whatever the number of frames."

	super drawOn: aCanvas.
	layout ifNil: [ ^ self ].
	self currentSpans ifNil: [ ^ self ].
	aCanvas clipBy: self bounds during: [ :clipped |
			| clip visible outlines |
			clip := clipped clipRect.
			outlines := Dictionary new.
			visible := self visibleLinesIn: clip.
			visible ifNotNil: [
					self visibleFramesIn: visible do: [ :each :first :last |
							| box |
							box := self boundsOf: each firstLine: first lastLine: last.
							(box intersects: clip) ifTrue: [
								self drawFrame: each in: box on: clipped ].
							each isGrouped ifTrue: [
									outlines
										at: each column @ each groupFirstLine
										ifAbsentPut: [ self groupOutlineBoundsOf: each ] ] ] ].
			outlines do: [ :each |
					(each notNil and: [ each intersects: clip ]) ifTrue: [
						self drawGroupOutline: each on: clipped ] ].
			self drawHandleOn: clipped ]
]

{ #category : 'accessing' }
MMCFlameRuler >> emphasizedEntity [

	^ emphasizedEntity
]

{ #category : 'accessing' }
MMCFlameRuler >> emphasizedEntity: anEntity [

	emphasizedEntity == anEntity ifTrue: [ ^ self ].
	emphasizedEntity := anEntity.
	self changed
]

{ #category : 'accessing' }
MMCFlameRuler >> flameFraction [
	"Share (0.2 to 0.85) of the width of the widget given to the diagram when set explicitly (by the drag of the handle); nil: automatic, the natural width of the ruler (columns at their default width)."

	^ flameFraction
]

{ #category : 'accessing' }
MMCFlameRuler >> flameFraction: aNumberOrNil [
	"Give aNumberOrNil to the diagram: a share of the width of the widget (bounded 0.05 to 0.85), or nil for the automatic natural width. The ruler and the text are laid out again (the geometry and the tints are not recomputed). Set by the drag of the resize handle (see #resizeTo:)."

	| bounded |
	bounded := MMCFlameLayout effectiveFraction: aNumberOrNil.
	bounded = flameFraction ifTrue: [ ^ self ].
	flameFraction := bounded.
	self paragraphProvider ifNotNil: [ :provider | provider manageLayout ].
	self changed
]

{ #category : 'geometry' }
MMCFlameRuler >> frameAtPoint: aPoint [
	"Answer the frame under aPoint (screen coordinates), or nil: among the frames of the column of the point covering its line (the frames sharing a line are stacked along it, each in its slice, see MMCFlameFrame>>subSlot), the one whose box (see #boundsOf:firstLine:lastLine:) contains the point; the dashed outline of a group is never a target. Binary search of the last frame starting at or before the line, then a scan back over the frames still covering it: O(log n + k) whatever the number of frames."

	| column data line frames firsts lasts low high i |
	layout ifNil: [ ^ nil ].
	column := MMCFlameLayout
		          columnAtX: aPoint x
		          width: self columnWidth
		          padding: self horizontalPadding
		          from: self bounds left
		          right: self bounds right
		          mirrored: self isMirrored.
	(column between: 1 and: layout columnCount) ifFalse: [ ^ nil ].
	self currentSpans ifNil: [ ^ nil ].
	data := self columnIndex ifNil: [ ^ nil ].
	line := self lineIndexBelow: aPoint y - self scrollShift y.
	(line <= spansLines size and: [
		 (spansLines at: line) top + self scrollShift y <= aPoint y ])
		ifFalse: [ ^ nil ].
	data := data at: column.
	frames := data first.
	firsts := data second.
	lasts := data third.
	low := 0.
	high := frames size.
	[ low < high ] whileTrue: [
			i := low + high + 1 // 2.
			(firsts at: i) <= line
				ifTrue: [ low := i ]
				ifFalse: [ high := i - 1 ] ].
	i := low.
	[ i >= 1 and: [ (lasts at: i) >= line ] ] whileTrue: [
			| frame |
			frame := frames at: i.
			((self
				  boundsOf: frame
				  firstLine: (firsts at: i)
				  lastLine: (lasts at: i)) containsPoint: aPoint) ifTrue: [
				^ frame ].
			i := i - 1 ].
	^ nil
]

{ #category : 'alignment' }
MMCFlameRuler >> frameRanges [
	"The paragraph lines (an Interval) of each frame, in an IdentityDictionary, computed once per layout of the text. Nil while the text is not laid out."

	self currentSpans ifNil: [ ^ nil ].
	^ ranges ifNil: [
			  ranges := IdentityDictionary new: self frames size * 2.
			  self frames do: [ :each |
				  ranges at: each put: (spans lineRangeOfInterval: each interval) ].
			  ranges ]
]

{ #category : 'events' }
MMCFlameRuler >> frameTooltipOf: aFrame [
	"The text of a frame: name (type), lines, interval, characters, depth (1-based, like the HTML export), leaf."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: (self nameOfEntity: aFrame entity);
				  nextPutAll: ' (';
				  nextPutAll: (self typeNameOfEntity: aFrame entity);
				  nextPut: $);
				  lf;
				  nextPutAll: 'Lines ';
				  print: aFrame firstLine;
				  nextPutAll: '-';
				  print: aFrame lastLine;
				  lf;
				  nextPutAll: 'Interval ';
				  print: aFrame interval first;
				  nextPutAll: '-';
				  print: aFrame interval last;
				  nextPutAll: ', ';
				  print: aFrame characterCount;
				  nextPutAll: ' characters';
				  lf;
				  nextPutAll: 'Depth ';
				  print: aFrame depth;
				  nextPutAll: ', leaf: ';
				  nextPutAll: (aFrame isLeaf
						   ifTrue: [ 'yes' ]
						   ifFalse: [ 'no' ]) ]
]

{ #category : 'accessing' }
MMCFlameRuler >> frames [

	^ layout ifNil: [ #(  ) ] ifNotNil: [ :each | each frames ]
]

{ #category : 'events' }
MMCFlameRuler >> framesByColumn [
	"The frames grouped by column, computed once per layout."

	^ framesByColumn ifNil: [
			  | columns |
			  columns := (1 to: self columnCount) collect: [ :each |
				             OrderedCollection new ].
			  self frames do: [ :each | (columns at: each column) add: each ].
			  framesByColumn := columns ]
]

{ #category : 'accessing' }
MMCFlameRuler >> geometry [

	^ geometry
]

{ #category : 'accessing' }
MMCFlameRuler >> geometry: aGeometry [
	"Show the regions of aGeometry (nil: nothing) as a flame diagram. The width of the ruler follows the number of nesting levels: the layout of the text is redone."

	geometry := aGeometry.
	layout := aGeometry ifNotNil: [ MMCFlameLayout for: aGeometry ].
	colors := IdentityDictionary new.
	aGeometry ifNotNil: [
			aGeometry rectangles do: [ :each |
				colors at: each region put: each color ] ].
	ranges := nil.
	columnIndex := nil.
	framesByColumn := nil.
	labelCache := nil.
	cursorFrames := nil.
	self changed.
	self paragraphProvider ifNotNil: [ :provider | provider manageLayout ]
]

{ #category : 'geometry' }
MMCFlameRuler >> groupOutlineBoundsOf: aFrame [
	"The screen rectangle of the dashed outline of the group of aFrame (see MMCFlameLayout class>>groupOutlineBoundsLeft:width:firstLineTop:lastLineBottom:): its column from the top of the first line of the group to the bottom of its last line. Nil when the frame is alone or the text is not laid out. Purely decorative: not a target of the mouse."

	| first last |
	aFrame isGrouped ifFalse: [ ^ nil ].
	spansLines ifNil: [ ^ nil ].
	(aFrame groupLastLine <= spansLines size and: [
		 aFrame groupFirstLine >= 1 ]) ifFalse: [ ^ nil ].
	first := spansLines at: aFrame groupFirstLine.
	last := spansLines at: aFrame groupLastLine.
	^ (MMCFlameLayout
		   groupOutlineBoundsLeft: (self columnLeftOf: aFrame column)
		   width: self columnWidth
		   firstLineTop: first top rounded
		   lastLineBottom: last bottom rounded) translateBy:
		  self scrollShift
]

{ #category : 'drawing' }
MMCFlameRuler >> groupOutlineColor [
	"The colour of the dashed outline of the groups: a mid grey, semi-transparent."

	^ (Color gray: 0.6) alpha: 0.75
]

{ #category : 'handle' }
MMCFlameRuler >> handleBounds [
	"Same as #resizeHandleBounds."

	^ self resizeHandleBounds
]

{ #category : 'handle' }
MMCFlameRuler >> handleWidth [
	"Width in pixels of the resize handle, at the left edge of the ruler."

	^ MMCFontMetrics scaled: 6
]

{ #category : 'events' }
MMCFlameRuler >> handlesMouseDown: anEvent [

	^ true
]

{ #category : 'events' }
MMCFlameRuler >> handlesMouseMove: anEvent [
	"The cursor follows the mouse over the ruler (resize cursor on the handle) and the drag of the handle."

	^ true
]

{ #category : 'events' }
MMCFlameRuler >> handlesMouseOver: anEvent [

	^ true
]

{ #category : 'events' }
MMCFlameRuler >> handlesMouseWheel: anEvent [
	"The wheel over the diagram scrolls the text (and so the diagram, they share the scroll pane)."

	^ true
]

{ #category : 'alignment' }
MMCFlameRuler >> horizontalPadding [
	"Space on the left of the first column: the resize handle and a pixel."

	^ self handleWidth + 2
]

{ #category : 'colors' }
MMCFlameRuler >> isAccented: aFrame [
	"True for the rectangles of the emphasized entity and the deepest one covering the line of the cursor (when nothing is emphasized)."

	emphasizedEntity ifNotNil: [ ^ aFrame entity == emphasizedEntity ].
	self cursorFrames ifNil: [ ^ false ].
	^ aFrame == cursorDeepest
]

{ #category : 'handle' }
MMCFlameRuler >> isDraggingHandle [
	"Is the handle being dragged (the mouse is captured)?"

	^ dragging == true
]

{ #category : 'mirroring' }
MMCFlameRuler >> isMirrored [
	"Is the diagram the mirror image of the normal one (on the left of the text)?"

	^ mirrored == true
]

{ #category : 'handle' }
MMCFlameRuler >> isOverResizeHandle: aPoint [
	"Is aPoint (world coordinates) inside the resize handle?"

	^ self resizeHandleBounds containsPoint: aPoint
]

{ #category : 'accessing' }
MMCFlameRuler >> labelFont [

	^ StandardFonts defaultFont
]

{ #category : 'labels' }
MMCFlameRuler >> labelFormFor: aString fill: aColor [
	"The name drawn on the color of its rectangle, then turned (read from the bottom to the top). The text is drawn on the opaque color to be antialiased. Cached (the cache is dropped when the font changes)."

	| key font |
	font := self labelFont.
	(labelCache isNil or: [
		 labelCacheFont ~~ font or: [ labelCache size > 400 ] ]) ifTrue: [
			labelCache := Dictionary new.
			labelCacheFont := font ].
	key := {
		       aString.
		       (aColor pixelValueForDepth: 32) }.
	^ labelCache
		  at: key
		  ifAbsentPut: [ self newLabelFormFor: aString fill: aColor ]
]

{ #category : 'labels' }
MMCFlameRuler >> labelTextOf: aFrame fitting: anInteger [
	"The name of the entity of aFrame, truncated with an ellipsis to fit in anInteger pixels, empty when not even a letter fits."

	| name font |
	font := self labelFont.
	anInteger < (font widthOfString: 'a…') ifTrue: [ ^ '' ].
	name := self shortNameOf: aFrame entity.
	(font widthOfString: name) <= anInteger ifTrue: [ ^ name ].
	[
	name notEmpty and: [ (font widthOfString: name , '…') > anInteger ] ]
		whileTrue: [ name := name allButLast ].
	^ name isEmpty
		  ifTrue: [ '' ]
		  ifFalse: [ name , '…' ]
]

{ #category : 'accessing' }
MMCFlameRuler >> layout [
	"The MMCFlameLayout shown, nil when none."

	^ layout
]

{ #category : 'layout' }
MMCFlameRuler >> level [

	^ 2
]

{ #category : 'alignment' }
MMCFlameRuler >> lineIndexBelow: aNumber [
	"Index of the first paragraph line containing aNumber or lying below it (binary search), i.e. whose bottom (coordinates of the paragraph) is strictly greater than aNumber; the number of lines + 1 when there is none. Convention: a line occupies [top, bottom), top inclusive and bottom EXCLUSIVE. The text must be laid out."

	| low high middle |
	low := 1.
	high := spansLines size + 1.
	[ low < high ] whileTrue: [
			middle := low + high // 2.
			(spansLines at: middle) bottom <= aNumber
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'accessing' }
MMCFlameRuler >> maximumColumnWidth [
	"Widest column, whatever the share of the width given to the diagram (see MMCFlameLayout class>>maximumColumnWidth)."

	^ MMCFlameLayout maximumColumnWidth max: self minimumColumnWidth
]

{ #category : 'accessing' }
MMCFlameRuler >> minimumColumnWidth [
	"Narrowest column (see MMCFlameLayout class>>minimumColumnWidth)."

	^ MMCFlameLayout minimumColumnWidth
]

{ #category : 'mirroring' }
MMCFlameRuler >> mirrored: aBoolean [
	"Mirrored: the ruler is on the left of the text, the columns grow to the left from the edge next to the text, and the handle is on that edge (mirror image of the normal mode). To be set before the ruler is added to the text morph (the side is read when it is laid out)."

	mirrored := aBoolean == true.
	self changed
]

{ #category : 'events' }
MMCFlameRuler >> mouseDown: anEvent [
	"On the handle: start the drag (the mouse is captured) or, at a double click, give back the default share. On a rectangle: select its entity. Elsewhere in the panel: a possible background click, confirmed by #mouseUp: when the mouse did not move (see #onBackgroundClicked:)."

	| frame |
	pressPoint := nil.
	(self isOverResizeHandle: anEvent position) ifTrue: [
			self startHandleDragAt: anEvent.
			^ self ].
	layout ifNil: [
			pressPoint := anEvent position.
			^ self ].
	frame := self frameAtPoint: anEvent position.
	frame ifNil: [
			pressPoint := anEvent position.
			^ self ].
	(frame entity notNil and: [ selectionAction notNil ]) ifTrue: [
		selectionAction value: frame entity ]
]

{ #category : 'events' }
MMCFlameRuler >> mouseEnter: anEvent [

	(self isOverResizeHandle: anEvent position) ifTrue: [
		self showResizeCursorOn: anEvent hand ]
]

{ #category : 'events' }
MMCFlameRuler >> mouseLeave: anEvent [

	dragging == true ifFalse: [ self restoreCursorOn: anEvent hand ]
]

{ #category : 'events' }
MMCFlameRuler >> mouseMove: anEvent [
	"While the handle is dragged (even outside of it: the mouse is captured) resize; else the cursor follows the handle. A move beyond the click tolerance after a press on the empty area makes it a drag, not a click."

	(pressPoint notNil and: [
		 (pressPoint distanceTo: anEvent position) > self clickTolerance ])
		ifTrue: [ pressPoint := nil ].
	dragging == true ifTrue: [
			self dragHandleTo: anEvent position.
			^ self ].
	(self isOverResizeHandle: anEvent position)
		ifTrue: [ self showResizeCursorOn: anEvent hand ]
		ifFalse: [ self restoreCursorOn: anEvent hand ]
]

{ #category : 'private' }
MMCFlameRuler >> mousePositionForBalloon [
	"Answer the mouse position in world coordinates, or nil without a hand. The last mouse event is preferred: the hand position is shifted while a temporary cursor (resize) is shown."

	| hand |
	hand := self currentWorld ifNotNil: [ :world | world activeHand ].
	hand ifNil: [ ^ nil ].
	^ hand lastEvent
		ifNil: [ hand position ]
		ifNotNil: [ :event | event position ]
]

{ #category : 'events' }
MMCFlameRuler >> mouseUp: anEvent [
	"End of the drag: the mouse is released. A press on the empty area released at (almost) the same place is a background click."

	| press |
	press := pressPoint.
	pressPoint := nil.
	dragging := false.
	grabOffset := nil.
	anEvent hand mouseFocus == self ifTrue: [
		anEvent hand releaseMouseFocus: self ].
	(self isOverResizeHandle: anEvent position) ifFalse: [
		self restoreCursorOn: anEvent hand ].
	(press notNil and: [
			 (press distanceTo: anEvent position) <= self clickTolerance and: [
				 (self isOverResizeHandle: anEvent position) not ] ]) ifTrue: [
		backgroundAction ifNotNil: [ :action | action value ] ]
]

{ #category : 'events' }
MMCFlameRuler >> mouseWheel: anEvent [
	"Same as the wheel over the text: the scroll pane of the text scrolls (its offset changes, the scroll bar and the diagram follow)."

	self scrollPane ifNotNil: [ :pane | pane mouseWheel: anEvent ]
]

{ #category : 'events' }
MMCFlameRuler >> nameOfEntity: anEntity [

	anEntity ifNil: [ ^ '?' ].
	^ [ anEntity mooseName asString ]
		  on: Error
		  do: [ :error | anEntity printString ]
]

{ #category : 'labels' }
MMCFlameRuler >> newLabelFormFor: aString fill: aColor [

	| font form |
	font := self labelFont.
	form := Form
		        extent: (font widthOfString: aString) + 2 @ font height
		        depth: 32.
	form fillColor: aColor.
	form getCanvas
		drawString: aString
		at: 1 @ 0
		font: font
		color: aColor contrastingBlackAndWhiteColor.
	^ form rotateBy: #left centerAt: 0 @ 0
]

{ #category : 'events' }
MMCFlameRuler >> onBackgroundClicked: aBlock [
	"aBlock (no argument) is evaluated when the empty area of the panel is clicked: not a rectangle, not the handle, not at the end of a drag. Nothing by default."

	backgroundAction := aBlock
]

{ #category : 'accessing' }
MMCFlameRuler >> onSelect: aBlock [
	"aBlock is evaluated with the entity of the clicked rectangle."

	selectionAction := aBlock
]

{ #category : 'accessing' }
MMCFlameRuler >> resetFraction [
	"Back to the automatic (natural) width (double click on the handle)."

	self flameFraction: nil
]

{ #category : 'geometry' }
MMCFlameRuler >> resizeHandleBounds [
	"The rectangle (world coordinates) of the handle: a vertical band at the edge of the ruler next to the text (the left one, or the right one when mirrored), between the text and the rectangles, as high as the ruler."

	| bnds |
	bnds := self bounds.
	^ self isMirrored
		  ifTrue: [
		  bnds right - self handleWidth @ bnds top corner: bnds bottomRight ]
		  ifFalse: [ bnds topLeft extent: self handleWidth @ bnds height ]
]

{ #category : 'geometry' }
MMCFlameRuler >> resizeTo: aPoint [
	"Move the handle under aPoint (world coordinates): the diagram gets the share of the widget between the handle and its outer edge (on the right of aPoint, or on its left when mirrored), bounded; the text keeps at least 150 px. During a drag, the point of the handle grabbed by the mouse stays under it (no jump at the first move). Only the ruler and the text are laid out again. Nothing before the first layout."

	| handleLeft |
	widgetBounds ifNil: [ ^ self ].
	handleLeft := aPoint x - (grabOffset ifNil: [ 0 ]).
	self flameFraction: (MMCFlameLayout
			 handleFractionForX: (self isMirrored
					  ifTrue: [ handleLeft + self handleWidth ]
					  ifFalse: [ handleLeft ])
			 widgetLeft: widgetBounds left
			 widgetRight: widgetBounds right
			 textMinimum: (MMCFontMetrics scaled: 150)
			 mirrored: self isMirrored)
]

{ #category : 'handle' }
MMCFlameRuler >> restoreCursorOn: aHand [
	"The normal cursor."

	aHand showTemporaryCursor: nil
]

{ #category : 'alignment' }
MMCFlameRuler >> scrollShift [
	"Translation from the coordinates of the paragraph to the ones of the screen: the same as the one of the line numbers ruler."

	^ 0 @ (self offset y negated + self bounds top)
]

{ #category : 'alignment' }
MMCFlameRuler >> separatorColor [

	^ self textArea backgroundColor contrastingBlackAndWhiteColor alpha:
		  0.3
]

{ #category : 'labels' }
MMCFlameRuler >> shortNameOf: anEntity [
	"The name written in the rectangle of anEntity."

	| name |
	anEntity ifNil: [ ^ '?' ].
	name := [ anEntity name ]
		        on: Error
		        do: [ :error | nil ].
	^ (name isString and: [ name notEmpty ])
		  ifTrue: [ name ]
		  ifFalse: [ self nameOfEntity: anEntity ]
]

{ #category : 'events' }
MMCFlameRuler >> showBalloon: msgString hand: aHand [
	"Never pop up a balloon without text (Morph would fail on nil)."

	(msgString isNil or: [ msgString isEmpty ]) ifTrue: [ ^ self ].
	super showBalloon: msgString hand: aHand
]

{ #category : 'geometry' }
MMCFlameRuler >> showResizeCursorOn: aHand [
	"The horizontal resize cursor while the mouse is over the handle (or while it is dragged)."

	aHand showTemporaryCursor: (Cursor resizeForEdge: (self isMirrored
				  ifTrue: [ #right ]
				  ifFalse: [ #left ]))
]

{ #category : 'geometry' }
MMCFlameRuler >> side [
	"The diagram is on the right of the text, on its left when mirrored."

	^ self isMirrored
		  ifTrue: [ #left ]
		  ifFalse: [ #right ]
]

{ #category : 'events' }
MMCFlameRuler >> startHandleDragAt: anEvent [

	| now |
	now := Time millisecondClockValue.
	anEvent hand newMouseFocus: self.
	(lastHandleClick notNil and: [
		 now - lastHandleClick between: 0 and: 500 ])
		ifTrue: [
				lastHandleClick := nil.
				dragging := false.
				self resetFraction ]
		ifFalse: [
				lastHandleClick := now.
				grabOffset := anEvent position x - self resizeHandleBounds left.
				dragging := true ].
	self showResizeCursorOn: anEvent hand
]

{ #category : 'cursor' }
MMCFlameRuler >> textSelectionChanged [
	"The cursor or the selection of the text moved (RubSelectionChanged)."

	| editor |
	editor := self textArea editor.
	self cursorPosition:
		((editor markIndex min: editor pointIndex) max: 1)
]

{ #category : 'events' }
MMCFlameRuler >> tooltipAt: aPoint [
	"Answer the tooltip under aPoint (screen coordinates): the text of the frame (see #frameTooltipOf:), nil elsewhere."

	| frame |
	frame := self frameAtPoint: aPoint.
	frame ifNil: [ ^ nil ].
	^ self frameTooltipOf: frame
]

{ #category : 'accessing' }
MMCFlameRuler >> typeNameBlock: aBlock [
	"aBlock answers the type name of an entity."

	typeNameBlock := aBlock
]

{ #category : 'events' }
MMCFlameRuler >> typeNameOfEntity: anEntity [
	anEntity ifNil: [ ^ '?' ].
	^ [ (typeNameBlock ifNil: [ self class typeNameBlock ]) value: anEntity ]
		  on: Error
		  do: [ :error | anEntity class name ]
]

{ #category : 'geometry' }
MMCFlameRuler >> verticalSeparatorBounds [
	"The separator is on the edge of the diagram next to the text: its left edge, or its right edge when mirrored."

	| bnds |
	bnds := self bounds.
	^ self isMirrored
		  ifTrue: [ bnds topRight - (1 @ 0) corner: bnds bottomRight ]
		  ifFalse: [ bnds topLeft corner: bnds bottomLeft + (1 @ 0) ]
]

{ #category : 'alignment' }
MMCFlameRuler >> visibleFramesIn: aLineInterval do: aBlock [
	"Evaluate aBlock with each frame touching the paragraph lines aLineInterval, then its first and its last line; column by column, from the top (binary searches: the frames out of the interval are not visited)."

	| index |
	index := self columnIndex.
	index ifNil: [ ^ self ].
	index do: [ :column |
			| frames firsts lasts low high i |
			frames := column first.
			firsts := column second.
			lasts := column third.
			low := 1.
			high := frames size + 1.
			[ low < high ] whileTrue: [
					i := low + high // 2.
					(lasts at: i) < aLineInterval first
						ifTrue: [ low := i + 1 ]
						ifFalse: [ high := i ] ].
			i := low.
			[ i <= frames size and: [ (firsts at: i) <= aLineInterval last ] ]
				whileTrue: [
						aBlock
							value: (frames at: i)
							value: (firsts at: i)
							value: (lasts at: i).
						i := i + 1 ] ]
]

{ #category : 'alignment' }
MMCFlameRuler >> visibleLinesIn: aRectangle [
	"The paragraph lines (an Interval) touching the screen rectangle aRectangle, nil when none or while the text is not laid out."

	| shift first |
	self currentSpans ifNil: [ ^ nil ].
	shift := self scrollShift y.
	first := self lineIndexBelow: aRectangle top - shift.
	first > spansLines size ifTrue: [ ^ nil ].
	^ first to:
	  ((self lineIndexBelow: aRectangle bottom - shift) min:
		   spansLines size)
]

{ #category : 'layout' }
MMCFlameRuler >> wantsBalloon [
	"Only ask for a balloon when there is something to say under the mouse."

	^ self balloonText isNotNil
]
