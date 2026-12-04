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
		'depth'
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
