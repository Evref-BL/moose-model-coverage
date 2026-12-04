"
The smoothed diagram of the frames of a text: a stacked area chart. The vertical axis is the lines of the text, the horizontal one the cumulated width of the nesting levels (columns). For each line i and level k the presence is 0 or the column width; the cumulated boundary C_k (k = 0 to columnCount) is the polyline through the middles of the lines (linear interpolation between two consecutive lines; the value of the first/last line up to the top/bottom of the text). The band of the level k is the closed region between C_(k-1) and C_k over the whole height: C_k is exactly the right boundary of the band k and the left one of the band k+1 (same points: no hole, no overlap, no seam); the band has a zero thickness where the level is absent. A frame owns the stretch (MMCFlameArea) of its band on its lines, extended to the middle of the neighbour lines where the level is absent (the thickness vanishes there). Pure geometry: no Morph, no font.
"
Class {
	#name : 'MMCFlameSmoothing',
	#superclass : 'Object',
	#instVars : [
		'areas',
		'areaByFrame',
		'columnAreas',
		'lineTops',
		'lineBottoms',
		'columnWidth',
		'columnCount',
		'boundaries',
		'presence',
		'strokes'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCFlameSmoothing class >> frames: aFrameCollection ranges: aDictionary columnCount: aNumber lineTops: tops lineBottoms: bottoms columnWidth: aWidth [
	"The smoothed diagram of aFrameCollection. aDictionary (identity) gives for each frame its first and last lines (first and last answer them: an Array, an Interval) in the lines described by tops and bottoms (the top and the bottom of each line, in the coordinates of the diagram, the lines following each other). The column k is aWidth wide at the left of the sum of the widths of the previous ones."

	^ self new
		  setFrames: aFrameCollection
		  ranges: aDictionary
		  columnCount: aNumber
		  lineTops: tops
		  lineBottoms: bottoms
		  columnWidth: aWidth;
		  yourself
]

{ #category : 'instance creation' }
MMCFlameSmoothing class >> layout: aLayout lineHeight: aHeight columnWidth: aWidth [
	"The smoothed diagram of aLayout, the lines being aHeight high (line i from (i - 1) * aHeight to i * aHeight) and the columns aWidth wide. The frames are put on the lines of the layout."

	| ranges tops bottoms |
	ranges := IdentityDictionary new.
	aLayout frames do: [ :each |
			ranges at: each put: {
					each firstLine.
					each lastLine } ].
	tops := (1 to: aLayout lineCount) collect: [ :i | i - 1 * aHeight ].
	bottoms := (1 to: aLayout lineCount) collect: [ :i | i * aHeight ].
	^ self
		  frames: aLayout frames
		  ranges: ranges
		  columnCount: aLayout columnCount
		  lineTops: tops
		  lineBottoms: bottoms
		  columnWidth: aWidth
]

{ #category : 'hit testing' }
MMCFlameSmoothing >> areaAt: aPoint [
	"The stretch of frame containing aPoint (see #frameAt:), nil when none. The point is in the band of a level (see #levelAt:); on the line of its ordinate the stretch of the level is the one of the frame covering it (on the border between two lines, the one of the line below first: the frame starting last); where the level is absent from this line (the tail of the band, up to the middle of the line) it is the one of the neighbour line on the side of the middle."

	| level line found |
	level := self levelAt: aPoint.
	level ifNil: [ ^ nil ].
	line := self lineAtY: aPoint y.
	(aPoint y = (lineBottoms at: line) and: [ line < lineTops size ])
		ifTrue: [
				found := self areaCoveringLine: line + 1 inLevel: level.
				found ifNotNil: [ ^ found ] ].
	found := self areaCoveringLine: line inLevel: level.
	found ifNil: [
			found := self
				         areaCoveringLine: (aPoint y < (self middleOfLine: line)
						          ifTrue: [ line - 1 ]
						          ifFalse: [ line + 1 ])
				         inLevel: level ].
	^ found
]

{ #category : 'hit testing' }
MMCFlameSmoothing >> areaCoveringLine: aLine inLevel: aLevel [
	"The stretch of the level aLevel covering the line aLine (the last one starting, binary search on the first lines), nil when none."

	| someAreas low high i |
	(aLine between: 1 and: lineTops size) ifFalse: [ ^ nil ].
	someAreas := columnAreas at: aLevel.
	low := 0.
	high := someAreas size.
	[ low < high ] whileTrue: [
			i := low + high + 1 // 2.
			(someAreas at: i) firstLine <= aLine
				ifTrue: [ low := i ]
				ifFalse: [ high := i - 1 ] ].
	^ (low >= 1 and: [ (someAreas at: low) lastLine >= aLine ])
		  ifTrue: [ someAreas at: low ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
MMCFlameSmoothing >> areaOf: aFrame [
	"The polygon of aFrame, nil when it has none."

	^ areaByFrame at: aFrame ifAbsent: [ nil ]
]

{ #category : 'bands' }
MMCFlameSmoothing >> areaOf: aFrame first: a last: b [
	"The stretch of aFrame in its band, on the lines a to b: from the top of the line a to the bottom of the line b (see #extendedTopOf: and #extendedBottomOf: for the tails of the band where its level is absent)."

	| points leftSize |
	points := self
		          clip: (boundaries at: aFrame column)
		          from: (lineTops at: a)
		          to: (lineBottoms at: b).
	leftSize := points size.
	points := points , (self
		           clip: (boundaries at: aFrame column + 1)
		           from: (lineTops at: a)
		           to: (lineBottoms at: b)) reversed.
	^ MMCFlameArea new
		  frame: aFrame;
		  points: points
		  leftCount: leftSize
		  firstLine: a
		  lastLine: b;
		  yourself
]

{ #category : 'accessing' }
MMCFlameSmoothing >> areas [
	"The polygons (MMCFlameArea), one per frame, by column then by first line."

	^ areas
]

{ #category : 'bands' }
MMCFlameSmoothing >> bandPointsOf: aLevel [
	"The polygon of the whole band aLevel, over the whole height of the text (one continuous shape, with a zero thickness where the level is absent)."

	lineTops ifEmpty: [ ^ #(  ) ].
	^ self bandPointsOf: aLevel from: lineTops first to: lineBottoms last
]

{ #category : 'bands' }
MMCFlameSmoothing >> bandPointsOf: aLevel from: aTop to: aBottom [
	"The polygon of the band aLevel (1 to columnCount) between the ordinates aTop and aBottom: the left side (C_(aLevel - 1)) from the top to the bottom, then the right side (C_aLevel) from the bottom to the top. Sides are pieces of the shared boundaries."

	^ (self clip: (boundaries at: aLevel) from: aTop to: aBottom)
	  , (self clip: (boundaries at: aLevel + 1) from: aTop to: aBottom)
			  reversed
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> boundaries [
	"The polylines C_0 to C_columnCount (arrays of points from the top to the bottom of the text); C_0 is the vertical line x = 0."

	^ boundaries
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> boundaryAt: aLevel [
	"The polyline C_aLevel (0 to columnCount): the right boundary of the band aLevel, the left one of the band aLevel + 1."

	^ boundaries at: aLevel + 1
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> boundaryPointsOf: counts [
	"The vertices of the cumulated boundary whose widths (in columns) are counts (one per sample: the line i is the sample i + 1, the samples 1 and lines + 2 repeat the first and the last lines): the top of the text, the middles of the lines, the bottom of the text. The top and the bottom are always kept; a middle is dropped when it is collinear with its two neighbours (constant slope, plateaus included). Between two vertices the abscissa varies linearly."

	| lines candidates points |
	lines := lineTops size.
	lines = 0 ifTrue: [ ^ #(  ) ].
	candidates := OrderedCollection new.
	candidates add: (counts at: 2) * columnWidth @ (lineTops at: 1).
	1 to: lines do: [ :i |
			candidates add:
				(counts at: i + 1) * columnWidth @ (self middleOfLine: i) ].
	candidates add:
		(counts at: lines + 1) * columnWidth @ (lineBottoms at: lines).
	points := OrderedCollection new.
	points add: candidates first.
	2 to: candidates size - 1 do: [ :k |
			| previous point next left right |
			previous := candidates at: k - 1.
			point := candidates at: k.
			next := candidates at: k + 1.
			left := point x - previous x * (next y - point y).
			right := next x - point x * (point y - previous y).
			(left - right) abs <= ((left abs max: right abs) * 1e-12) ifFalse: [
				points add: point ] ].
	points add: candidates last.
	^ points asArray
]

{ #category : 'accessing' }
MMCFlameSmoothing >> bounds [
	"The smallest rectangle containing all the polygons, nil without polygon."

	areas isEmpty ifTrue: [ ^ nil ].
	^ areas
		  inject: areas first bounds
		  into: [ :all :each | all merge: each bounds ]
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> clip: points from: aTop to: aBottom [
	"The part of the polyline points between the ordinates aTop and aBottom (clamped to the polyline): the interpolated end points, and the vertices between them (binary search). The points computed are the ones #xIn:at: gives, so the pieces of a polyline cut at the same ordinate agree exactly."

	| first last a b result i |
	points ifEmpty: [ ^ #(  ) ].
	first := points first y.
	last := points last y.
	a := (aTop max: first) min: last.
	b := (aBottom min: last) max: a.
	result := OrderedCollection new.
	result add: (self xIn: points at: a) @ a.
	i := (self lowerIndexIn: points for: a) + 1.
	[ i <= points size and: [ (points at: i) y < b ] ] whileTrue: [
			result add: (points at: i).
			i := i + 1 ].
	b > a ifTrue: [ result add: (self xIn: points at: b) @ b ].
	^ result asArray
]

{ #category : 'accessing' }
MMCFlameSmoothing >> columnCount [

	^ columnCount
]

{ #category : 'accessing' }
MMCFlameSmoothing >> columnWidth [

	^ columnWidth
]

{ #category : 'bands' }
MMCFlameSmoothing >> computeStrokesOf: aLevel [
	"The pieces of the polyline C_aLevel where the band aLevel is thick (an Array of polylines): the contour is drawn once per boundary, only where it separates something."

	| left right ys runs current |
	left := boundaries at: aLevel.
	right := boundaries at: aLevel + 1.
	ys := ((left collect: [ :each | each y ])
	       , (right collect: [ :each | each y ])) asSet
		      asSortedCollection asArray.
	ys size < 2 ifTrue: [ ^ #(  ) ].
	runs := OrderedCollection new.
	current := OrderedCollection new.
	1 to: ys size - 1 do: [ :j |
			| y0 y1 r0 r1 l0 l1 |
			y0 := ys at: j.
			y1 := ys at: j + 1.
			r0 := self xIn: right at: y0.
			r1 := self xIn: right at: y1.
			l0 := self xIn: left at: y0.
			l1 := self xIn: left at: y1.
			(r0 - l0 > 1.0e-6 or: [ r1 - l1 > 1.0e-6 ])
				ifTrue: [
						current ifEmpty: [ current add: r0 @ y0 ].
						current add: r1 @ y1 ]
				ifFalse: [
						current ifNotEmpty: [
								runs add: current asArray.
								current := OrderedCollection new ] ] ].
	current ifNotEmpty: [ runs add: current asArray ].
	^ runs asArray
]

{ #category : 'initialization' }
MMCFlameSmoothing >> cumulativePresenceOf: someFrames ranges: aDictionary lines: lines [
	"For each column j + 1 (1 to the number of columns + 1) and each sample (the line i is the sample i + 1, the samples 1 and lines + 2 repeat the first and the last lines), the number of columns before j + 1 covering it. The samples are the points where the widths are known: between two of them the widths vary linearly."

	| presence cumulative |
	presence := (1 to: columnCount) collect: [ :each |
		            Array new: lines + 2 withAll: 0 ].
	someFrames do: [ :each |
			| range column |
			range := aDictionary at: each.
			column := presence at: each column.
			(range first max: 1) to: (range last min: lines) do: [ :i |
			column at: i + 1 put: 1 ] ].
	presence do: [ :each |
			each at: 1 put: (each at: 2).
			each at: lines + 2 put: (each at: lines + 1) ].
	cumulative := OrderedCollection new.
	cumulative add: (Array new: lines + 2 withAll: 0).
	presence do: [ :each |
			| previous |
			previous := cumulative last.
			cumulative add:
				((1 to: lines + 2) collect: [ :s |
					 (previous at: s) + (each at: s) ]) ].
	^ cumulative asArray
]

{ #category : 'bands' }
MMCFlameSmoothing >> extendedBottomOf: anArea [
	"The ordinate where the colored stretch of anArea ends: the bottom of its last line, or the middle of the next line when the level is absent from it (see #extendedTopOf:)."

	| line |
	line := anArea lastLine.
	^ (line < lineTops size and: [
		   ((presence at: anArea frame column) at: line + 1) = 0 ])
		  ifTrue: [ self middleOfLine: line + 1 ]
		  ifFalse: [ lineBottoms at: line ]
]

{ #category : 'bands' }
MMCFlameSmoothing >> extendedTopOf: anArea [
	"The ordinate where the colored stretch of anArea starts: the top of its first line, or the middle of the previous line when the level is absent from it (the band is a thin tail between the two, whose thickness vanishes at that middle)."

	| line |
	line := anArea firstLine.
	^ (line > 1 and: [
		   ((presence at: anArea frame column) at: line - 1) = 0 ])
		  ifTrue: [ self middleOfLine: line - 1 ]
		  ifFalse: [ lineTops at: line ]
]

{ #category : 'hit testing' }
MMCFlameSmoothing >> frameAt: aPoint [
	"The frame whose stretch of band contains aPoint (coordinates of the diagram), nil when none (see #areaAt:): the frame of the column k covering the line, k being the level where C_(k-1)(y) <= x <= C_k(y). Binary searches on the lines and on the frames of the column, whatever the number of frames."

	^ (self areaAt: aPoint) ifNotNil: [ :each | each frame ]
]

{ #category : 'hit testing' }
MMCFlameSmoothing >> levelAt: aPoint [
	"The level (1 to columnCount) whose band contains aPoint (coordinates of the diagram, border included), nil when none: out of the text, or in no band (the bands of a zero thickness have no hit). C_(k-1)(y) <= x <= C_k(y) with a thickness above zero; on a boundary shared by two bands, the deepest wins."

	| y x xs |
	lineTops ifEmpty: [ ^ nil ].
	y := aPoint y.
	x := aPoint x.
	(y < lineTops first or: [ y > lineBottoms last ]) ifTrue: [ ^ nil ].
	xs := (0 to: columnCount) collect: [ :level | self xOf: level atY: y ].
	columnCount to: 1 by: -1 do: [ :level |
			| left right |
			left := xs at: level.
			right := xs at: level + 1.
			(right - left > 1.0e-6 and: [ x >= left and: [ x <= right ] ])
				ifTrue: [ ^ level ] ].
	^ nil
]

{ #category : 'accessing' }
MMCFlameSmoothing >> lineAtY: aNumber [
	"Index of the first line whose bottom is not above aNumber (binary search); the number of lines + 1 when there is none."

	| low high middle |
	low := 1.
	high := lineBottoms size + 1.
	[ low < high ] whileTrue: [
			middle := low + high // 2.
			(lineBottoms at: middle) < aNumber
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'accessing' }
MMCFlameSmoothing >> lineCount [

	^ lineTops size
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> lowerIndexIn: points for: y [
	"The index of the last point whose ordinate is not below y (binary search), 0 when none."

	| low high i |
	low := 0.
	high := points size.
	[ low < high ] whileTrue: [
			i := low + high + 1 // 2.
			(points at: i) y <= y
				ifTrue: [ low := i ]
				ifFalse: [ high := i - 1 ] ].
	^ low
]

{ #category : 'initialization' }
MMCFlameSmoothing >> middleOfLine: aLine [
	"The middle of a line; the lines 0 and the last + 1 (padding of the interpolations) are one unit away from the first and the last ones."

	aLine < 1 ifTrue: [ ^ (self middleOfLine: 1) - 1 ].
	aLine > lineTops size ifTrue: [
		^ (self middleOfLine: lineTops size) + 1 ].
	^ (lineTops at: aLine) + (lineBottoms at: aLine) / 2.0
]

{ #category : 'initialization' }
MMCFlameSmoothing >> setFrames: aFrameCollection ranges: aDictionary columnCount: aNumber lineTops: tops lineBottoms: bottoms columnWidth: aWidth [

	| lines usable cumulative |
	lineTops := tops asArray.
	lineBottoms := bottoms asArray.
	columnWidth := aWidth.
	columnCount := aNumber.
	areaByFrame := IdentityDictionary new.
	lines := lineTops size.
	usable := OrderedCollection new.
	aFrameCollection do: [ :each |
			| range |
			range := aDictionary at: each ifAbsent: [ nil ].
			(range notNil and: [
					 (each column between: 1 and: columnCount) and: [
						 (range first max: 1) <= (range last min: lines) ] ]) ifTrue: [
				usable add: each ] ].
	presence := (1 to: columnCount) collect: [ :each |
		            Array new: lines withAll: 0 ].
	usable do: [ :each |
			| range column |
			range := aDictionary at: each.
			column := presence at: each column.
			(range first max: 1) to: (range last min: lines) do: [ :i |
			column at: i put: 1 ] ].
	cumulative := self
		              cumulativePresenceOf: usable
		              ranges: aDictionary
		              lines: lines.
	boundaries := (1 to: columnCount + 1) collect: [ :index |
		              self boundaryPointsOf: (cumulative at: index) ].
	areas := OrderedCollection new.
	usable do: [ :each |
			| range area |
			range := aDictionary at: each.
			area := self
				        areaOf: each
				        first: (range first max: 1)
				        last: (range last min: lines).
			areas add: area.
			areaByFrame at: each put: area ].
	areas := areas asArray.
	columnAreas := (1 to: columnCount) collect: [ :column |
			               ((areas select: [ :each |
				                 each frame column = column ])
				                asSortedCollection: [ :a :b |
						                a firstLine < b firstLine or: [
							                a firstLine = b firstLine and: [
								                a lastLine <= b lastLine ] ] ]) asArray ].
	strokes := (1 to: columnCount) collect: [ :level |
		           self computeStrokesOf: level ]
]

{ #category : 'bands' }
MMCFlameSmoothing >> strokesOf: aLevel [
	"The polylines of the contour of the band aLevel (its right boundary, where the band is thick)."

	^ strokes at: aLevel
]

{ #category : 'bands' }
MMCFlameSmoothing >> strokesOf: aLevel from: aTop to: aBottom [
	"The polylines of strokesOf: aLevel cut between the ordinates aTop and aBottom (binary search on the vertices: only the segments inside are made)."

	| result |
	result := OrderedCollection new.
	(strokes at: aLevel) do: [ :each |
			(each last y >= aTop and: [ each first y <= aBottom ]) ifTrue: [
				result add: (self clip: each from: aTop to: aBottom) ] ].
	^ result asArray
]

{ #category : 'bands' }
MMCFlameSmoothing >> thicknessOf: aLevel atY: y [
	"The width of the band aLevel at the ordinate y (0 where the level is absent)."

	^ (self xOf: aLevel atY: y) - (self xOf: aLevel - 1 atY: y)
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> xIn: points at: y [
	"The abscissa of the polyline points (increasing ordinates) at the ordinate y: linear interpolation; out of the polyline, the value of its first or last point."

	| i a b |
	points ifEmpty: [ ^ 0 ].
	i := self lowerIndexIn: points for: y.
	i = 0 ifTrue: [ ^ points first x ].
	i >= points size ifTrue: [ ^ points last x ].
	a := points at: i.
	b := points at: i + 1.
	(a x = b x or: [ b y = a y ]) ifTrue: [ ^ a x ].
	^ a x + (b x - a x * (y - a y) / (b y - a y))
]

{ #category : 'boundaries' }
MMCFlameSmoothing >> xOf: aLevel atY: y [
	"The abscissa of the cumulated boundary C_aLevel at the ordinate y."

	^ self xIn: (boundaries at: aLevel + 1) at: y
]
