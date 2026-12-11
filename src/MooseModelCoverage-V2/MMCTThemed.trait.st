"
Theme handling shared by the coverage presenters (MMCCoveragePresenter, MMCComparisonPresenter): the current theme (#dark or #light), whether it was forced, its validation, its detection from the text widget background and its change. The user must implement #textPresenter and #themeChanged (rebuild what depends on the theme after #applyTheme:).
"
Trait {
	#name : 'MMCTThemed',
	#instVars : [
		'theme',
		'themeIsForced'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'theme' }
MMCTThemed >> applyTheme: aSymbol [
	"Use the theme aSymbol (#dark or #light) and let the user rebuild what depends on it (#themeChanged). Raise an Error mentioning the theme, and change nothing, when aSymbol is unknown."

	self validateTheme: aSymbol.
	themeIsForced := true.
	aSymbol = theme ifTrue: [ ^ self ].
	theme := aSymbol.
	self themeChanged
]

{ #category : 'theme' }
MMCTThemed >> detectThemeFromTextWidget [
	"The text widget exists (window opening): if the theme is not forced, take the one of the text widget background. Answer whether the theme changed (the user then rebuilds its palette, decorators and legend)."

	| detected |
	themeIsForced == true ifTrue: [ ^ false ].
	detected := self detectedThemeFor: self widgetBackgroundColor.
	detected = theme ifTrue: [ ^ false ].
	theme := detected.
	^ true
]

{ #category : 'theme' }
MMCTThemed >> detectedThemeFor: aBackgroundColor [
	"Answer #dark or #light for aBackgroundColor (see MMCColorPalette class>>themeForBackground:). When it is nil or transparent (alpha = 0), use the background of the current Pharo theme; if that is not usable either, keep the current theme (#dark by default)."

	| color |
	color := aBackgroundColor.
	(color isNil or: [ color alpha = 0 ]) ifTrue: [
			color := [ Smalltalk ui theme backgroundColor ]
				         on: Error
				         do: [ nil ] ].
	(color isNil or: [ color alpha = 0 ]) ifTrue: [
		^ theme ifNil: [ #dark ] ].
	^ MMCColorPalette themeForBackground: color
]

{ #category : 'theme' }
MMCTThemed >> initializeTheme [
	"Default state: #dark, not forced. Keeps a theme already given by #setInitialTheme:."

	theme ifNil: [ theme := #dark ].
	themeIsForced := themeIsForced == true
]

{ #category : 'theme' }
MMCTThemed >> setInitialTheme: aSymbol [
	"Force the theme (nil keeps the current one, detected when the window is built). Raise an Error on an unknown theme."

	aSymbol ifNotNil: [ self validateTheme: aSymbol ].
	aSymbol ifNotNil: [ theme := aSymbol ].
	themeIsForced := aSymbol notNil
]

{ #category : 'theme' }
MMCTThemed >> theme [
	"Answer #dark or #light."

	^ theme
]

{ #category : 'theme' }
MMCTThemed >> themeChanged [
	"The theme was changed by #applyTheme: : rebuild what depends on it."

	^ self explicitRequirement
]

{ #category : 'theme' }
MMCTThemed >> validateTheme: aSymbol [

	(#( dark light ) includes: aSymbol) ifFalse: [
			self error:
				'Unknown theme ' , aSymbol printString
				, ' (expected #dark or #light)' ]
]

{ #category : 'theme' }
MMCTThemed >> widgetBackgroundColor [
	"Answer the background color of the text widget itself (opaque, unlike textArea backgroundColor), or nil when the adapter or widget is not available."

	^ [ self textPresenter adapter widget color ]
		  on: Error
		  do: [ nil ]
]
