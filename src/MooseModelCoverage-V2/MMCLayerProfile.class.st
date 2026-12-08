"
I describe the layered coverage of a text: for each character, the number of entity regions covering it (its depth). I am computed by one sweep over the region boundaries, without any array sized as the text. I answer constant-depth segments, surface and depth metrics, the leaf regions (regions containing no smaller region) and the fine coverage, the union of the leaf regions. I am built from a MMCFileCoverage or directly from regions (for tests and profiles without entities).
"
Class {
	#name : 'MMCLayerProfile',
	#superclass : 'Object',
	#instVars : [
		'fileCoverage',
		'size',
		'text',
		'regions',
		'firsts',
		'lasts',
		'leafFlags',
		'segments',
		'fineSet',
		'coveredSize',
		'totalSurface',
		'maxDepth'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLayerProfile class >> for: aFileCoverage [
	"Answer the profile of the regions of aFileCoverage (nothing when it is unreadable)."

	^ self new
		  setFileCoverage: aFileCoverage
		  regions: (aFileCoverage isReadable
				   ifTrue: [ aFileCoverage regions ]
				   ifFalse: [ #(  ) ])
		  size: aFileCoverage size
		  text: (aFileCoverage isReadable
				   ifTrue: [ aFileCoverage text ]
				   ifFalse: [ nil ]);
		  yourself
]

{ #category : 'instance creation' }
MMCLayerProfile class >> forRegions: aCollection size: anInteger text: optionalString [
	"Answer the profile of aCollection of regions over a text of anInteger characters. optionalString may be nil: the significant metrics are then unavailable."

	^ self new
		  setFileCoverage: nil
		  regions: aCollection
		  size: anInteger
		  text: optionalString;
		  yourself
]

{ #category : 'private' }
MMCLayerProfile >> addSegmentFrom: first to: last depth: anInteger finest: aRegion isFine: aBoolean in: aCollection [
	"Append the segment to aCollection, extending the previous one when it is contiguous and identical in depth, finest region and fineness."

	| previous |
	previous := aCollection isEmpty
		            ifTrue: [ nil ]
		            ifFalse: [ aCollection last ].
	(previous notNil and: [
			 previous interval last + 1 = first and: [
					 previous depth = anInteger and: [
						 previous isFine = aBoolean and: [
							 previous finestRegion == aRegion ] ] ] ]) ifTrue: [
			aCollection removeLast.
			^ aCollection add: (MMCLayerSegment
					   interval: (previous interval first to: last)
					   depth: anInteger
					   finestRegion: aRegion
					   isFine: aBoolean) ].
	^ aCollection add: (MMCLayerSegment
			   interval: (first to: last)
			   depth: anInteger
			   finestRegion: aRegion
			   isFine: aBoolean)
]

{ #category : 'bands' }
MMCLayerProfile >> bandRows [
	"Answer the bands by nesting level: an Array whose element k holds, for the regions of nesting depth k - 1, the associations region -> clamped interval sorted by start then decreasing end. The nesting depth is the one of the file coverage, or is computed locally without it."

	| order levels rows |
	order := (1 to: regions size) asArray sort: [ :a :b |
			         (firsts at: a) < (firsts at: b) or: [
				         (firsts at: a) = (firsts at: b) and: [
					         (lasts at: a) >= (lasts at: b) ] ] ].
	levels := fileCoverage
		          ifNil: [ self localNestingLevelsFor: order ]
		          ifNotNil: [ :coverage |
		          regions collect: [ :each | coverage depthOf: each ] ].
	rows := Array new: (levels isEmpty
			         ifTrue: [ 0 ]
			         ifFalse: [ levels max + 1 ]).
	1 to: rows size do: [ :k | rows at: k put: OrderedCollection new ].
	order do: [ :index |
			(rows at: (levels at: index) + 1) add:
				(regions at: index) -> ((firsts at: index) to: (lasts at: index)) ].
	^ rows collect: [ :each | each asArray ]
]

{ #category : 'private' }
MMCLayerProfile >> computeLeaves [
	"A region is a leaf when no other region of a different interval lies inside it. Sweep the regions by decreasing start, keeping the smallest end among the strictly greater starts, and handle the groups of equal start apart."

	| order minLastAfter i j groupStart groupMin |
	leafFlags := Array new: regions size withAll: true.
	order := (1 to: regions size) asArray.
	order sort: [ :a :b | (firsts at: a) >= (firsts at: b) ].
	minLastAfter := SmallInteger maxVal.
	i := 1.
	[ i <= order size ] whileTrue: [
			groupStart := firsts at: (order at: i).
			j := i.
			groupMin := SmallInteger maxVal.
			[ j <= order size and: [ (firsts at: (order at: j)) = groupStart ] ]
				whileTrue: [
						groupMin := groupMin min: (lasts at: (order at: j)).
						j := j + 1 ].
			i to: j - 1 do: [ :k |
					| index last |
					index := order at: k.
					last := lasts at: index.
					(minLastAfter <= last or: [ groupMin < last ]) ifTrue: [
						leafFlags at: index put: false ] ].
			minLastAfter := minLastAfter min: groupMin.
			i := j ]
]

{ #category : 'private' }
MMCLayerProfile >> computeSegments [
	"Sweep the region boundaries in increasing order: a region is added at its start and removed at its end + 1. Between two boundaries the depth is constant. The finest region comes from a heap purged lazily."

	| n startOrder endOrder si ei depth leafCount active keys finer result position next length last |
	n := regions size.
	startOrder := (1 to: n) asArray sort: [ :a :b |
		              (firsts at: a) <= (firsts at: b) ].
	endOrder := (1 to: n) asArray sort: [ :a :b |
		            (lasts at: a) <= (lasts at: b) ].
	keys := Array new: n.
	finer := [ :a :b |
		         (firsts at: a) ~= (firsts at: b)
			         ifTrue: [ (firsts at: a) > (firsts at: b) ]
			         ifFalse: [
					         (lasts at: a) ~= (lasts at: b)
						         ifTrue: [ (lasts at: a) < (lasts at: b) ]
						         ifFalse: [
								         | keyA keyB |
								         keyA := self entityKeyAt: a in: keys.
								         keyB := self entityKeyAt: b in: keys.
								         keyA = keyB
									         ifTrue: [ a <= b ]
									         ifFalse: [ keyA < keyB ] ] ] ].
	active := Heap sortBlock: finer.
	result := OrderedCollection new.
	totalSurface := 0.
	coveredSize := 0.
	maxDepth := 0.
	si := 1.
	ei := 1.
	depth := 0.
	leafCount := 0.
	[ ei <= n ] whileTrue: [
			position := (lasts at: (endOrder at: ei)) + 1.
			si <= n ifTrue: [
				position := position min: (firsts at: (startOrder at: si)) ].
			[ ei <= n and: [ (lasts at: (endOrder at: ei)) + 1 = position ] ]
				whileTrue: [
						depth := depth - 1.
						(leafFlags at: (endOrder at: ei)) ifTrue: [
							leafCount := leafCount - 1 ].
						ei := ei + 1 ].
			[ si <= n and: [ (firsts at: (startOrder at: si)) = position ] ]
				whileTrue: [
						depth := depth + 1.
						(leafFlags at: (startOrder at: si)) ifTrue: [
							leafCount := leafCount + 1 ].
						active add: (startOrder at: si).
						si := si + 1 ].
			depth > 0 ifTrue: [
					next := ei <= n
						        ifTrue: [ (lasts at: (endOrder at: ei)) + 1 ]
						        ifFalse: [ size + 1 ].
					si <= n ifTrue: [
						next := next min: (firsts at: (startOrder at: si)) ].
					[ (lasts at: active first) < position ] whileTrue: [
						active removeFirst ].
					last := next - 1.
					length := last - position + 1.
					totalSurface := totalSurface + (length * depth).
					coveredSize := coveredSize + length.
					maxDepth := maxDepth max: depth.
					self
						addSegmentFrom: position
						to: last
						depth: depth
						finest: (regions at: active first)
						isFine: leafCount > 0
						in: result ] ].
	segments := result asArray
]

{ #category : 'metrics' }
MMCLayerProfile >> coveredPercentage [
	"Answer the percentage of covered characters, nil for an empty text."

	size = 0 ifTrue: [ ^ nil ].
	^ coveredSize * 100.0 / size
]

{ #category : 'metrics' }
MMCLayerProfile >> coveredSize [
	"Answer the number of characters covered by at least one region."

	^ coveredSize
]

{ #category : 'segments' }
MMCLayerProfile >> depthAt: aPosition [
	"Answer the depth of the character at aPosition, 0 when it is not covered."

	^ (self segmentAt: aPosition)
		  ifNil: [ 0 ]
		  ifNotNil: [ :segment | segment depth ]
]

{ #category : 'private' }
MMCLayerProfile >> entityKeyAt: anIndex in: aCache [
	"Answer the printString of the entity of the region at anIndex, cached in aCache."

	^ (aCache at: anIndex) ifNil: [
		  aCache at: anIndex put: (regions at: anIndex) entity printString ]
]

{ #category : 'fine coverage' }
MMCLayerProfile >> fineCoveredSize [
	"Answer the number of characters of the fine set."

	^ self fineSet size
]

{ #category : 'fine coverage' }
MMCLayerProfile >> finePercentage [
	"Answer the fine covered characters as a Float percentage of the characters, nil for an empty text."

	size = 0 ifTrue: [ ^ nil ].
	^ self fineCoveredSize * 100.0 / size
]

{ #category : 'fine coverage' }
MMCLayerProfile >> fineSet [
	"Answer the characters covered by at least one leaf region (the union of the leaf regions)."

	^ fineSet ifNil: [
			  | ranges |
			  ranges := OrderedCollection new.
			  segments do: [ :each |
					  each isFine ifTrue: [
							  (ranges notEmpty and: [
								   ranges last last + 1 = each interval first ])
								  ifTrue: [
									  ranges
										  at: ranges size
										  put: (ranges last first to: each interval last) ]
								  ifFalse: [
								  ranges add: (each interval first to: each interval last) ] ] ].
			  fineSet := MMCIntervalSet new
				             setRanges: ranges;
				             yourself ]
]

{ #category : 'fine coverage' }
MMCLayerProfile >> fineSignificantCoveredSize [
	"Answer the number of characters of the fine set that are not blank, nil when the text is not available."

	| count |
	text ifNil: [ ^ nil ].
	count := 0.
	self fineSet intervalsDo: [ :each |
			each do: [ :i |
				(text at: i) isSeparator ifFalse: [ count := count + 1 ] ] ].
	^ count
]

{ #category : 'fine coverage' }
MMCLayerProfile >> fineSignificantPercentage [
	"Answer the fine covered significant characters as a Float percentage of the significant characters. Nil when the text is not available or has no significant character."

	| significant |
	significant := self significantSize.
	(significant isNil or: [ significant = 0 ]) ifTrue: [ ^ nil ].
	^ self fineSignificantCoveredSize * 100.0 / significant
]

{ #category : 'regions' }
MMCLayerProfile >> isLeaf: aRegion [
	"Answer whether aRegion (compared by identity) is one of the leaf regions."

	| index |
	index := regions identityIndexOf: aRegion.
	^ index > 0 and: [ leafFlags at: index ]
]

{ #category : 'regions' }
MMCLayerProfile >> leafRegions [
	"Answer the regions that contain no smaller region (regions covering no character are ignored)."

	^ (1 to: regions size)
		  select: [ :i | leafFlags at: i ]
		  thenCollect: [ :i | regions at: i ]
]

{ #category : 'bands' }
MMCLayerProfile >> localNestingLevelsFor: anOrder [
	"Answer an Array giving, for each region, how many regions placed earlier in anOrder (sorted by start then decreasing end) entirely contain it."

	| levels stack |
	levels := Array new: regions size withAll: 0.
	stack := OrderedCollection new.
	anOrder do: [ :index |
			[ stack notEmpty and: [ (lasts at: stack last) < (firsts at: index) ] ]
				whileTrue: [ stack removeLast ].
			levels
				at: index
				put: (stack count: [ :each | (lasts at: each) >= (lasts at: index) ]).
			stack addLast: index ].
	^ levels
]

{ #category : 'metrics' }
MMCLayerProfile >> maxDepth [
	"Answer the greatest depth of a character, 0 without region."

	^ maxDepth
]

{ #category : 'metrics' }
MMCLayerProfile >> meanCoveredDepth [
	"Answer the total surface over the number of covered characters, nil when none is covered."

	coveredSize = 0 ifTrue: [ ^ nil ].
	^ totalSurface / coveredSize asFloat
]

{ #category : 'metrics' }
MMCLayerProfile >> meanDepth [
	"Answer the total surface over the number of characters, nil for an empty text."

	size = 0 ifTrue: [ ^ nil ].
	^ totalSurface / size asFloat
]

{ #category : 'segments' }
MMCLayerProfile >> segmentAt: aPosition [
	"Answer the segment containing aPosition (binary search), nil when the character is not covered."

	| low high middle segment |
	low := 1.
	high := segments size.
	[ low <= high ] whileTrue: [
			middle := low + high // 2.
			segment := segments at: middle.
			aPosition < segment interval first
				ifTrue: [ high := middle - 1 ]
				ifFalse: [
						aPosition > segment interval last
							ifTrue: [ low := middle + 1 ]
							ifFalse: [ ^ segment ] ] ].
	^ nil
]

{ #category : 'accessing' }
MMCLayerProfile >> segments [
	"Answer a copy of the constant-depth segments, in increasing order. The characters of depth 0 have no segment."

	^ segments copy
]

{ #category : 'initialization' }
MMCLayerProfile >> setFileCoverage: aFileCoverageOrNil regions: aCollection size: anInteger text: optionalString [
	"Keep the regions that cover at least one character once clamped to 1 to: anInteger, then compute the profile."

	| keptRegions keptFirsts keptLasts first last |
	fileCoverage := aFileCoverageOrNil.
	size := anInteger.
	text := optionalString.
	keptRegions := OrderedCollection new.
	keptFirsts := OrderedCollection new.
	keptLasts := OrderedCollection new.
	aCollection do: [ :each |
			first := each interval first max: 1.
			last := each interval last min: size.
			first <= last ifTrue: [
					keptRegions add: each.
					keptFirsts add: first.
					keptLasts add: last ] ].
	regions := keptRegions asArray.
	firsts := keptFirsts asArray.
	lasts := keptLasts asArray.
	self computeLeaves.
	self computeSegments
]

{ #category : 'fine coverage' }
MMCLayerProfile >> significantSize [
	"Answer the number of characters that are not blank, nil when the text is not available."

	text ifNil: [ ^ nil ].
	^ text count: [ :each | each isSeparator not ]
]

{ #category : 'accessing' }
MMCLayerProfile >> size [
	"Answer the number of characters of the text."

	^ size
]

{ #category : 'metrics' }
MMCLayerProfile >> totalSurface [
	"Answer the sum over the characters of their depth (the sum of the clamped region lengths)."

	^ totalSurface
]
