"
Opaque colors per entity type name and nesting depth (0 to 3) for a light or dark theme, readable with the theme text color. Hues avoid red, which is reserved for uncovered zones. A palette is immutable once created: colors are memoized per palette (key: resolved type index, 0 for unknown types, and depth capped to 0..3) and the same Color instance is answered at every call. Callers must not mutate the answered colors (the only sender of colorForSegment:, MMCCoveragePresenter>>buildDecorators, does not).
"
Class {
	#name : 'MMCColorPalette',
	#superclass : 'Object',
	#instVars : [
		'theme',
		'typeNames',
		'colorCache',
		'classColors',
		'colorScheme'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCColorPalette class >> forTypeNames: aCollection theme: aSymbol [
	"Answer a palette for the given type names (order and duplicates do not matter) and theme (#light or #dark)."

	^ self new setTypeNames: aCollection theme: aSymbol
]

{ #category : 'instance creation' }
MMCColorPalette class >> outlineColorForTheme: aTheme [
	"Answer the color of the outline of the selected entity in the text (a 2 px border, transparent inside) for aTheme (#dark, else light). The highlights are translucent (the selected entity too: its fill is no longer a cue), so the outline must contrast with the BACKGROUND of the theme and still show over the coverage and comparison fills: light, a near-black with a blue tint; dark, a near-white with a warm tint (not pure black or white, which would blend with the text). No color scheme override: the schemes only choose the colors of the types."

	^ aTheme == #dark
		  ifTrue: [ Color r: 1 g: 0.97 b: 0.8 ]
		  ifFalse: [ Color r: 0.04 g: 0.04 b: 0.15 ]
]

{ #category : 'instance creation' }
MMCColorPalette class >> themeForBackground: aColor [
	"Answer #dark for a dark background color, #light otherwise."

	^ aColor luminance < 0.4
		  ifTrue: [ #dark ]
		  ifFalse: [ #light ]
]

{ #category : 'accessing' }
MMCColorPalette >> colorForSegment: aSegment [
	"Answer the uncovered color for an uncovered segment, else the color of the type and depth of the segment. The type name only depends on the class of the entity, so the colors are also memoized per entity class and capped depth."

	| levels level |
	aSegment isUncovered ifTrue: [ ^ self uncoveredColor ].
	level := ((aSegment depth ifNil: [ 0 ]) max: 0) min: 3.
	levels := (classColors ifNil: [
		           classColors := IdentityDictionary new ])
		          at: aSegment region entity class
		          ifAbsentPut: [ Array new: 4 ].
	^ (levels at: level + 1) ifNil: [
			  levels
				  at: level + 1
				  put: (self colorForType: aSegment typeName depth: level) ]
]

{ #category : 'accessing' }
MMCColorPalette >> colorForType: aTypeName depth: anInteger [
	"Answer the opaque color of the type at the depth (capped between 0 and 3). When the color scheme has a base color for the type, the color is derived from it; else it is the default color: a neutral grey for an unknown type. Colors are computed once per palette (default: resolved type index and capped depth; override: base color and capped depth) and shared between calls."

	| level index base |
	level := ((anInteger ifNil: [ 0 ]) max: 0) min: 3.
	base := (colorScheme notNil and: [ aTypeName notNil ]) ifTrue: [
		        colorScheme overrideFor: aTypeName ].
	base ifNotNil: [
			^ (colorCache ifNil: [ colorCache := Dictionary new ])
				  at: {
						  base.
						  level }
				  ifAbsentPut: [ self colorOfBase: base level: level ] ].
	index := aTypeName
		         ifNil: [ 0 ]
		         ifNotNil: [ typeNames indexOf: aTypeName ].
	^ (colorCache ifNil: [ colorCache := Dictionary new ])
		  at: index * 4 + level
		  ifAbsentPut: [ self defaultColorOfIndex: index level: level ]
]

{ #category : 'private' }
MMCColorPalette >> colorOfBase: aBaseColor level: aLevel [
	"Answer the opaque color of the level (0 to 3) derived from aBaseColor: same hue and saturation, luminance adjusted to the target of the level for the theme (so the text color keeps its contrast). When the target luminance is out of reach with the saturation of the base (a saturated blue in light theme), the saturation is lowered at full value. A grey base gives greys."

	| hue saturation target |
	hue := aBaseColor hue.
	saturation := aBaseColor saturation.
	target := self targetLuminanceAtLevel: aLevel.
	(self relativeLuminanceOf: (Color h: hue s: saturation v: 1))
	>= target ifTrue: [
		^ self colorOfHue: hue saturation: saturation level: aLevel ].
	^ self colorOfHue: hue lightenedSaturation: saturation target: target
]

{ #category : 'private' }
MMCColorPalette >> colorOfHue: aHue level: aLevel [
	"Saturation is fixed per theme; the value is searched so that the relative luminance hits a target per level. Dark: L in [0.07, 0.165] (>= 1.5 contrast against 2B2B2B, >= 4.5 with white text). Light: L in [0.31, 0.74] (>= 1.15 against F5F5F5, >= 4.5 with black text)."

	^ self
		  colorOfHue: aHue
		  saturation: (self defaultSaturationAtLevel: aLevel)
		  level: aLevel
]

{ #category : 'private' }
MMCColorPalette >> colorOfHue: aHue lightenedSaturation: aSaturation target: aTarget [
	"Answer the color of full value and of the highest saturation (at most aSaturation) whose relative luminance reaches aTarget."

	| low high |
	low := 0.
	high := aSaturation.
	40 timesRepeat: [
			| middle |
			middle := low + high / 2.
			(self relativeLuminanceOf: (Color h: aHue s: middle v: 1))
			>= aTarget
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle ] ].
	^ Color h: aHue s: low v: 1
]

{ #category : 'private' }
MMCColorPalette >> colorOfHue: aHue saturation: aSaturation level: aLevel [
	"Answer the color of the hue and saturation whose value is searched (bisection) so that the relative luminance hits the target of the level."

	| target low high |
	target := self targetLuminanceAtLevel: aLevel.
	low := 0.
	high := 1.
	40 timesRepeat: [
			| middle |
			middle := low + high / 2.
			(self relativeLuminanceOf: (Color h: aHue s: aSaturation v: middle))
			< target
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle ] ].
	^ Color h: aHue s: aSaturation v: high
]

{ #category : 'accessing' }
MMCColorPalette >> colorScheme [
	"Answer the color scheme consulted first, nil by default."

	^ colorScheme
]

{ #category : 'accessing' }
MMCColorPalette >> colorScheme: aColorScheme [
	"Use aColorScheme (nil for none) and forget the colors already computed."

	colorScheme := aColorScheme.
	colorCache := Dictionary new.
	classColors := IdentityDictionary new
]

{ #category : 'accessing' }
MMCColorPalette >> defaultColorForType: aTypeName depth: anInteger [
	"Answer the default color of the type at the depth (capped between 0 and 3), ignoring the color scheme: the color shown for a type without override."

	| level index |
	level := ((anInteger ifNil: [ 0 ]) max: 0) min: 3.
	index := aTypeName
		         ifNil: [ 0 ]
		         ifNotNil: [ typeNames indexOf: aTypeName ].
	^ (colorCache ifNil: [ colorCache := Dictionary new ])
		  at: index * 4 + level
		  ifAbsentPut: [ self defaultColorOfIndex: index level: level ]
]

{ #category : 'private' }
MMCColorPalette >> defaultColorOfIndex: anIndex level: aLevel [
	"Answer the default color of the type at anIndex in typeNames (0: unknown type, grey)."

	^ anIndex = 0
		  ifTrue: [ self greyAtLevel: aLevel ]
		  ifFalse: [
		  self colorOfHue: (self hueOfIndex: anIndex) level: aLevel ]
]

{ #category : 'private' }
MMCColorPalette >> defaultSaturationAtLevel: aLevel [
	"Saturation of the default colors: fixed in dark, growing with the level in light."

	^ theme == #light
		  ifTrue: [ 0.2 + (0.12 * aLevel) ]
		  ifFalse: [ 0.6 ]
]

{ #category : 'private' }
MMCColorPalette >> greyAtLevel: aLevel [
	"Unknown types: dark grey with L in [0.078, 0.15] (white text, >= 1.5 against 2B2B2B); light grey with L from 0.69 down to 0.30 (black text, >= 1.15 against F5F5F5)."

	^ Color gray: (theme == #light
			   ifTrue: [ #( 0.85 0.72 0.60 0.50 ) at: aLevel + 1 ]
			   ifFalse: [ #( 0.31 0.35 0.39 0.43 ) at: aLevel + 1 ])
]

{ #category : 'private' }
MMCColorPalette >> hueOfIndex: anIndex [
	"Hues span 40 to 320 degrees: no red, reserved for uncovered zones."

	typeNames size = 1 ifTrue: [ ^ 40 ].
	^ 40 + (anIndex - 1 * 280 / (typeNames size - 1))
]

{ #category : 'accessing' }
MMCColorPalette >> outlineColor [
	"Answer the color of the outline of the selected entity in the text for the theme of the palette (see MMCColorPalette class>>outlineColorForTheme:)."

	^ self class outlineColorForTheme: theme
]

{ #category : 'private' }
MMCColorPalette >> relativeLuminanceOf: aColor [
	"WCAG relative luminance."

	| linear |
	linear := [ :component |
		          component <= 0.03928
			          ifTrue: [ component / 12.92 ]
			          ifFalse: [ component + 0.055 / 1.055 raisedTo: 2.4 ] ].
	^ 0.2126 * (linear value: aColor red)
	  + (0.7152 * (linear value: aColor green))
	  + (0.0722 * (linear value: aColor blue))
]

{ #category : 'initialization' }
MMCColorPalette >> setTypeNames: aCollection theme: aSymbol [

	(aSymbol == #light or: [ aSymbol == #dark ]) ifFalse: [
			^ Error signal:
				  'Invalid theme ' , aSymbol printString
				  , ' (expected #light or #dark)' ].
	theme := aSymbol.
	typeNames := (aCollection reject: [ :each | each isNil ]) asSet
		             asSortedCollection asArray.
	colorCache := Dictionary new.
	classColors := IdentityDictionary new
]

{ #category : 'private' }
MMCColorPalette >> targetLuminanceAtLevel: aLevel [
	"Relative luminance aimed at by the level (0 to 3): dark 0.07 to 0.165 (white text), light 0.74 to 0.31 (black text)."

	^ theme == #light
		  ifTrue: [ #( 0.74 0.58 0.43 0.31 ) at: aLevel + 1 ]
		  ifFalse: [ #( 0.07 0.095 0.125 0.165 ) at: aLevel + 1 ]
]

{ #category : 'accessing' }
MMCColorPalette >> textColor [
	"Answer the color to draw text over the palette colors."

	^ theme == #light
		  ifTrue: [ Color black ]
		  ifFalse: [ Color white ]
]

{ #category : 'accessing' }
MMCColorPalette >> theme [

	^ theme
]

{ #category : 'accessing' }
MMCColorPalette >> typeNames [
	"Answer the sorted type names without duplicate."

	^ typeNames copy
]

{ #category : 'accessing' }
MMCColorPalette >> uncoveredColor [
	"Answer the color of the uncovered zones, whatever the types. Dark: vivid red (L about 0.15, readable with white text, far from the dark backgrounds); light: salmon."

	^ theme == #light
		  ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ]
		  ifFalse: [ Color r: 0.9 g: 0 b: 0 ]
]
