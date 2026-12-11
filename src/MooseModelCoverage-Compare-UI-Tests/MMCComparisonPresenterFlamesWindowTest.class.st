"
UI-only (not in the CI list): one real window per test on the redesigned MMCComparisonPresenter: the flame rulers and the scroll bar installed on the text widget, geometry, emphasis, file switch, scroll and resize, and the infos window (singleton, closed with the main window).
"
Class {
	#name : 'MMCComparisonPresenterFlamesWindowTest',
	#superclass : 'MMCComparisonPresenterTestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> rulerKeyed: aKey in: aWidget [

	^ aWidget rulers detect: [ :each | each key = aKey ] ifNone: [ nil ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testClickingTheInfosButtonOpensTheInfosWindow [

	| presenter countAfterMain |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			countAfterMain := self windowCount.
			presenter infosButton click.
			self assert: presenter infosWindow notNil.
			self assert: self windowCount equals: countAfterMain + 1.
			presenter infosButton click.
			self assert: self windowCount equals: countAfterMain + 1 ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testCloseInfosClosesOnlyTheInfosWindow [

	| presenter countAfterMain |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			countAfterMain := self windowCount.
			presenter showInfos.
			presenter closeInfos.
			self assert: presenter infosWindow isNil.
			self assert: self windowCount equals: countAfterMain.
			self assert: window isOpen ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testEmphasisIsOnlyOnTheClickedSide [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| entityA entityB |
			entityA := presenter navigationAPresenter treePresenter roots first.
			entityB := presenter navigationBPresenter treePresenter roots last.
			presenter flameSelected: entityB side: #B.
			self assert: presenter flameRulerB emphasizedEntity equals: entityB.
			self assert: presenter flameRulerA emphasizedEntity isNil.
			self
				assert: presenter navigationBPresenter selectedEntity
				equals: entityB.
			self
				assert: presenter textPresenter selectionInterval
				equals: (8 to: 9).
			presenter flameSelected: entityA side: #A.
			self assert: presenter flameRulerA emphasizedEntity equals: entityA.
			self assert: presenter flameRulerB emphasizedEntity isNil.
			self
				assert: presenter navigationAPresenter selectedEntity
				equals: entityA.
			self
				assert: presenter textPresenter selectionInterval
				equals: (1 to: 6) ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testNoGeometryWhenTheTextsAreNotConsistent [
	"gone.txt (unreadable) and a file whose texts differ (injected into the state: the models cannot give one): the rulers stay installed but draw nothing."

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| file |
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'gone.txt').
			self assert: presenter flameRulerA notNil.
			self assert: presenter flameRulerA geometry isNil.
			self assert: presenter flameRulerB geometry isNil.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'G.java').
			self assert: presenter flameRulerA geometry notNil.
			file := self textsDifferFileComparison.
			file instVarNamed: 'state' put: #comparable.
			presenter state instVarNamed: 'selectedFile' put: file.
			presenter refreshFlames.
			self assert: presenter flameRulerA geometry isNil.
			self assert: presenter flameRulerB geometry isNil ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testOpeningTheWindowSelectsTheFirstFileAndFeedsTheNavigations [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert: (self selectedNameOf: presenter) equals: 'a/F1.java'.
			self
				assert: presenter navigationAPresenter treePresenter roots size
				equals: 1.
			self
				assert: presenter navigationBPresenter treePresenter roots size
				equals: 2.
			self assert: presenter compactZonesPresenter items size equals: 2 ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testScrollAndResizeDoNotRaise [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| widget |
			widget := presenter textWidget.
			[
				widget scrollToEndOfText.
				World doOneCycle.
				widget scrollToBeginningOfText.
				World doOneCycle.
				widget extent: widget extent + (40 @ 20).
				World doOneCycle.
				presenter refreshFlames.
				widget extent: widget extent - (40 @ 20).
				World doOneCycle ]
				on: Error
				do: [ :e | self fail: 'scroll or resize raised ' , e description ] ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testSelectingAnEntityInANavigationEmphasizesItsOwnFlameOnly [

	| presenter tree |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			tree := presenter navigationBPresenter treePresenter.
			tree selectItem: tree roots last.
			self
				assert: presenter flameRulerB emphasizedEntity
				equals: tree roots last.
			self assert: presenter flameRulerA emphasizedEntity isNil.
			self
				assert: presenter textPresenter selectionInterval
				equals: (8 to: 9) ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testShowInfosOpensOneWindowAndASecondCallAnswersTheSame [

	| presenter first countAfterMain |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			countAfterMain := self windowCount.
			self assert: presenter infosWindow isNil.
			first := presenter showInfos.
			self assert: self windowCount equals: countAfterMain + 1.
			self assert: presenter infosWindow == first.
			self assert: presenter showInfos == first.
			self assert: self windowCount equals: countAfterMain + 1.
			self assert: first title equals: 'Comparison infos'.
			self
				assert: first presenter class
				equals: MMCComparisonInfosPresenter.
			self assert: first presenter == presenter infosPresenter ]
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterFlamesWindowTest >> testSwitchingFileAfterZoomKeepsTheZoomAndTheLineNumbers [

	| presenter base |
	presenter := self longPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			base := self fontSizeOf: presenter.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'long.java').
			self zoomOf: presenter to: 150.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'G.java').
			self waitUpTo: 400 until: [ false ].
			self assert: presenter codePanel zoomPercent equals: 150.
			self
				assert: (self fontSizeOf: presenter)
				equals: (base * 3 / 2) rounded.
			self assert: (self numberRulersOf: presenter) size equals: 1.
			self assert: presenter codePanel showsLineNumbers.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'long.java').
			self waitUpTo: 400 until: [ false ].
			self
				assert: (self fontSizeOf: presenter)
				equals: (base * 3 / 2) rounded.
			self assert: (self numberRulersOf: presenter) size equals: 1.
			self assertBothFlamesAreOnTheirLinesOf: presenter ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testSwitchingFileRefreshesTheFlamesAndClearsTheEmphasis [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| before |
			presenter
				flameSelected:
				presenter navigationAPresenter treePresenter roots first
				side: #A.
			before := presenter flameRulerA geometry.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'G.java').
			self assert: presenter flameRulerA geometry notNil.
			self deny: presenter flameRulerA geometry == before.
			self assert: presenter flameRulerA emphasizedEntity isNil.
			self assert: presenter flameRulerB emphasizedEntity isNil.
			self assert: presenter flameRulerB geometry notNil ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testTheGeometryIsAttachedToBothFlamesForAConsistentFile [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert: presenter state textsAreConsistent.
			self assert: presenter flameRulerA geometry notNil.
			self assert: presenter flameRulerB geometry notNil ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testTheInfosFollowTheFileWhileTheirWindowIsOpen [
	"a/F1.java has two zones, G.java one, a/b/F2.java none."

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| infos |
			infos := presenter showInfos presenter.
			self assert: infos zonesPresenter items size equals: 2.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'G.java').
			self assert: infos zonesPresenter items size equals: 1.
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'a/b/F2.java').
			self assert: infos zonesPresenter items isEmpty ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testTheInfosWindowIsClosedWithTheMainWindow [

	| presenter countBeforeOpen |
	World ifNil: [ self skip: 'no world' ].
	countBeforeOpen := self windowCount.
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter showInfos.
			self assert: self windowCount equals: countBeforeOpen + 2.
			window close.
			self assert: presenter infosWindow isNil.
			self assert: self windowCount equals: countBeforeOpen ]
]

{ #category : 'tests' }
MMCComparisonPresenterFlamesWindowTest >> testTheRulersAreInstalledWithTheExpectedKeys [

	| presenter |
	presenter := self treePresenter.
	self withOpenWindowOf: presenter do: [ :window |
			| widget a b scrollbar keys |
			widget := presenter textWidget.
			self assert: widget notNil.
			a := presenter flameRulerA.
			b := presenter flameRulerB.
			self assert: a class equals: MMCComparisonFlameRulerA.
			self assert: a side equals: #left.
			self assert: a isMirrored.
			self assert: a level equals: 2.
			self assert: b class equals: MMCFlameRuler.
			self assert: b side equals: #right.
			self deny: b isMirrored.
			self assert: b level equals: 2.
			self assert:
				(self rulerKeyed: #comparisonFlameDiagramA in: widget) == a.
			self assert: (self rulerKeyed: #flameDiagram in: widget) == b.
			scrollbar := self rulerKeyed: #flameScrollbar in: widget.
			self assert: scrollbar class equals: MMCScrollbarRuler.
			self assert: scrollbar side equals: #right.
			self assert: scrollbar level equals: 1.
			keys := (widget rulers collect: [ :each | each key ]) asSet.
			self assert: (keys includesAll:
					 #( #flameDiagram #comparisonFlameDiagramA
					    #flameScrollbar )) ]
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterFlamesWindowTest >> testTheTextHasTheLineNumberRuler [

	| presenter |
	presenter := self longPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			self assert: (self numberRulersOf: presenter) size equals: 1.
			self assert: (self numberRulersOf: presenter) first level equals: 3.
			self
				assert: (self numberRulersOf: presenter) first class
				equals: MMCLineNumberRuler ]
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterFlamesWindowTest >> testTheZoomButtonsDriveTheTextFont [

	| presenter base |
	presenter := self longPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			base := self fontSizeOf: presenter.
			(presenter zoomControls instVarNamed: #inButton) click.
			self waitUpTo: 400 until: [ false ].
			self assert: presenter codePanel zoomPercent equals: 110.
			self
				assert: (self fontSizeOf: presenter)
				equals: (base * 11 / 10) rounded.
			(presenter zoomControls instVarNamed: #labelButton) click.
			self waitUpTo: 400 until: [ false ].
			self assert: (self fontSizeOf: presenter) equals: base ]
]

{ #category : 'tests - zoom and line numbers' }
MMCComparisonPresenterFlamesWindowTest >> testZoomKeepsBothFlamesAlignedOnTheSameLines [
	"Both flames (A and B) keep their boxes on the lines of the text at 100, 150, 60 and 100 %, and back at 100 % the offsets are the ones of the start."

	| presenter before after |
	presenter := self longPresenter.
	self withOpenWindowOf: presenter do: [ :window |
			presenter fileSelectionChangedTo:
				(presenter fileNodeNamed: 'long.java').
			self waitUpTo: 400 until: [ false ].
			self assert: presenter flameRulerA frames size > 1.
			self assert: presenter flameRulerB frames size > 1.
			before := nil.
			{ 100. 150. 60. 100 } do: [ :percent |
					self zoomOf: presenter to: percent.
					self assertBothFlamesAreOnTheirLinesOf: presenter.
					before ifNil: [
							before := (self
								           boxOffsetsOfRuler: presenter flameRulerB
								           in: presenter) collect: #first ].
					after := (self
						          boxOffsetsOfRuler: presenter flameRulerB
						          in: presenter) collect: #first ].
			self assert: after size equals: before size.
			after
				with: before
				do: [ :a :b | self assert: a closeTo: b precision: 1 ] ]
]
