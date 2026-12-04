"
Tests of the HTML export of the Layers tab of MMCCoveragePresenter (export, Open in browser button). OUT OF CI: one test opens a real window. The browser is never opened: an injected recorder replaces the default openBrowserAction.
"
Class {
	#name : 'MMCCoveragePresenterLayersExportTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'model',
		'presenters',
		'calls'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> add: anEntityClass named: aName on: aFileName from: start to: end [

	| entity anchor |
	entity := anEntityClass new.
	entity name: aName.
	model add: entity.
	anchor := FamixJavaIndexedFileAnchor new.
	anchor fileName: aFileName.
	anchor startPos: start.
	anchor endPos: end.
	model add: anchor.
	entity sourceAnchor: anchor.
	^ entity
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> clickCenterOf: aMorph [
	"Dispatch through the hand a synthetic press and release of the left button on the center of aMorph (global bounds), then let Morphic run."

	| point hand |
	point := aMorph bounds center.
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: point
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue).
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: point
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue).
	self waitUpTo: 400 until: [ false ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> deleteExportedFiles [
	"The files this test can export have the names of the files of the model."

	#( 'A.java' 'B.java' 'C.java' ) do: [ :each |
		(FileLocator temp / ('mmc-layers-' , each , '.html')) ensureDelete ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> exportedFile: aBaseName [

	^ FileLocator temp / ('mmc-layers-' , aBaseName , '.html')
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> fileNamed: aBaseName of: aPresenter [

	^ aPresenter modelFiles files detect: [ :each |
		  each basename = aBaseName ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> guarded: aBlock [
	"Evaluate aBlock; a watchdog process raises an error in the test process after 30 s (a real window must never block the test runner), and is always terminated."

	| watchdog testProcess |
	testProcess := Processor activeProcess.
	watchdog := [
		            (Delay forSeconds: 30) wait.
		            testProcess signalException:
			            (Error new messageText:
				             'real window test did not finish within 30 s') ]
		            forkAt: Processor userInterruptPriority.
	^ [ aBlock value ] ensure: [ watchdog terminate ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> newPresenter [
	"Not opened presenter on the model (A.java shown) whose browser action only records the files it receives (never a real browser), closed in tearDown."

	| presenter |
	presenter := MMCCoveragePresenter forModel: model.
	presenter openBrowserAction: [ :aFile | calls add: aFile ].
	^ presenters add: presenter
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> newPresenterWithoutFile [
	"A presenter on a model without any file, with the recording action."

	| presenter |
	presenter := MMCCoveragePresenter forModel: FamixJavaModel new.
	presenter openBrowserAction: [ :aFile | calls add: aFile ].
	^ presenters add: presenter
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> setUp [
	"A temporary folder and a FamixJava model rooted in it: a/A.java (100 characters, the method onlyInA), b/B.java (120 characters, ClassB holding methodB), c/C.java (referenced but absent: unreadable). The exported files that may be left by a previous run are deleted."

	super setUp.
	folder := FileLocator temp
	          / ('mmc-layers-export-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model name: 'ExportModel'.
	model rootFolder: folder asFileReference.
	presenters := OrderedCollection new.
	calls := OrderedCollection new.
	self deleteExportedFiles.
	self writeText: (String new: 100 withAll: $x) to: 'a/A.java'.
	self writeText: (String new: 120 withAll: $y) to: 'b/B.java'.
	self
		add: FamixJavaMethod
		named: 'onlyInA'
		on: 'a/A.java'
		from: 1
		to: 50.
	self
		add: FamixJavaClass
		named: 'ClassB'
		on: 'b/B.java'
		from: 1
		to: 90.
	self
		add: FamixJavaMethod
		named: 'methodB'
		on: 'b/B.java'
		from: 10
		to: 40.
	self
		add: FamixJavaClass
		named: 'ClassC'
		on: 'c/C.java'
		from: 1
		to: 10
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> systemWindowCount [

	^ World submorphs count: [ :each | each isSystemWindow ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> tearDown [
	"Close the windows of the presenters of the test only, forget the schemes of the model, delete the exported files and the temporary folder."

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ] ].
	MMCColorSchemeRegistry removeFor: model.
	self deleteExportedFiles.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testCanExportLayersOnlyWithAReadableFile [

	| presenter |
	presenter := self newPresenter.
	self assert: presenter canExportLayers.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self deny: presenter canExportLayers.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: presenter canExportLayers.
	self deny: self newPresenterWithoutFile canExportLayers
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testExportLayersHtmlAnswersNilAndWritesNothingWithoutReadableFile [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self assert: presenter exportLayersHtml isNil.
	self deny: (self exportedFile: 'C.java') exists.
	self assert: self newPresenterWithoutFile exportLayersHtml isNil
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testExportLayersHtmlIsIdempotent [

	| presenter first second |
	presenter := self newPresenter.
	first := presenter exportLayersHtml.
	first := first readStreamEncoded: 'utf-8'.
	first := [ first upToEnd ] ensure: [ first close ].
	second := presenter exportLayersHtml.
	second := second readStreamEncoded: 'utf-8'.
	second := [ second upToEnd ] ensure: [ second close ].
	self assert: second equals: first
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testExportLayersHtmlWritesTheDocumentOfTheShownFile [

	| presenter file html |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	file := presenter exportLayersHtml.
	self assert: file isFile.
	self assert: file exists.
	self assert: file basename equals: 'mmc-layers-B.java.html'.
	html := file readStreamEncoded: 'utf-8'.
	html := [ html upToEnd ] ensure: [ html close ].
	self assert: (html includesSubstring: 'id="data"').
	self assert: (html includesSubstring: 'id="viewer"').
	self deny: (html includesSubstring: '<canvas').
	self assert: (html includesSubstring: '"frames"').
	self assert: (html includesSubstring: '"tints"').
	self assert: (html includesSubstring: '"lines"').
	self assert: (html includesSubstring: '"file":"B.java"').
	self assert: (html includesSubstring: '"model":"ExportModel"').
	self assert: (html includesSubstring: 'ClassB').
	self assert: (html includesSubstring: 'methodB').
	self deny: (html includes: Character cr).
	self assert: calls isEmpty
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testLayersExportFileNameIsTheBaseNameOfTheShownFile [

	| presenter |
	presenter := self newPresenter.
	self assert: presenter layersExportFileName equals: 'A.java'.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: presenter layersExportFileName equals: 'B.java'
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenButtonActionOpensTheExportedFileThroughTheInjectedAction [
	"The button is wired by the presenter: its action exports and calls the recorder. No window, the action is evaluated directly."

	| presenter |
	presenter := self newPresenter.
	presenter layersPresenter openButton action value.
	self assert: calls size equals: 1.
	self assert: calls first exists.
	self assert: calls first basename equals: 'mmc-layers-A.java.html'
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenButtonIsDisabledOnAPresenterWithoutFile [

	| presenter |
	presenter := self newPresenterWithoutFile.
	presenter selectLayersTab.
	self deny: presenter layersPresenter openButton isEnabled
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenButtonIsDisabledWithoutReadableFileAndEnabledWithOne [

	| presenter button |
	presenter := self newPresenter.
	button := presenter layersPresenter openButton.
	self assert: button label asString equals: 'Open in browser'.
	self assert: button help notNil.
	self deny: button help asString isEmpty.
	presenter selectLayersTab.
	self assert: button isEnabled.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self deny: button isEnabled.
	presenter refreshLayers.
	self deny: button isEnabled.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self assert: button isEnabled.
	presenter refreshLayers.
	self assert: button isEnabled
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenButtonStateIsUpdatedWhileTheFlatTabIsSelected [

	| presenter button |
	presenter := self newPresenter.
	button := presenter layersPresenter openButton.
	self deny: presenter isLayersTabSelected.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self deny: button isEnabled.
	presenter showFile: (self fileNamed: 'A.java' of: presenter).
	self assert: button isEnabled
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenLayersInBrowserDoesNothingWithoutReadableFile [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self assert: presenter openLayersInBrowser isNil.
	self assert: calls isEmpty.
	self deny: (self exportedFile: 'C.java') exists.
	self assert: self newPresenterWithoutFile openLayersInBrowser isNil.
	self assert: calls isEmpty
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenLayersInBrowserGivesTheExportedFileToTheInjectedAction [

	| presenter answer |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	answer := presenter openLayersInBrowser.
	self assert: calls size equals: 1.
	self assert: calls first equals: answer.
	self assert: calls first exists.
	self assert:
		((calls first readStreamEncoded: 'utf-8') upToEnd
			 includesSubstring: 'id="data"')
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testOpenLayersInBrowserPutsTheExportedPathInTheButtonTooltip [

	| presenter answer tooltip |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	answer := presenter openLayersInBrowser.
	tooltip := presenter layersPresenter openButton help.
	self assert: (tooltip includesSubstring: answer fullName).
	self assert: (tooltip includesSubstring: 'Open in browser')
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testRealClickOnTheDisabledOpenButtonDoesNothing [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'C.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self waitUpTo: 500 until: [ false ].
			self deny: presenter layersPresenter openButton isEnabled.
			self clickCenterOf:
				presenter layersPresenter openButton adapter widget.
			self assert: calls isEmpty.
			self deny: (self exportedFile: 'C.java') exists ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testRealClickOnTheOpenButtonTriggersTheInjectedAction [

	| presenter |
	presenter := self newPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter selectLayersTab.
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler geometry notNil ].
			self assert: presenter layersPresenter openButton isEnabled.
			self clickCenterOf:
				presenter layersPresenter openButton adapter widget.
			self assert: calls size equals: 1.
			self assert: calls first exists.
			self assert:
				((calls first readStreamEncoded: 'utf-8') upToEnd
					 includesSubstring: 'id="data"') ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testTheBrowserActionCanBeReplacedAndHasADefault [

	| presenter other |
	presenter := MMCCoveragePresenter forModel: model.
	presenters add: presenter.
	self assert: presenter openBrowserAction notNil.
	self assert: presenter openBrowserAction numArgs equals: 1.
	other := [ :aFile | aFile ].
	presenter openBrowserAction: other.
	self assert: presenter openBrowserAction identicalTo: other
]

{ #category : 'tests' }
MMCCoveragePresenterLayersExportTest >> testTheButtonTooltipFollowsTheLastExport [

	| presenter first second |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	first := presenter openLayersInBrowser.
	presenter showFile: (self fileNamed: 'A.java' of: presenter).
	second := presenter openLayersInBrowser.
	self deny: first fullName = second fullName.
	self assert:
		(presenter layersPresenter openButton help includesSubstring:
			 second fullName).
	self deny:
		(presenter layersPresenter openButton help includesSubstring:
			 first fullName)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> waitUpTo: someMilliseconds until: aBlock [
	"Let Morphic run (100 ms steps) until aBlock is true or someMilliseconds elapsed. Answer the final value of aBlock."

	| waited |
	waited := 0.
	[ aBlock value or: [ waited >= someMilliseconds ] ] whileFalse: [
			(Delay forMilliseconds: 100) wait.
			World doOneCycle.
			waited := waited + 100 ].
	^ aBlock value
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> withOpenWindowOf: aPresenter do: aBlock [
	"Skipped without World. Open aPresenter, wait for the tree rows and for the layout to be stable, evaluate aBlock, then always close the window opened by this test (and only it) and check that the number of windows is the same as before."

	| window windowsBefore previous |
	World ifNil: [ self skip: 'no world' ].
	windowsBefore := self systemWindowCount.
	self guarded: [
			[
				window := aPresenter open.
				window adapter widget extent: aPresenter initialExtent.
				self waitUpTo: 3000 until: [
						| rows |
						rows := aPresenter treePresenter adapter widget container
							        exposedRows.
						rows notNil and: [ rows notEmpty ] ].
				self waitUpTo: 3000 until: [
						| now |
						now := {
							       aPresenter treePresenter adapter widget bounds.
							       aPresenter textPresenter adapter widget bounds }.
						previous = now or: [
								previous := now.
								false ] ].
				self waitUpTo: 500 until: [ false ].
				aBlock value: window ] ensure: [
					window ifNotNil: [
							[ window close ]
								on: Error
								do: [ :e | e return ] ] ] ].
	self assert: self systemWindowCount equals: windowsBefore
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersExportTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: aString utf8Encoded ]
]
