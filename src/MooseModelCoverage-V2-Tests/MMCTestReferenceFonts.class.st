"
Test helper: runs a block with the standard fonts pinned to the reference fonts the layouts are designed for (Source Sans Pro 10, window title 14: MMCFontMetrics referenceFontHeight), whatever the fonts of the image. The font objects of StandardFonts and the default text style are saved and put back by identity, even when the block fails.
"
Class {
	#name : 'MMCTestReferenceFonts',
	#superclass : 'Object',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'fonts' }
MMCTestReferenceFonts class >> pinnedDuring: aBlock [
	"Evaluate aBlock with the standard fonts set to the reference fonts (Source Sans Pro 10, window title 14, code Source Code Pro 10), then put back the very same font objects and the same default text style."

	| saved textInformation savedStyle |
	saved := StandardFonts systemFontAspects collect: [ :aspect |
		         aspect -> (StandardFonts perform: aspect) ].
	textInformation := TextConstants classPool at: #TextSharedInformation.
	savedStyle := textInformation at: #DefaultTextStyle.
	^ [
		  StandardFonts setAllStandardFontsTo:
			  (LogicalFont familyName: 'Source Sans Pro' pointSize: 10).
		  StandardFonts windowTitleFont:
			  (LogicalFont familyName: 'Source Sans Pro' pointSize: 14).
		  StandardFonts codeFont:
			  (LogicalFont familyName: 'Source Code Pro' pointSize: 10).
		  aBlock value ] ensure: [
			  saved do: [ :each |
				  StandardFonts
					  perform: (each key , ':') asSymbol
					  with: each value ].
			  textInformation at: #DefaultTextStyle put: savedStyle ]
]
