"
One rectangle of the flame diagram of a file: the region of an entity, drawn in the column of its nesting level from its first to its last line (a region smaller than a line takes the whole line). Pure data.
"
Class {
	#name : 'MMCFlameFrame',
	#superclass : 'Object',
	#instVars : [
		'column',
		'firstLine',
		'lastLine',
		'entity',
		'region',
		'isLeaf',
		'interval',
		'depth',
		'subSlot',
		'subSlotCount',
		'groupFirstLine',
		'groupLastLine',
		'firstLineSlot',
		'firstLineCount',
		'lastLineSlot',
		'lastLineCount'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'testing' }
MMCFlameFrame >> characterCount [

	^ interval ifNil: [ 0 ] ifNotNil: [ :each | each size ]
]

{ #category : 'accessing' }
MMCFlameFrame >> column [
	"The 1-based column: the nesting level of the region."

	^ column
]

{ #category : 'accessing' }
MMCFlameFrame >> column: anInteger [

	column := anInteger
]

{ #category : 'testing' }
MMCFlameFrame >> containsLine: anInteger [

	^ anInteger between: firstLine and: lastLine
]

{ #category : 'accessing' }
MMCFlameFrame >> depth [

	^ depth
]

{ #category : 'accessing' }
MMCFlameFrame >> depth: anInteger [

	depth := anInteger
]

{ #category : 'accessing' }
MMCFlameFrame >> entity [

	^ entity
]

{ #category : 'accessing' }
MMCFlameFrame >> entity: anEntity [

	entity := anEntity
]

{ #category : 'accessing' }
MMCFlameFrame >> firstLine [

	^ firstLine
]

{ #category : 'accessing' }
MMCFlameFrame >> firstLine: anInteger [

	firstLine := anInteger
]

{ #category : 'accessing' }
MMCFlameFrame >> firstLineCount [
	"The number of frames of the column covering the first line of the frame, itself included: the number of slices of that line (1 when it is alone on it)."

	^ firstLineCount ifNil: [ 1 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> firstLineSlot [
	"The 0-based slice (0 on top, in the order of the text) of the frame in its first line, cut into #firstLineCount equal slices. 0 when the frame is alone on its first line."

	^ firstLineSlot ifNil: [ 0 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> groupFirstLine [
	"The first line of the group of the frame (the frames of its column linked by shared lines), or the first line of the frame when it is alone."

	^ groupFirstLine ifNil: [ firstLine ]
]

{ #category : 'accessing' }
MMCFlameFrame >> groupLastLine [
	"The last line of the group of the frame, or the last line of the frame when it is alone."

	^ groupLastLine ifNil: [ lastLine ]
]

{ #category : 'accessing' }
MMCFlameFrame >> interval [
	"The character interval of the region."

	^ interval
]

{ #category : 'accessing' }
MMCFlameFrame >> interval: anInterval [

	interval := anInterval
]

{ #category : 'accessing' }
MMCFlameFrame >> isGrouped [
	"True when the frame shares a line with another frame of its column (it is drawn within the dashed outline of its group)."

	^ groupFirstLine notNil
]

{ #category : 'accessing' }
MMCFlameFrame >> isLeaf [

	^ isLeaf == true
]

{ #category : 'accessing' }
MMCFlameFrame >> isLeaf: aBoolean [

	isLeaf := aBoolean
]

{ #category : 'accessing' }
MMCFlameFrame >> lastLine [

	^ lastLine
]

{ #category : 'accessing' }
MMCFlameFrame >> lastLine: anInteger [

	lastLine := anInteger
]

{ #category : 'accessing' }
MMCFlameFrame >> lastLineCount [
	"The number of frames of the column covering the last line of the frame, itself included: the number of slices of that line (1 when it is alone on it)."

	^ lastLineCount ifNil: [ 1 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> lastLineSlot [
	"The 0-based slice (0 on top, in the order of the text) of the frame in its last line, cut into #lastLineCount equal slices. 0 when the frame is alone on its last line."

	^ lastLineSlot ifNil: [ 0 ]
]

{ #category : 'testing' }
MMCFlameFrame >> lineCount [
	"Number of lines of the frame."

	^ lastLine - firstLine + 1
]

{ #category : 'testing' }
MMCFlameFrame >> printOn: aStream [

	aStream
		nextPutAll: 'Frame column ';
		print: column;
		nextPutAll: ' lines ';
		print: firstLine;
		nextPutAll: '..';
		print: lastLine
]

{ #category : 'accessing' }
MMCFlameFrame >> region [

	^ region
]

{ #category : 'accessing' }
MMCFlameFrame >> region: aRegion [

	region := aRegion
]

{ #category : 'accessing' }
MMCFlameFrame >> setFirstLineSlot: aSlot count: aCount [
	"The slice of the frame in its first line, among aCount."

	firstLineSlot := aSlot.
	firstLineCount := aCount
]

{ #category : 'accessing' }
MMCFlameFrame >> setGroupFirstLine: aFirstLine lastLine: aLastLine [
	"Make the frame a member of a group enclosing the lines aFirstLine to aLastLine."

	groupFirstLine := aFirstLine.
	groupLastLine := aLastLine
]

{ #category : 'accessing' }
MMCFlameFrame >> setLastLineSlot: aSlot count: aCount [
	"The slice of the frame in its last line, among aCount."

	lastLineSlot := aSlot.
	lastLineCount := aCount
]

{ #category : 'accessing' }
MMCFlameFrame >> sharesFirstLine [
	"True when another frame of the column covers the first line of the frame: its top is then in its slice of that line, otherwise in the whole line."

	^ self firstLineCount > 1
]

{ #category : 'accessing' }
MMCFlameFrame >> sharesLastLine [
	"True when another frame of the column covers the last line of the frame: its bottom is then in its slice of that line, otherwise in the whole line."

	^ self lastLineCount > 1
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlot [
	"The 0-based slot of the frame in its group (see MMCFlameLayout): the lane the sweep gave it, the same for its whole span; 0 when it never shares a line. Informative: the geometry uses the slices of its first and last lines (#firstLineSlot, #lastLineSlot)."

	^ subSlot ifNil: [ 0 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlot: anInteger [

	subSlot := anInteger
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlotCount [
	"The number of slots (lanes) the group of the frame uses (at least 1, greater than subSlot): the largest number of frames of the column covering one line of the group. Informative, see #subSlot."

	^ subSlotCount ifNil: [ 1 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlotCount: anInteger [

	subSlotCount := anInteger
]
