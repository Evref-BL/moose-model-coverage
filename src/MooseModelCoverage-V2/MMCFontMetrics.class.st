"
Dimensions of the coverage windows derived from the font size of the image, so that the layouts follow a large (or small) font instead of using fixed pixel values. The base values used by the layouts are expressed for a font whose height is #referenceFontHeight.
"
Class {
	#name : 'MMCFontMetrics',
	#superclass : 'Object',
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'metrics' }
MMCFontMetrics class >> buttonWidthFor: aLabel minimum: aBaseWidth [
	"Answer a button width fitting aLabel with the current font, and at least aBaseWidth scaled."

	^ (self scaled: aBaseWidth) max:
		  (self textWidth: aLabel) + self fontHeight
]

{ #category : 'metrics' }
MMCFontMetrics class >> factor [
	"Answer the ratio of the current font height to #referenceFontHeight, never below 1: a smaller font keeps the base dimensions, a larger one makes them grow."

	^ self fontHeight / self referenceFontHeight max: 1
]

{ #category : 'metrics' }
MMCFontMetrics class >> fontHeight [
	"Height in pixels of the largest UI font (see #uiFonts): the standard fonts, the title font of the frames and the fonts of the labels and texts of the theme."

	^ self uiFonts
		  inject: 1
		  into: [ :max :font | max max: (self fontHeightOf: font) ]
]

{ #category : 'metrics' }
MMCFontMetrics class >> fontHeightOf: aFont [
	"Answer the height in pixels of a line drawn with aFont (0 when aFont is nil)."

	^ aFont ifNil: [ 0 ] ifNotNil: [ :font | font height ceiling ]
]

{ #category : 'metrics' }
MMCFontMetrics class >> frameBorderWidth [
	"Border width of the titled frames (hard coded to 12 px by SpFrameLayout): the content of a frame is clipped above the bottom border."

	^ 12
]

{ #category : 'metrics' }
MMCFontMetrics class >> frameHeightForLines: aNumberOfLines [
	"Answer the height of a titled frame showing aNumberOfLines lines of text: title strip + lines + bottom border + a padding of half a font height."

	^ self frameTitleHeight + (aNumberOfLines * self lineHeight)
	  + self frameBorderWidth + (self fontHeight // 2)
]

{ #category : 'metrics' }
MMCFontMetrics class >> frameTitleHeight [
	"Height of the title strip of a titled frame (SpFrameLayout draws it with the default font)."

	^ (self fontHeightOf: TextStyle defaultFont) max:
		  self frameBorderWidth
]

{ #category : 'metrics' }
MMCFontMetrics class >> lineHeight [
	"Height of one line of text of the widgets, whichever UI font draws it: the largest font height plus 20 % of leading (a text area measured 52 px per line for a 44 px font)."

	^ (self fontHeight * 6 / 5) ceiling
]

{ #category : 'metrics' }
MMCFontMetrics class >> linesFor: aString inWidth: aWidth [
	"Answer how many lines are needed to show aString, drawn with the default font, wrapped at spaces in aWidth pixels, at least 1. A 15 % margin is added as soon as the text has to be wrapped (the words are not cut)."

	| textWidth |
	textWidth := StandardFonts defaultFont widthOfString: aString.
	textWidth <= aWidth ifTrue: [ ^ 1 ].
	^ (textWidth * 1.15 / (aWidth max: 1)) ceiling
]

{ #category : 'metrics' }
MMCFontMetrics class >> referenceFontHeight [
	"Height of the font for which the base dimensions of the layouts were designed: the largest UI font of the default Pharo image (the window title font, 24 px)."

	^ 24
]

{ #category : 'metrics' }
MMCFontMetrics class >> scaled: aBaseSize [
	"Answer aBaseSize (pixels, designed for #referenceFontHeight) scaled by the current font height (see #factor)."

	^ (aBaseSize * self factor) rounded
]

{ #category : 'metrics' }
MMCFontMetrics class >> scaledExtent: aBaseExtent [
	"Answer aBaseExtent scaled by the font height, without exceeding the screen (the world)."

	| scaled limit |
	scaled := aBaseExtent * self factor.
	limit := World extent * 0.95.
	^ (scaled x min: limit x) rounded @ (scaled y min: limit y) rounded
]

{ #category : 'metrics' }
MMCFontMetrics class >> textWidth: aString [
	"Answer the width in pixels of aString drawn with the button font."

	^ StandardFonts buttonFont widthOfString: aString
]

{ #category : 'metrics' }
MMCFontMetrics class >> uiFonts [
	"Answer the fonts the widgets may use: the standard fonts and the ones of the current theme."

	| fonts theme |
	fonts := OrderedCollection new.
	#( defaultFont listFont buttonFont menuFont windowTitleFont
	   balloonFont codeFont haloFont ) do: [ :selector |
		fonts add: (StandardFonts perform: selector) ].
	theme := Smalltalk ui theme.
	#( labelFont textFont listFont menuFont menuBarFont dropListFont )
		do: [ :selector |
				(theme respondsTo: selector) ifTrue: [
						fonts add: ([ theme perform: selector ]
								 on: Error
								 do: [ :error | nil ]) ] ].
	^ fonts reject: #isNil
]
