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
		'smoothed',
		'smoothing',
		'smoothingRanges'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'accessing' }
MMCFlameRuler class >> key [

	^ #flameDiagram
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

{ #category : 'alignment' }
MMCFlameRuler >> boundsOf: aFrame firstLine: aFirstLine lastLine: aLastLine [
	"The screen rectangle of aFrame whose paragraph lines are aFirstLine to aLastLine (see #boundsOf:). The text must be laid out."

	| left width |
	width := self columnWidth.
	left := self bounds left + self horizontalPadding
	        + (aFrame column - 1 * width).
	^ (left @ (spansLines at: aFirstLine) top corner:
		   left + width @ (spansLines at: aLastLine) bottom) translateBy:
		  self scrollShift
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

{ #category : 'smoothing' }
MMCFlameRuler >> drawArea: anArea offset: anOffset on: aCanvas [
	"The stretch of a frame in its band, filled with its color (lightened for a leaf), without outline, down to the tails of the band where its level is absent. It goes one pixel below its end: the next stretch of the band, drawn afterwards, covers it, so that no seam shows between two stretches."

	| frame fill shape |
	frame := anArea frame.
	shape := self smoothing.
	fill := self displayColorOf: frame.
	frame isLeaf ifTrue: [ fill := fill mixed: 0.7 with: Color white ].
	aCanvas
		drawPolygon: ((shape
				  bandPointsOf: frame column
				  from: (shape extendedTopOf: anArea)
				  to: (shape extendedBottomOf: anArea) + 1) collect: [ :each |
				 each + anOffset ])
		color: fill
		borderWidth: 0
		borderColor: Color transparent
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
	"The rectangles (or the smoothed polygons, see #smoothed), clipped to the ruler, then the handle. Only the frames touching the clipping rectangle are visited (binary searches on the lines and on the frames of each column), whatever the number of frames."

	super drawOn: aCanvas.
	layout ifNil: [ ^ self ].
	self currentSpans ifNil: [ ^ self ].
	aCanvas clipBy: self bounds during: [ :clipped |
			| clip visible |
			clip := clipped clipRect.
			visible := self visibleLinesIn: clip.
			visible ifNotNil: [
					self smoothed
						ifTrue: [ self drawSmoothedIn: visible clip: clip on: clipped ]
						ifFalse: [
								self visibleFramesIn: visible do: [ :each :first :last |
										| box |
										box := self boundsOf: each firstLine: first lastLine: last.
										(box intersects: clip) ifTrue: [
											self drawFrame: each in: box on: clipped ] ] ] ].
			self drawHandleOn: clipped ]
]

{ #category : 'smoothing' }
MMCFlameRuler >> drawSmoothedIn: aLineInterval clip: aClipRectangle on: aCanvas [
	"The stacked area chart: the stretches of the visible frames, filled with the color of their entity without any outline (they are pieces of the continuous bands, same colors as the rectangles), then the continuous contour of each boundary (one thin polyline per level, only the visible segments), then the accent of the emphasized frames. Same binary searches as the rectangles."

	| shape offset top bottom accented |
	shape := self smoothing ifNil: [ ^ self ].
	offset := self smoothedOffset.
	top := aClipRectangle top - offset y.
	bottom := aClipRectangle bottom - offset y.
	accented := OrderedCollection new.
	self visibleFramesIn: aLineInterval do: [ :each :first :last |
			(shape areaOf: each) ifNotNil: [ :area |
					((area bounds translateBy: offset) intersects: aClipRectangle)
						ifTrue: [
								self drawArea: area offset: offset on: aCanvas.
								(self isAccented: each) ifTrue: [ accented add: area ] ] ] ].
	1 to: shape columnCount do: [ :level |
			(shape strokesOf: level from: top to: bottom) do: [ :each |
				self drawStroke: each offset: offset on: aCanvas ] ].
	accented do: [ :area |
			aCanvas
				drawPolygon: (area pointsTranslatedBy: offset)
				color: Color transparent
				borderWidth: 2
				borderColor: self accentColor ]
]

{ #category : 'smoothing' }
MMCFlameRuler >> drawStroke: aPolyline offset: anOffset on: aCanvas [
	"A thin continuous line through aPolyline (a boundary between two levels), open: the path goes there and back so that the antialiased border is one stroke."

	| points |
	aPolyline size < 2 ifTrue: [ ^ self ].
	points := aPolyline collect: [ :each | each + anOffset ].
	aCanvas
		drawPolygon: points , points reversed allButFirst allButLast
		color: Color transparent
		borderWidth: 1
		borderColor: (Color black alpha: 0.35)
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

{ #category : 'events' }
MMCFlameRuler >> frameAtPoint: aPoint [
	"Answer the frame under aPoint (screen coordinates), or nil: the one of the column of the point covering its line, the one starting last (the top one). Binary search, whatever the number of frames. Smoothed: the frame whose polygon contains the point (see #smoothedFrameAtPoint:)."

	| column data line frames firsts lasts low high i |
	layout ifNil: [ ^ nil ].
	self smoothed ifTrue: [ ^ self smoothedFrameAtPoint: aPoint ].
	column := aPoint x - self bounds left - self horizontalPadding
	          // self columnWidth + 1.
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
	^ (low >= 1 and: [ (lasts at: low) >= line ])
		  ifTrue: [ frames at: low ]
		  ifFalse: [ nil ]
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
	smoothing := nil.
	smoothingRanges := nil.
	self changed.
	self paragraphProvider ifNotNil: [ :provider | provider manageLayout ]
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
	"The name drawn on the color of its rectangle, then turned (read from the bottom to the top). The text is drawn on the opaque color to be smoothed. Cached (the cache is dropped when the font changes)."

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
	"Index of the first paragraph line whose bottom (coordinates of the paragraph) is not above aNumber (binary search); the number of lines + 1 when there is none. The text must be laid out."

	| low high middle |
	low := 1.
	high := spansLines size + 1.
	[ low < high ] whileTrue: [
			middle := low + high // 2.
			(spansLines at: middle) bottom < aNumber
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

{ #category : 'events' }
MMCFlameRuler >> mouseDown: anEvent [
	"On the handle: start the drag (the mouse is captured) or, at a double click, give back the default share. On a rectangle: select its entity."

	| frame now |
	(self isOverResizeHandle: anEvent position) ifTrue: [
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
			self showResizeCursorOn: anEvent hand.
			^ self ].
	(layout isNil or: [ selectionAction isNil ]) ifTrue: [ ^ self ].
	frame := self frameAtPoint: anEvent position.
	(frame notNil and: [ frame entity notNil ]) ifTrue: [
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
	"While the handle is dragged (even outside of it: the mouse is captured) resize; else the cursor follows the handle."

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
	"End of the drag: the mouse is released."

	dragging := false.
	grabOffset := nil.
	anEvent hand mouseFocus == self ifTrue: [
		anEvent hand releaseMouseFocus: self ].
	(self isOverResizeHandle: anEvent position) ifFalse: [
		self restoreCursorOn: anEvent hand ]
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

{ #category : 'handle' }
MMCFlameRuler >> resizeHandleBounds [
	"The rectangle (world coordinates) of the handle: a vertical band at the left edge of the ruler, between the text and the rectangles, as high as the ruler."

	^ self bounds topLeft extent: self handleWidth @ self bounds height
]

{ #category : 'handle' }
MMCFlameRuler >> resizeTo: aPoint [
	"Move the handle under aPoint (world coordinates): the diagram gets the share of the widget on the right of aPoint (bounded; the text keeps at least 150 px). During a drag, the point of the handle grabbed by the mouse stays under it (no jump at the first move). Only the ruler and the text are laid out again. Nothing before the first layout."

	widgetBounds ifNil: [ ^ self ].
	self flameFraction: (MMCFlameLayout
			 fractionForHandleX: aPoint x - (grabOffset ifNil: [ 0 ])
			 widgetLeft: widgetBounds left
			 widgetRight: widgetBounds right
			 textMinimum: (MMCFontMetrics scaled: 150))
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

{ #category : 'handle' }
MMCFlameRuler >> showResizeCursorOn: aHand [
	"The horizontal resize cursor while the mouse is over the handle (or while it is dragged)."

	aHand showTemporaryCursor: (Cursor resizeForEdge: #left)
]

{ #category : 'accessing' }
MMCFlameRuler >> side [
	"The diagram is on the right of the text."

	^ #right
]

{ #category : 'smoothing' }
MMCFlameRuler >> smoothed [
	"Whether the diagram is smoothed: a stacked area chart (oblique borders, see MMCFlameSmoothing) instead of one rectangle per frame (false by default)."

	^ smoothed == true
]

{ #category : 'smoothing' }
MMCFlameRuler >> smoothed: aBoolean [
	"Show the smoothed diagram (true) or the rectangles (false); redrawn at once. The polygons are computed on demand and kept (see #smoothing)."

	smoothed = aBoolean ifTrue: [ ^ self ].
	smoothed := aBoolean.
	self changed
]

{ #category : 'smoothing' }
MMCFlameRuler >> smoothedFrameAtPoint: aPoint [
	"The frame whose polygon contains aPoint (screen coordinates), nil elsewhere or while the text is not laid out."

	self currentSpans ifNil: [ ^ nil ].
	^ (self smoothing ifNil: [ ^ nil ]) frameAt:
		  aPoint - self smoothedOffset
]

{ #category : 'smoothing' }
MMCFlameRuler >> smoothedOffset [
	"Translation from the coordinates of the smoothed diagram to the ones of the screen."

	^ self bounds left + self horizontalPadding @ self scrollShift y
]

{ #category : 'smoothing' }
MMCFlameRuler >> smoothing [
	"The pure geometry (MMCFlameSmoothing) of the smoothed diagram, in the coordinates of the paragraph (no scroll). Computed once: kept while the lines of the text (see #frameRanges), the layout and the width of the columns stay the same. Nil while the text is not laid out."

	| tops bottoms |
	self frameRanges ifNil: [ ^ nil ].
	(smoothing notNil and: [
			 smoothingRanges == ranges and: [
				 smoothing columnWidth = self columnWidth ] ]) ifTrue: [
		^ smoothing ].
	tops := spansLines collect: [ :each | each top ].
	bottoms := spansLines collect: [ :each | each bottom ].
	smoothingRanges := ranges.
	^ smoothing := MMCFlameSmoothing
		               frames: self frames
		               ranges: ranges
		               columnCount: self columnCount
		               lineTops: tops
		               lineBottoms: bottoms
		               columnWidth: self columnWidth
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
	"Answer the tooltip of the rectangle under aPoint (screen coordinates): name, type, lines, interval, characters, depth, leaf; nil elsewhere. The depth is 1-based, like the HTML export: 1 for the outermost column."

	| frame |
	frame := self frameAtPoint: aPoint.
	frame ifNil: [ ^ nil ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: (self nameOfEntity: frame entity);
				  nextPutAll: ' (';
				  nextPutAll: (self typeNameOfEntity: frame entity);
				  nextPut: $);
				  lf;
				  nextPutAll: 'Lines ';
				  print: frame firstLine;
				  nextPutAll: '-';
				  print: frame lastLine;
				  lf;
				  nextPutAll: 'Interval ';
				  print: frame interval first;
				  nextPutAll: '-';
				  print: frame interval last;
				  nextPutAll: ', ';
				  print: frame characterCount;
				  nextPutAll: ' characters';
				  lf;
				  nextPutAll: 'Depth ';
				  print: frame depth;
				  nextPutAll: ', leaf: ';
				  nextPutAll: (frame isLeaf
						   ifTrue: [ 'yes' ]
						   ifFalse: [ 'no' ]) ]
]

{ #category : 'accessing' }
MMCFlameRuler >> typeNameBlock: aBlock [
	"aBlock answers the type name of an entity."

	typeNameBlock := aBlock
]

{ #category : 'events' }
MMCFlameRuler >> typeNameOfEntity: anEntity [

	anEntity ifNil: [ ^ '?' ].
	^ [
		  (typeNameBlock ifNil: [
			   [ :each | MMCTypeName ofClass: each class ] ]) value: anEntity ]
		  on: Error
		  do: [ :error | anEntity class name ]
]

{ #category : 'alignment' }
MMCFlameRuler >> verticalSeparatorBounds [
	"The separator is on the left edge of the diagram (the text is on its left)."

	| bnds |
	bnds := self bounds.
	^ bnds topLeft corner: bnds bottomLeft + (1 @ 0)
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
		  ((self lineIndexBelow: aRectangle bottom - shift + 1) min:
			   spansLines size)
]

{ #category : 'layout' }
MMCFlameRuler >> wantsBalloon [
	"Only ask for a balloon when there is something to say under the mouse."

	^ self balloonText isNotNil
]
