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
		'subSlotCount'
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
MMCFlameFrame >> interval [
	"The character interval of the region."

	^ interval
]

{ #category : 'accessing' }
MMCFlameFrame >> interval: anInterval [

	interval := anInterval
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
MMCFlameFrame >> subSlot [
	"The 0-based place of the frame among the frames of its column that share its lines (left to right in the order of the text); 0 when it never collides."

	^ subSlot ifNil: [ 0 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlot: anInteger [

	subSlot := anInteger
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlotCount [
	"The number of parts the width of the column is cut into for this frame (at least 1, greater than subSlot): the largest number of frames of the column covering one of its lines."

	^ subSlotCount ifNil: [ 1 ]
]

{ #category : 'accessing' }
MMCFlameFrame >> subSlotCount: anInteger [

	subSlotCount := anInteger
]
