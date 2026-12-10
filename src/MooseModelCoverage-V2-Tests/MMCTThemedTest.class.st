"
Pure tests of the MMCTThemed trait through MMCThemedHostStub: the theme state machine (default, initial, forced, no-op when unchanged, validation, hook called once per real change, detection from a background color). No Spec, no Morph.
"
Class {
	#name : 'MMCTThemedTest',
	#superclass : 'TestCase',
	#instVars : [
		'host'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCTThemedTest >> setUp [

	super setUp.
	host := MMCThemedHostStub new
]

{ #category : 'tests' }
MMCTThemedTest >> testAForcedThemeIsNotDetected [

	host applyTheme: #light.
	host backgroundColor: Color black.
	self deny: host detectThemeFromTextWidget.
	self assert: host theme equals: #light
]

{ #category : 'tests' }
MMCTThemedTest >> testApplyThemeChangesTheThemeAndCallsTheHookOnce [

	host applyTheme: #light.
	self assert: host theme equals: #light.
	self assert: host themeChangedCount equals: 1
]

{ #category : 'tests' }
MMCTThemedTest >> testApplyThemeNilRaises [
	self should: [ host applyTheme: nil ] raise: Error.
	self assert: host themeChangedCount equals: 0
]

{ #category : 'tests' }
MMCTThemedTest >> testApplyThemeUnchangedIsANoOpForTheHook [

	host applyTheme: #light.
	host applyTheme: #light.
	self assert: host themeChangedCount equals: 1.
	host applyTheme: #dark.
	self assert: host themeChangedCount equals: 2.
	host applyTheme: #dark.
	self assert: host themeChangedCount equals: 2
]

{ #category : 'tests' }
MMCTThemedTest >> testApplyThemeUnknownRaisesWithTheExactMessage [

	| error |
	error := [
		         host applyTheme: #blue.
		         nil ]
		         on: Error
		         do: [ :e | e ].
	self assert: error isNotNil.
	self
		assert: error messageText
		equals: 'Unknown theme #blue (expected #dark or #light)'.
	self assert: host theme equals: #dark.
	self assert: host themeChangedCount equals: 0.
	"nothing was forced either"
	host backgroundColor: Color white.
	self assert: host detectThemeFromTextWidget
]

{ #category : 'tests' }
MMCTThemedTest >> testApplyingTheCurrentDefaultThemeDoesNotCallTheHookButForcesIt [

	host applyTheme: #dark.
	self assert: host themeChangedCount equals: 0.
	host backgroundColor: Color white.
	self deny: host detectThemeFromTextWidget.
	self assert: host theme equals: #dark
]

{ #category : 'tests' }
MMCTThemedTest >> testDefaultThemeIsDark [

	self assert: host theme equals: #dark.
	self assert: host themeChangedCount equals: 0
]

{ #category : 'tests' }
MMCTThemedTest >> testDetectThemeFromTextWidgetAnswersWhetherTheThemeChanged [

	host backgroundColor: Color white.
	self assert: host detectThemeFromTextWidget.
	self assert: host theme equals: #light.
	self deny: host detectThemeFromTextWidget.
	host backgroundColor: Color black.
	self assert: host detectThemeFromTextWidget.
	self assert: host theme equals: #dark.
	"the detection does not call the hook: the owner rebuilds itself"
	self assert: host themeChangedCount equals: 0
]

{ #category : 'tests' }
MMCTThemedTest >> testDetectedThemeForDarkAndLightBackgrounds [

	self assert: (host detectedThemeFor: Color black) equals: #dark.
	self assert: (host detectedThemeFor: Color white) equals: #light.
	self
		assert: (host detectedThemeFor: (Color r: 0.1 g: 0.1 b: 0.15))
		equals: #dark.
	self
		assert: (host detectedThemeFor: (Color r: 0.95 g: 0.95 b: 0.9))
		equals: #light
]

{ #category : 'tests' }
MMCTThemedTest >> testInitializeThemeKeepsAThemeAlreadyGiven [

	host setInitialTheme: #light.
	host initializeTheme.
	self assert: host theme equals: #light.
	"and keeps it forced"
	host backgroundColor: Color black.
	self deny: host detectThemeFromTextWidget.
	self assert: host theme equals: #light
]

{ #category : 'tests' }
MMCTThemedTest >> testSetInitialThemeForcesTheTheme [

	host setInitialTheme: #light.
	self assert: host theme equals: #light.
	self assert: host themeChangedCount equals: 0.
	host backgroundColor: Color black.
	self deny: host detectThemeFromTextWidget.
	self assert: host theme equals: #light
]

{ #category : 'tests' }
MMCTThemedTest >> testSetInitialThemeNilKeepsTheCurrentThemeAndLetsItBeDetected [

	host setInitialTheme: #light.
	host setInitialTheme: nil.
	self assert: host theme equals: #light.
	host backgroundColor: Color black.
	self assert: host detectThemeFromTextWidget.
	self assert: host theme equals: #dark
]

{ #category : 'tests' }
MMCTThemedTest >> testSetInitialThemeUnknownRaisesAndChangesNothing [

	self should: [ host setInitialTheme: #blue ] raise: Error.
	self assert: host theme equals: #dark.
	host backgroundColor: Color white.
	self assert: host detectThemeFromTextWidget.
	self assert: host theme equals: #light
]

{ #category : 'tests' }
MMCTThemedTest >> testValidateThemeAcceptsDarkAndLight [

	self shouldnt: [ host validateTheme: #dark ] raise: Error.
	self shouldnt: [ host validateTheme: #light ] raise: Error.
	self should: [ host validateTheme: #Dark ] raise: Error
]
