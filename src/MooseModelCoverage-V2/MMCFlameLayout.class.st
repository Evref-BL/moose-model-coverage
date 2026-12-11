"
The frames of the flame diagram of a file (see MMCFlameFrame): one per region, one column per nesting level (non nested regions share their column), counted in lines of the file. Computed from a MMCLayerProfile and a position to line block; no pixel, no morph: the view (MMCFlameRuler) maps lines to pixels. Frames are sorted by column, then by first line.

SUB SLOTS (frames sharing a line). Frames of one column that share a line form a GROUP (a cluster: frames linked by overlapping lines; computed per column, sorted by first line then first character, one sweep). The frames of a group stay in their column (same horizontal extent, same depth); they are distributed along the LINE AXIS (vertically), in the order of the text. Rule: a line covered by k frames of the column is cut into k equal slices, the frame that comes first in the text (smallest first character) taking the top one. Frames of one column are not nested, so a frame can only share its first and/or its last line (the lines in between are its own): a frame therefore has two slices, one in its first line (firstLineSlot of firstLineCount) and one in its last line (lastLineSlot of lastLineCount), each 0 of 1 (the whole line) when the frame is alone on that line. A multi-line frame stays ONE rectangle: its top is the top of its box in the slice of its first line, its bottom the bottom of its box in the slice of its last line. Because slices follow the text order on every shared line, a frame that ends on a line is always above the frames that start on it, and no two boxes of a column overlap. Every box is drawn 10 % thinner than its slice (90 %, at least one pixel, centred in the slice), hence centred on the line for a frame alone. The group is enclosed by a decorative dashed rounded outline (the whole column from groupFirstLine to groupLastLine, never a target of the mouse). Mirroring only reverses the columns: the slices are not affected. subSlot and subSlotCount (the lane of the frame and the number of lanes of its group, first-fit sweep) are informative only; the geometry does not use them. The pure geometry is on the class side: subBoxTopOf:height:slot:count:, subBoxBottomOf:height:slot:count:, groupOutlineBoundsLeft:width:firstLineTop:lastLineBottom:, groupOutlineDashesOf:.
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

{ #category : 'geometry' }
MMCFlameLayout class >> boxHeightOfSlice: aSliceHeight [
	"Pure. The height of a box in a slice of aSliceHeight pixels: 90 % of it (the box is 10 % thinner than its slice, the margin of 5 % each side stays free), at least one pixel and at most the slice."

	^ (aSliceHeight * 9 // 10 max: 1) min: (aSliceHeight max: 1)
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

{ #category : 'geometry' }
MMCFlameLayout class >> groupOutlineBoundsLeft: aLeft width: aWidth firstLineTop: aTop lastLineBottom: aBottom [
	"Pure. The rectangle of the dashed outline of a group: the whole box of its column from the top of its first line to the bottom of its last line (the full line band, so the margin freed by the 10 % thinner boxes shows it). Decorative: never a target of the mouse."

	^ aLeft @ aTop corner:
		  aLeft + (aWidth max: 1) @ (aBottom max: aTop + 1)
]

{ #category : 'geometry' }
MMCFlameLayout class >> groupOutlineDashesOf: aRectangle [
	"Pure. The one pixel wide dashes (3 pixels on, 2 off) of the rounded outline of aRectangle, as rectangles to fill: the four sides cut short by the radius of the corners (3 pixels, less in a small rectangle), and the pixels of the four rounded corners."

	| dashes l t r b radius |
	dashes := OrderedCollection new.
	l := aRectangle left.
	t := aRectangle top.
	r := aRectangle right - 1.
	b := aRectangle bottom - 1.
	radius := ((3 min: aRectangle width // 2 - 1) min:
		           aRectangle height // 2 - 1) max: 0.
	(l + radius to: r - radius by: 5) do: [ :x |
			| end |
			end := x + 3 min: r - radius + 1.
			dashes add: (x @ t corner: end @ (t + 1)).
			dashes add: (x @ b corner: end @ (b + 1)) ].
	(t + radius to: b - radius by: 5) do: [ :y |
			| end |
			end := y + 3 min: b - radius + 1.
			dashes add: (l @ y corner: l + 1 @ end).
			dashes add: (r @ y corner: r + 1 @ end) ].
	0 to: radius - 1 do: [ :i |
			dashes add: (l + i @ (t + radius - 1 - i) extent: 1 @ 1).
			dashes add: (r - i @ (t + radius - 1 - i) extent: 1 @ 1).
			dashes add: (l + i @ (b - radius + 1 + i) extent: 1 @ 1).
			dashes add: (r - i @ (b - radius + 1 + i) extent: 1 @ 1) ].
	^ dashes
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

{ #category : 'geometry' }
MMCFlameLayout class >> sliceTopOf: aLineTop height: aLineHeight slot: aSlot count: aCount [
	"Pure. The top y of the slice aSlot (0-based, 0 on top, in the order of the text) of the line [aLineTop, aLineTop + aLineHeight) cut into aCount equal slices (integer maths: the slices tile the line exactly)."

	^ aLineTop + (aLineHeight * aSlot // aCount)
]

{ #category : 'geometry' }
MMCFlameLayout class >> subBoxBottomOf: aLineTop height: aLineHeight slot: aSlot count: aCount [
	"Pure. The bottom y (excluded) of the box of the slice, see #subBoxTopOf:height:slot:count:. At least one pixel below its top."

	| sliceHeight |
	sliceHeight := (self
		                sliceTopOf: aLineTop
		                height: aLineHeight
		                slot: aSlot + 1
		                count: aCount) - (self
		                sliceTopOf: aLineTop
		                height: aLineHeight
		                slot: aSlot
		                count: aCount).
	^ (self
		   subBoxTopOf: aLineTop
		   height: aLineHeight
		   slot: aSlot
		   count: aCount) + (self boxHeightOfSlice: sliceHeight)
]

{ #category : 'geometry' }
MMCFlameLayout class >> subBoxTopOf: aLineTop height: aLineHeight slot: aSlot count: aCount [
	"Pure. The top y of the box of the slice aSlot of the line [aLineTop, aLineTop + aLineHeight) cut into aCount slices (aCount = 1: the frame is alone on the line): 90 % of the slice, centred in it, so the box of a frame alone is centred on the line and the line keeps its margin of 5 % each side. The slices of one line are in the order of the text, whatever the mirroring: only the columns are mirrored."

	| sliceTop sliceHeight |
	sliceTop := self
		            sliceTopOf: aLineTop
		            height: aLineHeight
		            slot: aSlot
		            count: aCount.
	sliceHeight := (self
		                sliceTopOf: aLineTop
		                height: aLineHeight
		                slot: aSlot + 1
		                count: aCount) - sliceTop.
	^ sliceTop
	  + (sliceHeight - (self boxHeightOfSlice: sliceHeight) // 2)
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

{ #category : 'private' }
MMCFlameLayout >> closeSubSlotCluster: aCollection count: anInteger [
	"Every frame of the cluster (given in the order of the text) is cut into anInteger lanes. A cluster of two frames or more is a group: its frames learn the lines it encloses and their slice in their first and in their last line (see the class comment): on a line shared by k frames, the frame takes the slice rank of k, rank being its position among the frames covering the line in the order of the text. Difference arrays over the lines of the cluster: linear in the frames and the lines of the cluster."

	| first last cover endedBefore |
	aCollection do: [ :each | each subSlotCount: (anInteger max: 1) ].
	aCollection size < 2 ifTrue: [ ^ self ].
	first := aCollection
		         inject: aCollection first firstLine
		         into: [ :min :each | min min: each firstLine ].
	last := aCollection
		        inject: aCollection first lastLine
		        into: [ :max :each | max max: each lastLine ].
	"cover at i: frames covering the line first + i - 1; endedBefore at i: frames ending before that line."
	cover := Array new: last - first + 2 withAll: 0.
	endedBefore := Array new: last - first + 2 withAll: 0.
	aCollection do: [ :each |
			cover
				at: each firstLine - first + 1
				put: (cover at: each firstLine - first + 1) + 1.
			cover
				at: each lastLine - first + 2
				put: (cover at: each lastLine - first + 2) - 1.
			endedBefore
				at: each lastLine - first + 2
				put: (endedBefore at: each lastLine - first + 2) + 1 ].
	2 to: cover size do: [ :i |
			cover at: i put: (cover at: i) + (cover at: i - 1).
			endedBefore
				at: i
				put: (endedBefore at: i) + (endedBefore at: i - 1) ].
	aCollection withIndexDo: [ :each :index |
			| countFirst countLast |
			countFirst := cover at: each firstLine - first + 1.
			countLast := cover at: each lastLine - first + 1.
			each
				setFirstLineSlot:
					((index - 1 - (endedBefore at: each firstLine - first + 1) min:
						  countFirst - 1) max: 0)
				count: countFirst.
			each
				setLastLineSlot:
					((index - 1 - (endedBefore at: each lastLine - first + 1) min:
						  countLast - 1) max: 0)
				count: countLast.
			each setGroupFirstLine: first lastLine: last ]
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

{ #category : 'private' }
MMCFlameLayout >> computeSubSlotsOfColumn: aCollection [
	"See #computeSubSlotsOfFrames:."

	| sorted slotEnds cluster clusterEnd |
	aCollection size < 2 ifTrue: [ ^ self ].
	sorted := aCollection asArray sort: [ :a :b |
			          a firstLine < b firstLine or: [
				          a firstLine = b firstLine and: [
					          a interval first <= b interval first ] ] ].
	slotEnds := OrderedCollection new.
	cluster := OrderedCollection new.
	clusterEnd := 0.
	sorted do: [ :each |
			| slot |
			each firstLine > clusterEnd ifTrue: [
					self closeSubSlotCluster: cluster count: slotEnds size.
					cluster := OrderedCollection new.
					slotEnds := OrderedCollection new ].
			slot := slotEnds
				        detectIndex: [ :end | end < each firstLine ]
				        ifNone: [
						        slotEnds add: 0.
						        slotEnds size ].
			slotEnds at: slot put: each lastLine.
			each subSlot: slot - 1.
			cluster add: each.
			clusterEnd := cluster size = 1
				              ifTrue: [ each lastLine ]
				              ifFalse: [ clusterEnd max: each lastLine ] ].
	self closeSubSlotCluster: cluster count: slotEnds size
]

{ #category : 'private' }
MMCFlameLayout >> computeSubSlotsOfFrames: someFrames [
	"Cut the lines shared by the frames of each column into slices (see the class comment). Per column (sort by first line then first character, then one sweep): the frames are grouped in clusters of frames linked by overlapping lines (inclusive spans: two frames touching on a line overlap). In a cluster a frame takes the smallest sub slot not used by an earlier frame of the cluster whose lines overlap its own; the count of every frame of the cluster is the number of slots the cluster uses (the largest number of frames of the cluster covering one line), so that slot < count and the boxes of overlapping frames are disjoint. A frame alone keeps slot 0 of 1. Near linear: a sort and a sweep per column."

	| columns |
	columns := (1 to: columnCount) collect: [ :each |
		           OrderedCollection new ].
	someFrames do: [ :each | (columns at: each column) add: each ].
	columns do: [ :inColumn | self computeSubSlotsOfColumn: inColumn ]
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
		          lineOf: aBlock.
	self computeSubSlotsOfFrames: frames
]
