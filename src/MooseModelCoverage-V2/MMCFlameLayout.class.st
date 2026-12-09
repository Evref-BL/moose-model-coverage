"
The frames of the flame diagram of a file (see MMCFlameFrame): one per region, one column per nesting level (non nested regions share their column), counted in lines of the file. Computed from a MMCLayerProfile and a position to line block; no pixel, no morph: the view (MMCFlameRuler) maps lines to pixels. Frames are sorted by column, then by first line.
"
Class {
	#name : 'MMCFlameLayout',
	#superclass : 'Object',
	#instVars : [
		'frames',
		'columnCount',
		'lineCount',
		'byEntity',
		'byLine'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'metrics' }
MMCFlameLayout class >> boundedFraction: aNumber [
	"aNumber (nil: the default) kept between the minimum and the maximum fraction."

	^ ((aNumber ifNil: [ self defaultFraction ]) max:
		   self minimumFraction) min: self maximumFraction
]

{ #category : 'mirroring' }
MMCFlameLayout class >> columnAtX: anX width: aWidth padding: aPadding from: aLeft right: aRight mirrored: aBoolean [
	"Pure. The inverse of #leftOfColumn:width:padding:from:right:mirrored: : the column (1 based, not bounded: 0 or less, or beyond the last one, when outside of the columns) whose box [left, left + aWidth) contains anX. Holds in both modes: for every column c and x in its box, answers c."

	^ aBoolean
		  ifTrue: [ (aRight - aPadding - anX / aWidth) ceiling ]
		  ifFalse: [ anX - aLeft - aPadding // aWidth + 1 ]
]

{ #category : 'metrics' }
MMCFlameLayout class >> columnWidthFor: totalWidth columns: columnCount minimum: minWidth maximum: maxWidth [
	"Width of a column when columnCount columns share totalWidth pixels: an equal share, never under minWidth (readable names) nor over maxWidth (no huge rectangles: the room left is empty). Pure computation."

	columnCount < 1 ifTrue: [ ^ minWidth ].
	^ (totalWidth // columnCount max: minWidth) min:
		  (maxWidth max: minWidth)
]

{ #category : 'metrics' }
MMCFlameLayout class >> defaultColumnWidth [
	"Default width of a column in pixels (about 13 at a font of 17 px: a third of what it was): a thin strip, compact; the names are written vertically only when the user widens the columns (see #minimumNameColumnWidthForFontHeight:), the tooltip tells everything. Follows the font (see MMCFontMetrics class>>scaled:)."

	^ MMCFontMetrics scaled: 13
]

{ #category : 'metrics' }
MMCFlameLayout class >> defaultFraction [
	"Default share of the width given to the diagram."

	^ 0.65
]

{ #category : 'geometry' }
MMCFlameLayout class >> effectiveFraction: aNumberOrNil [
	"nil (automatic: the natural width of the ruler) is kept as is, any other value is an explicit fraction bounded between the minimum and the maximum. Pure computation."

	^ aNumberOrNil ifNotNil: [ self boundedFraction: aNumberOrNil ]
]

{ #category : 'instance creation' }
MMCFlameLayout class >> for: aGeometry [
	"The flame layout of the regions of a MMCLayerGeometry (same lines)."

	^ self
		  profile: aGeometry profile
		  lineCount: aGeometry lineCount
		  lineOf: [ :position | aGeometry lineOfPosition: position ]
]

{ #category : 'metrics' }
MMCFlameLayout class >> fractionForHandleX: x widgetLeft: l widgetRight: r [
	"Fraction of the width of the widget [l, r] given to the diagram when its handle is at x (the diagram is on the right of the handle): (r - x) / (r - l), bounded. Pure computation."

	^ self
		  fractionForHandleX: x
		  widgetLeft: l
		  widgetRight: r
		  textMinimum: 0
]

{ #category : 'metrics' }
MMCFlameLayout class >> fractionForHandleX: x widgetLeft: l widgetRight: r textMinimum: textMinimum [
	"Same as #fractionForHandleX:widgetLeft:widgetRight:, but the text on the left of the handle keeps at least textMinimum pixels (as long as the minimum fraction allows it). Pure computation."

	| width fraction |
	width := r - l.
	width <= 0 ifTrue: [ ^ self defaultFraction ].
	fraction := r - x / width.
	fraction := fraction min: width - textMinimum / width.
	^ self boundedFraction: fraction
]

{ #category : 'mirroring' }
MMCFlameLayout class >> handleFractionForX: x widgetLeft: l widgetRight: r textMinimum: textMinimum mirrored: aBoolean [
	"Pure. The fraction of the widget given to the ruler when the edge of the ruler nearest the text is at x (the handle). Normal mode: the ruler is on the right of x (see #fractionForHandleX:widgetLeft:widgetRight:textMinimum:). Mirrored mode: it is on the left of x, the text on the right keeping at least textMinimum pixels."

	| width fraction |
	aBoolean ifFalse: [
			^ self
				  fractionForHandleX: x
				  widgetLeft: l
				  widgetRight: r
				  textMinimum: textMinimum ].
	width := r - l.
	width <= 0 ifTrue: [ ^ self defaultFraction ].
	fraction := x - l / width.
	fraction := fraction min: width - textMinimum / width.
	^ self boundedFraction: fraction
]

{ #category : 'mirroring' }
MMCFlameLayout class >> leftOfColumn: aColumn width: aWidth padding: aPadding from: aLeft right: aRight mirrored: aBoolean [
	"Pure. The left x of the box of the column aColumn (1 based, 1 is the one nearest the text). Normal mode (the text is on the left of the ruler spanning aLeft to aRight): the columns start aPadding after aLeft and go to the right. Mirrored mode (the text is on the right of the ruler): the same columns, mirror image, start aPadding before aRight and go to the left. The box of a column is [left, left + aWidth)."

	^ aBoolean
		  ifTrue: [ aRight - aPadding - (aColumn * aWidth) ]
		  ifFalse: [ aLeft + aPadding + (aColumn - 1 * aWidth) ]
]

{ #category : 'metrics' }
MMCFlameLayout class >> maximumColumnWidth [
	"Widest column: three times the default width (about the former default width), whatever the share of the width given to the diagram: few columns never give huge rectangles."

	^ self defaultColumnWidth * 3
]

{ #category : 'metrics' }
MMCFlameLayout class >> maximumFraction [
	"Largest share of the width given to the diagram."

	^ 0.85
]

{ #category : 'metrics' }
MMCFlameLayout class >> minimumColumnWidth [
	"Narrowest column: half the default width (never under 4 pixels, so that a column stays visible and clickable)."

	^ self defaultColumnWidth // 2 max: 4
]

{ #category : 'metrics' }
MMCFlameLayout class >> minimumFraction [
	"Smallest share of the width given to the diagram: small, so that the handle can be dragged around the natural width of the (thin) columns, which is a few percent of the width (the ruler is never narrower than its columns need, see #rulerWidthFor:fraction:columns:columnMinimum:textMinimum:chrome:)."

	^ 0.05
]

{ #category : 'metrics' }
MMCFlameLayout class >> minimumNameColumnWidthForFontHeight: aHeight [
	"Narrowest column where the vertical name of an entity is written: the height of the font (the text is turned) and two pixels. Narrower columns have no name (see the tooltip)."

	^ aHeight + 2
]

{ #category : 'geometry' }
MMCFlameLayout class >> naturalRulerWidthFor: columnCount columnWidth: aWidth handle: handleWidth padding: padding [
	"Natural width of the ruler: its columns at aWidth, the handle and the padding. Pure computation."

	^ columnCount * aWidth + handleWidth + padding
]

{ #category : 'instance creation' }
MMCFlameLayout class >> profile: aProfile lineCount: anInteger lineOf: aBlock [
	"aBlock answers the 1-based line of a character position."

	^ self basicNew
		  setProfile: aProfile lineCount: anInteger lineOf: aBlock;
		  yourself
]

{ #category : 'metrics' }
MMCFlameLayout class >> rulerWidthFor: totalWidth fraction: aFraction columns: columnCount columnMinimum: minWidth textMinimum: textMinimum chrome: chromeWidth [
	"Width of the ruler (diagram) in a widget of totalWidth pixels. With a nil fraction (automatic): its natural width, the columns at their default width plus chromeWidth (handle and padding). With an explicit one: the bounded fraction of the width. In both cases the text keeps at least textMinimum pixels, but the ruler is never less than what the columns need at their minimum width (plus chromeWidth). Pure computation."

	| wanted |
	wanted := (self effectiveFraction: aFraction)
		          ifNil: [
				          self
					          naturalRulerWidthFor: columnCount
					          columnWidth: self defaultColumnWidth
					          handle: chromeWidth
					          padding: 0 ]
		          ifNotNil: [ :fraction | (totalWidth * fraction) rounded ].
	wanted := wanted min: totalWidth - textMinimum.
	^ wanted max: columnCount * minWidth + chromeWidth
]

{ #category : 'accessing' }
MMCFlameLayout >> byEntity [

	^ byEntity ifNil: [
			  byEntity := IdentityDictionary new.
			  frames do: [ :each |
					  each entity ifNotNil: [ :entity |
						  (byEntity at: entity ifAbsentPut: [ OrderedCollection new ])
							  add: each ] ].
			  byEntity ]
]

{ #category : 'accessing' }
MMCFlameLayout >> byLine [

	^ byLine ifNil: [ byLine := self computeFramesByLine ]
]

{ #category : 'private' }
MMCFlameLayout >> clampLine: anInteger [

	^ ((anInteger ifNil: [ 1 ]) max: 1) min: lineCount
]

{ #category : 'accessing' }
MMCFlameLayout >> columnCount [
	"Number of columns: the deepest nesting level."

	^ columnCount
]

{ #category : 'private' }
MMCFlameLayout >> computeFramesByLine [
	"Answer an Array of the frames covering each line, sorted from the bottom to the top: by column, then (same column, regions touching on a line) the one starting first, the one starting last being on top."

	| result |
	result := Array new: lineCount withAll: #(  ).
	frames do: [ :frame |
			frame firstLine to: frame lastLine do: [ :line |
			result at: line put: (result at: line) , { frame } ] ].
	^ result collect: [ :each |
			  each asSortedCollection: [ :a :b |
					  a column < b column or: [
							  a column = b column and: [
									  a firstLine < b firstLine or: [
										  a firstLine = b firstLine and: [
											  a characterCount >= b characterCount ] ] ] ] ] ]
]

{ #category : 'private' }
MMCFlameLayout >> computeFramesOf: aProfile lineOf: aBlock [
	"One frame per region, from the line of its first character to the one of its last (at least one line)."

	^ self
		  computeFramesOfBands: aProfile bandRows
		  profile: aProfile
		  lineOf: aBlock
]

{ #category : 'private' }
MMCFlameLayout >> computeFramesOfBands: someBands profile: aProfile lineOf: aBlock [
	"One frame per region of someBands (the bands of aProfile, see MMCLayerProfile>>bandRows, computed once by the caller), from the line of its first character to the one of its last (at least one line)."

	| result |
	result := OrderedCollection new.
	someBands doWithIndex: [ :band :column |
			band do: [ :association |
					| first last |
					first := self clampLine: (aBlock value: association value first).
					last := (self clampLine: (aBlock value: association value last))
						        max: first.
					result add: (MMCFlameFrame new
							 column: column;
							 firstLine: first;
							 lastLine: last;
							 entity: association key entity;
							 region: association key;
							 isLeaf: (aProfile isLeaf: association key);
							 interval: association value;
							 depth: column;
							 yourself) ] ].
	^ result asArray
]

{ #category : 'accessing' }
MMCFlameLayout >> deepestFrameAtLine: aLine [
	"The frame of the deepest column covering aLine, or nil."

	^ (self framesAtLine: aLine)
		  ifEmpty: [ nil ]
		  ifNotEmpty: [ :all | all last ]
]

{ #category : 'accessing' }
MMCFlameLayout >> frameAt: aLine column: aColumn [
	"The frame of column aColumn covering aLine: when two regions of the column touch on that line, the one starting last (on top). Nil when none."

	^ (self framesAtLine: aLine) reverse
		  detect: [ :each | each column = aColumn ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MMCFlameLayout >> frames [
	"All the frames, by column then by first line."

	^ frames
]

{ #category : 'accessing' }
MMCFlameLayout >> framesAtLine: aLine [
	"The frames covering aLine (1-based), from the bottom to the top: by column, then the one starting first."

	(aLine between: 1 and: lineCount) ifFalse: [ ^ #(  ) ].
	^ (self byLine at: aLine) asArray
]

{ #category : 'accessing' }
MMCFlameLayout >> framesInColumn: anInteger [

	^ frames select: [ :each | each column = anInteger ]
]

{ #category : 'accessing' }
MMCFlameLayout >> framesOf: anEntity [
	"The frames of the regions of anEntity."

	^ (self byEntity at: anEntity ifAbsent: [ #(  ) ]) asArray
]

{ #category : 'accessing' }
MMCFlameLayout >> lineCount [

	^ lineCount
]

{ #category : 'private' }
MMCFlameLayout >> setProfile: aProfile lineCount: anInteger lineOf: aBlock [

	| bands |
	lineCount := anInteger max: 1.
	bands := aProfile bandRows.
	columnCount := bands size.
	frames := self
		          computeFramesOfBands: bands
		          profile: aProfile
		          lineOf: aBlock
]
