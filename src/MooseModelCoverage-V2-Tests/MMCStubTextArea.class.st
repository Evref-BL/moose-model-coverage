"
A fixed pitch text area without any widget, to test MMCTintOverlayMorph without World: lineCount lines of charactersPerLine characters (the line break included), 8 pixels per character and 10 per line. It answers as the text area (paragraph, text, bounds, announcer) and as its paragraph (lines, characterBlockForIndex:). Test helper.
"
Class {
	#name : 'MMCStubTextArea',
	#superclass : 'Object',
	#instVars : [
		'charactersPerLine',
		'lineCount',
		'charWidth',
		'lineHeight',
		'lines'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'instance creation' }
MMCStubTextArea class >> lines: aLineCount charactersPerLine: aNumber [
	^ self new setLines: aLineCount charactersPerLine: aNumber
]

{ #category : 'text area' }
MMCStubTextArea >> announcer [ ^ Announcer new
]

{ #category : 'text area' }
MMCStubTextArea >> bounds [
	^ 0 @ 0 corner: charactersPerLine * charWidth @ (lineCount * lineHeight)
]

{ #category : 'accessing' }
MMCStubTextArea >> charWidth [ ^ charWidth
]

{ #category : 'paragraph' }
MMCStubTextArea >> characterBlockForIndex: anIndex [
	"The box of the character anIndex (1-based)."
	| line column |
	line := anIndex - 1 // charactersPerLine.
	column := anIndex - 1 \\ charactersPerLine.
	^ (column * charWidth @ (line * lineHeight))
		  corner: (column + 1 * charWidth) @ (line + 1 * lineHeight)
]

{ #category : 'accessing' }
MMCStubTextArea >> lineCount [ ^ lineCount
]

{ #category : 'accessing' }
MMCStubTextArea >> lineHeight [ ^ lineHeight
]

{ #category : 'accessing' }
MMCStubTextArea >> lines [ ^ lines
]

{ #category : 'text area' }
MMCStubTextArea >> paragraph [ ^ self
]

{ #category : 'initialization' }
MMCStubTextArea >> setLines: aLineCount charactersPerLine: aNumber [
	lineCount := aLineCount.
	charactersPerLine := aNumber.
	charWidth := 8.
	lineHeight := 10.
	lines := (1 to: lineCount) collect: [ :index |
		         MMCStubTextLine new
			         first: index - 1 * charactersPerLine + 1
			         last: index * charactersPerLine
			         top: index - 1 * lineHeight
			         bottom: index * lineHeight
			         left: 0
			         width: charactersPerLine * charWidth;
			         yourself ]
]

{ #category : 'text area' }
MMCStubTextArea >> text [ ^ String new: lineCount * charactersPerLine withAll: $x
]
