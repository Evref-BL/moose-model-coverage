"
UI-only tests (one RubScrolledTextMorph opened in the World, deleted in tearDown; no SpWindow) of MMCFlameRulerInstaller: sides and mirroring of the rulers, hidden vertical scroll bar, duplicate key Error, cursor following, idempotence of a second installation.
"
Class {
	#name : 'MMCFlameRulerInstallerTest',
	#superclass : 'TestCase',
	#instVars : [
		'morph',
		'windowCountBefore'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> geometry [
	"ClassA 1-90 (lines 1-9) and m1 11-30 (lines 2-3) on ten lines of ten characters."

	^ MMCLayerGeometry
		  profile: (MMCLayerProfile
				   forRegions: {
						   (MMCEntityRegion
							    entity: #ClassA
							    anchor: nil
							    interval: (1 to: 90)
							    text: '').
						   (MMCEntityRegion
							    entity: #m1
							    anchor: nil
							    interval: (11 to: 30)
							    text: '') }
				   size: 100
				   text: nil)
		  lineCount: 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
		  lineHeight: 10
		  bandWidth: 8
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> newMorph [
	"Ten lines of ten characters in a text morph opened in the World (no window)."

	morph := RubScrolledTextMorph new.
	morph updateTextWith: (String streamContents: [ :s |
				 10 timesRepeat: [
						 s
							 nextPutAll: 'abcdefghi';
							 lf ] ]).
	morph extent: 500 @ 200.
	morph openInWorld.
	World doOneCycleNow.
	^ morph
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> newRulerOf: aClass [

	| ruler |
	ruler := aClass new.
	ruler geometry: self geometry.
	^ ruler
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> selectionSubscriptionsOf: aRuler [

	^ morph textArea announcer subscriptions subscriptions count: [ :each |
		  each subscriber == aRuler ]
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> setUp [

	super setUp.
	World ifNil: [ self skip: 'UI test: needs a World' ].
	windowCountBefore := World submorphs count: [ :each |
		                     each isKindOf: SpWindow ]
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> tearDown [

	morph ifNotNil: [ :m |
			[ m delete ]
				on: Error
				do: [ :e | e return ] ].
	morph := nil.
	super tearDown
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testBothFlameRulersFollowTheTextCursor [

	| left right |
	left := self newRulerOf: MMCFlameRuler.
	right := self newRulerOf: MMCFlameRulerMirroredTestSecondRuler.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: right
		scrollbar: MMCScrollbarRuler new.
	"position 25 is in ClassA and m1"
	morph textArea editor selectFrom: 25 to: 27.
	self assert: left cursorPosition equals: 25.
	self assert: right cursorPosition equals: 25.
	self assert: left cursorFrames size equals: 2.
	self assert: right cursorFrames size equals: 2.
	"position 75 is in ClassA only"
	morph textArea editor selectFrom: 75 to: 76.
	self assert: left cursorPosition equals: 75.
	self assert: right cursorPosition equals: 75.
	self assert: left cursorFrames size equals: 1.
	self assert: right cursorFrames size equals: 1
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testComparisonRulerClassesHaveDistinctKeys [

	self deny: MMCFlameRuler key equals: MMCComparisonFlameRulerA key.
	self newMorph.
	self
		shouldnt: [
				MMCFlameRulerInstaller
					installOn: morph
					left: (self newRulerOf: MMCComparisonFlameRulerA)
					right: (self newRulerOf: MMCFlameRuler)
					scrollbar: nil ]
		raise: Error
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testCursorOutsideEveryRegionHasNoFrames [

	| left |
	left := self newRulerOf: MMCFlameRuler.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: nil
		scrollbar: nil.
	morph textArea editor selectFrom: 95 to: 96.
	self assert: left cursorPosition equals: 95.
	self assert: left cursorFrames isEmpty
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testLeftRulerIsMirroredAndTheRightOneIsNot [

	| left right |
	left := self newRulerOf: MMCFlameRuler.
	right := self newRulerOf: MMCFlameRulerMirroredTestSecondRuler.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: right
		scrollbar: nil.
	self assert: left isMirrored.
	self deny: right isMirrored
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testNoSpWindowIsLeftOpen [

	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: (self newRulerOf: MMCFlameRuler)
		right: (self newRulerOf: MMCFlameRulerMirroredTestSecondRuler)
		scrollbar: MMCScrollbarRuler new.
	self
		assert: (World submorphs count: [ :each | each isKindOf: SpWindow ])
		equals: windowCountBefore
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testOnlyALeftRuler [

	| left |
	left := self newRulerOf: MMCFlameRuler.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: nil
		scrollbar: nil.
	self assert: (morph rulers includes: left).
	self assert: left side equals: #left
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRefreshLayoutAfterAFontChangeLaysTheTextOutAgain [

	| flame bar before |
	flame := self newRulerOf: MMCFlameRuler.
	bar := MMCScrollbarRuler new.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: nil
		right: flame
		scrollbar: bar.
	before := morph textArea paragraph lines first height.
	morph textArea font: (LogicalFont
			 familyName: morph textArea font familyName
			 pointSize: morph textArea font pointSize * 2).
	self
		shouldnt: [ MMCFlameRulerInstaller refreshLayoutOf: morph ]
		raise: Error.
	self assert: morph textArea paragraph lines first height > before.
	self assert: morph textArea paragraph lines size equals: 11
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRefreshLayoutOfAMorphWithAFlameAndAScrollbarKeepsTheRulers [

	| flame bar rulers |
	flame := self newRulerOf: MMCFlameRuler.
	bar := MMCScrollbarRuler new.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: nil
		right: flame
		scrollbar: bar.
	rulers := morph rulers copy.
	self
		shouldnt: [ MMCFlameRulerInstaller refreshLayoutOf: morph ]
		raise: Error.
	self assert: morph rulers asArray equals: rulers asArray.
	self assert: (morph rulers includes: flame).
	self assert: (morph rulers includes: bar)
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRefreshLayoutOfAMorphWithoutRulersDoesNotFail [

	self newMorph.
	self
		shouldnt: [ MMCFlameRulerInstaller refreshLayoutOf: morph ]
		raise: Error.
	self assert: morph textArea paragraph lines size > 0
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRefreshLayoutOfNilDoesNothing [

	self
		shouldnt: [ MMCFlameRulerInstaller refreshLayoutOf: nil ]
		raise: Error
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRulersAreOnTheirSides [

	| left right bar |
	left := self newRulerOf: MMCFlameRuler.
	right := self newRulerOf: MMCFlameRulerMirroredTestSecondRuler.
	bar := MMCScrollbarRuler new.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: right
		scrollbar: bar.
	self assert: left side equals: #left.
	self assert: right side equals: #right.
	self assert: bar side equals: #right.
	self assert: (morph rulers includesAll: {
				 left.
				 right.
				 bar })
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRulersAreOptional [

	| right |
	right := self newRulerOf: MMCFlameRulerMirroredTestSecondRuler.
	self newMorph.
	self
		shouldnt: [
				MMCFlameRulerInstaller
					installOn: morph
					left: nil
					right: right
					scrollbar: nil ]
		raise: Error.
	self assert: (morph rulers includes: right).
	self assert: right side equals: #right
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testRulersOfTheSameKeyRaiseAnErrorAndInstallNothing [

	| left right |
	left := self newRulerOf: MMCFlameRuler.
	right := self newRulerOf: MMCFlameRuler.
	self newMorph.
	self
		should: [
				MMCFlameRulerInstaller
					installOn: morph
					left: left
					right: right
					scrollbar: nil ]
		raise: Error.
	self deny: (morph rulers includes: left).
	self deny: (morph rulers includes: right).
	self deny: left isMirrored
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testSameKeyIsRefusedEvenWithoutTextWidget [

	self
		should: [
				MMCFlameRulerInstaller
					installOn: nil
					left: (self newRulerOf: MMCFlameRuler)
					right: (self newRulerOf: MMCFlameRuler)
					scrollbar: nil ]
		raise: Error
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testSecondInstallationDoesNotDuplicateTheSubscriptions [

	| left right bar |
	left := self newRulerOf: MMCFlameRuler.
	right := self newRulerOf: MMCFlameRulerMirroredTestSecondRuler.
	bar := MMCScrollbarRuler new.
	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: right
		scrollbar: bar.
	MMCFlameRulerInstaller
		installOn: morph
		left: left
		right: right
		scrollbar: bar.
	self assert: (self selectionSubscriptionsOf: left) equals: 1.
	self assert: (self selectionSubscriptionsOf: right) equals: 1.
	self assert: (morph rulers count: [ :each | each == left ]) equals: 1.
	self
		assert: (morph rulers count: [ :each | each == right ])
		equals: 1.
	morph textArea editor selectFrom: 25 to: 27.
	self assert: left cursorPosition equals: 25
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testVerticalScrollbarOfTheTextIsNeverShown [

	self newMorph.
	MMCFlameRulerInstaller
		installOn: morph
		left: (self newRulerOf: MMCFlameRuler)
		right: (self newRulerOf: MMCFlameRulerMirroredTestSecondRuler)
		scrollbar: MMCScrollbarRuler new.
	self deny: morph scrollPane vScrollbarShowing
]

{ #category : 'tests' }
MMCFlameRulerInstallerTest >> testWithoutTextWidgetNothingHappens [

	| left |
	left := self newRulerOf: MMCFlameRuler.
	self
		shouldnt: [
				MMCFlameRulerInstaller
					installOn: nil
					left: left
					right: (self newRulerOf: MMCFlameRulerMirroredTestSecondRuler)
					scrollbar: nil ]
		raise: Error.
	self deny: left isMirrored
]
