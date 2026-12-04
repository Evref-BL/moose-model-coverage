"
UI tests, OUT OF CI (real windows, World required, skipped without): the Layers tab shows the source text with background tints and a gutter of bars aligned on the lines. Only the windows opened by a test are closed.
"
Class {
	#name : 'MMCCoveragePresenterLayersTextTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'model',
		'entities',
		'presenters'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> add: anEntityClass named: aName on: aFileName from: start to: end [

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
	entities at: aName put: entity.
	^ entity
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> addLargeFile [
	"h/H.java: 3000 lines of 17 characters with 1000 regions: 900 methods of 3 lines (the lines 1 to 2700) and 100 groups of 27 lines holding 9 methods each (to call before the presenter is created)."
	| text |
	text := String streamContents: [ :stream |
		        1 to: 3000 do: [ :index |
			        stream
				        nextPutAll: 'line ';
				        nextPutAll: (index printPaddedWith: $0 to: 4);
				        nextPutAll: 'abcdef';
				        nextPut: Character lf ] ].
	self writeText: text to: 'h/H.java'.
	1 to: 900 do: [ :index |
		self
			add: FamixJavaMethod
			named: 'method' , index printString
			on: 'h/H.java'
			from: (self lineStart: index - 1 * 3 + 1)
			to: (self lineStart: index * 3 + 1) - 1 ].
	1 to: 100 do: [ :index |
		self
			add: FamixJavaClass
			named: 'group' , index printString
			on: 'h/H.java'
			from: (self lineStart: index - 1 * 27 + 1)
			to: (self lineStart: index * 27 + 1) - 1 ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> addManyLinesFile [
	"g/G.java: 300 lines holding the method lowMethod (the lines 1 to 3). To call before the presenter is created."

	self writeText: self manyLinesText to: 'g/G.java'.
	self
		add: FamixJavaMethod
		named: 'lowMethod'
		on: 'g/G.java'
		from: 1
		to: 50
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> addNestedRegionsOnManyLines [
	"Nested and side by side methods on g/G.java (to call after #addManyLinesFile, before the presenter is created): outerM 10-200, midM 20-100, innerM 30-40, secondM 60-70, otherM 120-130 and lateM 250-280 (the lines)."
	#( #( #outerM 10 200 ) #( #midM 20 100 ) #( #innerM 30 40 ) #( #secondM 60 70 )
	   #( #otherM 120 130 ) #( #lateM 250 280 ) ) do: [ :each |
			self
				add: FamixJavaMethod
				named: each first asString
				on: 'g/G.java'
				from: (self lineStart: each second)
				to: (self lineStart: each third + 1) - 1 ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> addOneLineAndLongNamedRegions [
	"A method on the single line 35 and a method with a long name on the single line 37 of b/B.java (to add before the presenter is created)."

	self
		add: FamixJavaMethod
		named: 'oneLine'
		on: 'b/B.java'
		from: (self lineStart: 35)
		to: (self lineStart: 36) - 1.
	self
		add: FamixJavaMethod
		named: 'aVeryLongMethodNameThatCannotFitInOneLineOfTheDiagram'
		on: 'b/B.java'
		from: (self lineStart: 37)
		to: (self lineStart: 38) - 1
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> addSingleLongLineFile [
	"f/F.java: one line of 3000 characters holding the method wholeLine (1 to 2000) and the method startOfLine (1 to 100). To call before the presenter is created."

	self writeText: self singleLongLineText to: 'f/F.java'.
	self
		add: FamixJavaMethod
		named: 'wholeLine'
		on: 'f/F.java'
		from: 1
		to: 2000.
	self
		add: FamixJavaMethod
		named: 'startOfLine'
		on: 'f/F.java'
		from: 1
		to: 100
]

{ #category : 'fixture' }
MMCCoveragePresenterLayersTextTest >> addSpreadRegions [
	"Four methods of b/B.java, each starting at the beginning of a line (8, 15, 22 and 30) and ending at the end of another one."

	#( #( #spread1 8 10 ) #( #spread2 15 18 ) #( #spread3 22 25 )
	   #( #spread4 30 33 ) ) do: [ :each |
			self
				add: FamixJavaMethod
				named: each first asString
				on: 'b/B.java'
				from: (self lineStart: each second)
				to: (self lineStart: each third + 1) - 1 ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> alignmentRowsOf: aPresenter [
	"For the entities whose region starts a line (ClassB and the spread methods): { name. top of the frame. top of the tint morph starting at the same character (nil when none) }."

	^ self
		  alignmentRowsOf: aPresenter
		  named: #( 'ClassB' 'spread1' 'spread2' 'spread3' 'spread4' )
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> alignmentRowsOf: aPresenter named: someNames [
	"For each name: { name. top of its frame. top (in the world) of the first rectangle of the tint of the overlay starting at the same character (nil when none) }."
	| overlay |
	overlay := self tintOverlayOf: aPresenter.
	^ someNames collect: [ :name |
			  | frame tint rectangles |
			  frame := self frameOfEntityNamed: name in: aPresenter.
			  tint := (self tintPlanOf: aPresenter) tints
				          detect: [ :each | each interval first = frame interval first ]
				          ifNone: [ nil ].
			  rectangles := tint
				                ifNil: [ #(  ) ]
				                ifNotNil: [ overlay rectanglesInWorldOf: tint ].
			  {
				  name.
				  (aPresenter layersPresenter flameRuler boundsOf: frame) top.
				  (rectangles ifNotEmpty: [ rectangles first top ]) } ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> alphasOf: aPresenter [

	^ (aPresenter decorators collect: [ :each |
		   each highlightColor alpha ]) asArray
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> assertFrameAtPointAgreesWithTheExhaustiveSearchIn: aPresenter [
	"Over a grid of points covering the ruler and a margin around it: the frame under each point is the one of an exhaustive search (except on the borders), and the grid hits many frames. Answer the number of hits."
	| ruler bounds hits mismatches |
	ruler := aPresenter layersPresenter flameRuler.
	bounds := ruler bounds.
	hits := 0.
	mismatches := OrderedCollection new.
	bounds left - 10 to: bounds right + 10 by: 3 do: [ :x |
		bounds top - 10 to: bounds bottom + 10 by: 5 do: [ :y |
			| point expected actual |
			point := x @ y.
			expected := self expectedFrameAt: point in: ruler.
			actual := ruler frameAtPoint: point.
			expected ifNotNil: [ hits := hits + 1 ].
			expected == actual ifFalse: [
				(self isOnAnEdgeOfAFrame: point in: ruler) ifFalse: [
					mismatches add: point -> { expected. actual } ] ] ] ].
	self assert: mismatches isEmpty description: 'Points with another frame than the exhaustive search: ' , (mismatches first: (3 min: mismatches size)) printString.
	^ hits
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> assertFrameOf: aName isAlignedOnItsParagraphLinesIn: aPresenter [
	"The frame starts at the top of the paragraph line of its first character and ends at the bottom of the paragraph line of its last character (1 pixel)."

	| textArea frame lines first last box |
	textArea := aPresenter layersPresenter sourceWidget textArea.
	frame := self frameOfEntityNamed: aName in: aPresenter.
	lines := textArea paragraph lines.
	first := lines detect: [ :each |
			         each first <= frame interval first and: [
				         frame interval first <= each last ] ].
	last := lines detect: [ :each |
			        each first <= frame interval last and: [
				        frame interval last <= each last ] ].
	box := aPresenter layersPresenter flameRuler boundsOf: frame.
	self
		assert: box top
		closeTo: first top + textArea boundsInWorld top
		precision: 1.
	self
		assert: box bottom
		closeTo: last bottom + textArea boundsInWorld top
		precision: 1
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> assertFramesAligned: someNames in: aPresenter [
	"Each frame of the named entities starts at the top (1 pixel) of the paragraph line of its first line."

	| textArea |
	textArea := aPresenter layersPresenter sourceWidget textArea.
	someNames do: [ :name |
			| frame lineTop |
			frame := self frameOfEntityNamed: name in: aPresenter.
			lineTop := (textArea paragraph lines at: frame firstLine) top
			           + textArea boundsInWorld top.
			self
				assert: (aPresenter layersPresenter flameRuler boundsOf: frame) top
				closeTo: lineTop
				precision: 1 ]
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> assertPolygonsAlignedOnTheParagraphLinesIn: aPresenter [
	"Each polygon starts at the top of the paragraph line of its first line and ends at the bottom of the one of its last line (1 pixel). Answer the number of polygons."

	| ruler textArea lines offset |
	ruler := aPresenter layersPresenter flameRuler.
	textArea := aPresenter layersPresenter sourceWidget textArea.
	lines := textArea paragraph lines.
	offset := ruler smoothedOffset y.
	ruler smoothing areas do: [ :area |
			| range |
			range := ruler frameRanges at: area frame.
			self
				assert: area bounds top + offset
				closeTo: (lines at: range first) top + textArea boundsInWorld top
				precision: 1.
			self
				assert: area bounds bottom + offset
				closeTo:
				(lines at: range last) bottom + textArea boundsInWorld top
				precision: 1 ].
	^ ruler smoothing areas size
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> assertScrollbarFollowsThePaneOf: aPresenter [
	"The value of the thumb is the one of the pane, its size is the one of the visible share of the text."
	| pane bar |
	pane := self scrollPaneOf: aPresenter.
	bar := self scrollbarOf: aPresenter.
	self assert: bar value closeTo: pane vScrollbarValue precision: 0.01.
	self assert: (self intervalOf: bar) closeTo: pane vScrollbarInterval precision: 0.01.
	self assert: bar visible equals: pane vLeftoverScrollRange > 0
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> bringToFrontWindowOf: aPresenter [
	"Put the window of the test in front of the other ones (the windows of the user may be at the same place and would take the synthetic events)."

	(aPresenter layersPresenter flameRuler ownerThatIsA: SystemWindow)
		ifNotNil: [ :aWindow | aWindow comeToFront ]
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> centreOfPolygonOf: anEntityName in: aPresenter [
	"The centre of the bounds of the polygon of the entity, in screen coordinates."

	^ (self polygonOf: anEntityName in: aPresenter) bounds center
	  + aPresenter layersPresenter flameRuler smoothedOffset
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> clickAt: aPoint [
	"Dispatch a synthetic press and release of the left button at aPoint (screen coordinates)."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aPoint
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue).
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: aPoint
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> clickFrameOf: anEntity in: aPresenter [
	"Put the window in front (the windows of the user may take the synthetic events), scroll the text to the first line of the first frame of anEntity, wait until the frame is still and visible in the ruler, then click (press and release of the left button) near the top of this frame in the flame diagram."

	| layers ruler frame box previous target |
	self bringToFrontWindowOf: aPresenter.
	layers := aPresenter layersPresenter.
	ruler := layers flameRuler.
	frame := (ruler layout framesOf: anEntity) first.
	layers scrollToPosition: frame interval first.
	self waitUpTo: 300 until: [ false ].
	self waitUpTo: 3000 until: [
			box := ruler boundsOf: frame.
			target := box origin + (box width // 2 @ 4).
			(previous = box and: [ ruler bounds containsPoint: target ]) or: [
					previous := box.
					false ] ].
	self clickAt: target.
	self waitUpTo: 400 until: [ false ]
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> clickPolygonOf: anEntity in: aPresenter [
	"Put the window in front, scroll the text to the first line of the first frame of anEntity, wait until its polygon is still, then click (press and release of the left button) at the centre of the polygon."

	| layers ruler frame previous target |
	self bringToFrontWindowOf: aPresenter.
	layers := aPresenter layersPresenter.
	ruler := layers flameRuler.
	frame := (ruler layout framesOf: anEntity) first.
	layers scrollToPosition: frame interval first.
	self waitUpTo: 300 until: [ false ].
	self waitUpTo: 3000 until: [
			target := (ruler smoothing areaOf: frame) bounds center
			          + ruler smoothedOffset.
			(previous = target and: [ ruler bounds containsPoint: target ])
				or: [
						previous := target.
						false ] ].
	self clickAt: target.
	self waitUpTo: 400 until: [ false ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> colorsOf: aPresenter [

	^ (aPresenter decorators collect: [ :each | each highlightColor ])
		  asArray
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> dragHandleOf: aPresenter toShare: aPercent [
	"Simulated drag of the resize handle of the Layers tab (press at the center of the handle, several moves, release) so that the diagram takes aPercent of the width (a number from 0 to 100, bounded by the ruler); the center of the handle ends under the mouse. The window of the test is put in front of the others first."

	| ruler bounds start target steps |
	self bringToFrontWindowOf: aPresenter.
	ruler := aPresenter layersPresenter flameRuler.
	bounds := ruler instVarNamed: 'widgetBounds'.
	start := ruler handleBounds center.
	target := (bounds right - (bounds width * aPercent / 100)
	           + (ruler handleWidth / 2)) rounded @ start y.
	self pressMouseAt: start.
	steps := 4.
	1 to: steps do: [ :each |
			self
				moveMouseTo: start + (target - start * each / steps) rounded
				buttons: 4 ].
	self releaseMouseAt: target.
	self waitUpTo: 500 until: [ false ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> expectedFrameAt: aPoint in: aRuler [
	"Exhaustive search: the frame whose rectangle holds aPoint (the frames of a column do not overlap), nil when none."
	^ aRuler layout frames
		  detect: [ :each |
			  (aRuler boundsOf: each) ifNotNil: [ :box | box containsPoint: aPoint ] ifNil: [ false ] ]
		  ifNone: [ nil ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> fileNamed: aBaseName of: aPresenter [

	^ aPresenter modelFiles files detect: [ :each |
		  each basename = aBaseName ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> frameColorOf: aName in: aPresenter [
	"The color of the first frame of the entity named aName in the flame diagram."
	| ruler |
	ruler := aPresenter layersPresenter flameRuler.
	^ ruler colorOf: (ruler layout framesOf: (entities at: aName)) first
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> frameOfEntityNamed: aName in: aPresenter [
	"The first frame of the flame diagram for the entity named aName."

	^ (aPresenter layersPresenter flameRuler layout framesOf:
		   (entities at: aName)) first
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> frameSamplesOf: aRuler [
	"The frames under a grid of points covering the ruler (an Array, in the order of the grid, nil where none)."

	^ Array streamContents: [ :stream |
			  aRuler bounds left to: aRuler bounds right by: 3 do: [ :x |
					  aRuler bounds top to: aRuler bounds bottom by: 5 do: [ :y |
					  stream nextPut: (aRuler frameAtPoint: x @ y) ] ] ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> guarded: aBlock [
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
MMCCoveragePresenterLayersTextTest >> intervalOf: aScrollBar [
	"The share of the track taken by the thumb (instance variable of the bar: no accessor)."
	^ aScrollBar instVarNamed: 'interval'
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> isOnAnEdgeOfAFrame: aPoint in: aRuler [
	"True when aPoint is on (or 1 pixel from) the border of the rectangle of a frame: the one pixel conventions of the search and of the rectangles may differ there."
	^ aRuler layout frames anySatisfy: [ :each |
		  (aRuler boundsOf: each)
			  ifNotNil: [ :box |
				  ((box expandBy: 1) containsPoint: aPoint) and: [
					  (box insetBy: 2) containsPoint: aPoint ] not ]
			  ifNil: [ false ] ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> layersKeyOf: aPresenter [

	^ aPresenter instVarNamed: 'layersKey'
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> legendTypeNamesOf: aPresenter [
	^ aPresenter layersPresenter legendMorph typeEntries collect: [ :each | each key ]
]

{ #category : 'fixture' }
MMCCoveragePresenterLayersTextTest >> lineStart: aLineNumber [

	^ 17 * (aLineNumber - 1) + 1
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> lineTopOf: aLineNumber in: aPresenter [
	"Top (in the coordinates of the paragraph) of the line aLineNumber of the source text."

	^ (aPresenter layersPresenter sourceWidget textArea paragraph lines
		   at: aLineNumber) top
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> longLinesText [
	"30 lines of 300 characters, far wider than any panel of the tests."

	^ String streamContents: [ :stream |
			  1 to: 30 do: [ :index |
					  stream
						  nextPutAll: 'line ';
						  nextPutAll: (index printPaddedWith: $0 to: 2).
					  stream nextPutAll: (String new: 290 withAll: $w).
					  stream nextPut: Character lf ] ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> manyLinesText [
	"300 lines of 17 characters (the line break included), far higher than any panel of the tests."

	^ String streamContents: [ :stream |
			  1 to: 300 do: [ :index |
					  stream
						  nextPutAll: 'line ';
						  nextPutAll: (index printPaddedWith: $0 to: 3);
						  nextPutAll: ' abcdefg';
						  nextPut: Character lf ] ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> moveMouseTo: aPoint buttons: someButtons [
	"Dispatch a synthetic move of the mouse to aPoint (screen coordinates) with someButtons pressed (4: left button)."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseMoveEvent basicNew
			 setType: #mouseMove
			 startPoint: hand position
			 endPoint: aPoint
			 trail: { aPoint }
			 buttons: someButtons
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'fixture' }
MMCCoveragePresenterLayersTextTest >> multilineText [
	"40 lines of 17 characters (the line break included): line n starts at the character 17 * (n - 1) + 1."

	^ String streamContents: [ :stream |
			  1 to: 40 do: [ :index |
					  stream
						  nextPutAll: 'line ';
						  nextPutAll: (index printPaddedWith: $0 to: 2);
						  nextPutAll: ' abcdefgh';
						  nextPut: Character lf ] ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> newPresenter [
	"Not opened presenter on the inventory of the model (A.java shown), closed in tearDown."

	^ presenters add: (MMCCoveragePresenter forModel: model)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> openLayersOf: aPresenter [
	"Select the Layers tab and wait for the text, the tints and the flame diagram."

	aPresenter selectLayersTab.
	self waitUpTo: 3000 until: [
			(self tintMorphsOf: aPresenter) notEmpty and: [
				aPresenter layersPresenter flameRuler columnCount > 0 ] ].
	self waitUpTo: 500 until: [ false ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> paragraphLineCountOf: aPresenter [
	"Number of visual lines of the paragraph of the source text of the Layers tab."

	^ aPresenter layersPresenter sourceWidget textArea paragraph lines
		  size
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> polygonOf: anEntityName in: aPresenter [
	"The polygon (MMCFlameArea, coordinates of the paragraph) of the first frame of the entity named anEntityName."

	^ aPresenter layersPresenter flameRuler smoothing areaOf:
		  (self frameOfEntityNamed: anEntityName in: aPresenter)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> pressMouseAt: aPoint [
	"Dispatch a synthetic press of the left button at aPoint (screen coordinates), without release."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseDown
			 position: aPoint
			 which: 4
			 buttons: 4
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> releaseMouseAt: aPoint [
	"Dispatch a synthetic release of the left button at aPoint (screen coordinates)."

	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseButtonEvent new
			 setType: #mouseUp
			 position: aPoint
			 which: 4
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> rubricSegmentCountOf: aPresenter [
	"Number of decorations held by the Rubric text area of the flat view."

	^ aPresenter textPresenter adapter widget textArea segments size
]

{ #category : 'tests - flame width (real window)' }
MMCCoveragePresenterLayersTextTest >> rulerShareOf: aPresenter [
	"Share of the width of the source widget without the scroll bar (text and flame ruler) taken by the flame ruler."

	| layers |
	layers := aPresenter layersPresenter.
	^ layers flameRuler width / (layers sourceWidget width - layers scrollbarRuler width)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> scrollPaneOf: aPresenter [
	^ aPresenter layersPresenter scrollbarRuler scrollPane
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> scrollbarOf: aPresenter [
	^ aPresenter layersPresenter scrollbarRuler scrollbar
]

{ #category : 'running' }
MMCCoveragePresenterLayersTextTest >> setUp [
	"A temporary folder and a FamixJava model rooted in it: a/A.java (100 characters, the method onlyInA 1-50), b/B.java (120 characters, the class ClassB 1-90 holding the method methodB 10-40), c/C.java (referenced but absent: unreadable) and d/D.java (empty, referenced by the class ClassD)."

	super setUp.
	folder := FileLocator temp / ('mmc-layers-' , UUID new asString).
	folder ensureCreateDirectory.
	model := FamixJavaModel new.
	model rootFolder: folder asFileReference.
	entities := Dictionary new.
	presenters := OrderedCollection new.
	self writeText: (String new: 100 withAll: $x) to: 'a/A.java'.
	self writeText: self multilineText to: 'b/B.java'.
	self writeText: '' to: 'd/D.java'.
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
		to: 10.
	self
		add: FamixJavaClass
		named: 'ClassD'
		on: 'd/D.java'
		from: 1
		to: 10.
	self addSpreadRegions
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> singleLongLineText [
	"One line of 3000 characters, far wider than any panel of the tests (no line break)."

	^ String new: 3000 withAll: $z
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> smoothRulerOf: aPresenter [
	"The flame ruler of the Layers tab with Smooth checked (the diagram redrawn and the polygons computed)."

	| ruler |
	aPresenter layersPresenter smoothFlame: true.
	ruler := aPresenter layersPresenter flameRuler.
	self waitUpTo: 3000 until: [ ruler smoothing isNotNil ].
	self waitUpTo: 300 until: [ false ].
	^ ruler
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> systemWindowCount [

	^ World submorphs count: [ :each | each isSystemWindow ]
]

{ #category : 'helpers - smooth' }
MMCCoveragePresenterLayersTextTest >> taperedCornerOfPolygonOf: anEntityName in: aPresenter [
	"A point (screen coordinates) inside the bounds of the polygon of the entity, one pixel from its bottom right corner, which is cut by the oblique edge: outside the polygon."

	^ (self polygonOf: anEntityName in: aPresenter) bounds bottomRight
	  - (1 @ 1) + aPresenter layersPresenter flameRuler smoothedOffset
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> tearDown [
	"Close the windows of the presenters of the test only, forget the schemes of the models and delete the temporary folder."

	presenters do: [ :each |
			[ each window ifNotNil: [ :aWindow | aWindow close ] ]
				on: Error
				do: [ :e | e return ] ].
	MMCColorSchemeRegistry removeFor: model.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testAFrameOfOneLineCanBeClicked [

	| presenter |
	self addOneLineAndLongNamedRegions.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self
				assert:
				(self frameOfEntityNamed: 'oneLine' in: presenter) lineCount
				equals: 1.
			self clickFrameOf: (entities at: 'oneLine') in: presenter.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'oneLine').
			self
				assert: presenter layersPresenter flameRuler emphasizedEntity
				identicalTo: (entities at: 'oneLine') ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testAnExplicitFractionIsKeptWhenTheFileChanges [

	| presenter layers fraction |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self dragHandleOf: presenter toShare: 60.
			fraction := layers flameFraction.
			self deny: fraction isNil.
			presenter showFile: (self fileNamed: 'A.java' of: presenter).
			self waitUpTo: 1000 until: [ false ].
			self assert: layers flameFraction equals: fraction.
			self assert: layers flameRuler flameFraction equals: fraction.
			presenter showFile: (self fileNamed: 'B.java' of: presenter).
			self waitUpTo: 1000 until: [ false ].
			self assert: layers flameFraction equals: fraction ]
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTextTest >> testApplyingTheLightThenTheDarkThemeWithTheLayersTabShownUpdatesTheColors [
	| presenter light dark legendLight |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	presenter applyTheme: #light.
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			light := self frameColorOf: 'ClassB' in: presenter.
			legendLight := presenter layersPresenter legendMorph typeEntries collect: [ :each | each value ].
			presenter applyTheme: #dark.
			self waitUpTo: 1000 until: [ (self frameColorOf: 'ClassB' in: presenter) ~= light ].
			dark := self frameColorOf: 'ClassB' in: presenter.
			self deny: dark equals: light.
			self assert: dark equals: (presenter palette colorForType: 'Class' depth: 0).
			self deny: (presenter layersPresenter legendMorph typeEntries collect: [ :each | each value ]) equals: legendLight.
			self assert: presenter layersPresenter summaryTexts equals: presenter layeredSummaryRows.
			self assert: presenter isLayersKeyCurrent.
			presenter applyTheme: #light.
			self waitUpTo: 1000 until: [ (self frameColorOf: 'ClassB' in: presenter) = light ].
			self assert: (self frameColorOf: 'ClassB' in: presenter) equals: light.
			self assert: (presenter layersPresenter legendMorph typeEntries collect: [ :each | each value ]) equals: legendLight ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testBackToFlatAfterLayersKeepsTheDecorators [

	| presenter count segments colors |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			count := presenter decorators size.
			segments := self rubricSegmentCountOf: presenter.
			colors := self colorsOf: presenter.
			self assert: count > 0.
			self openLayersOf: presenter.
			self waitUpTo: 500 until: [ false ].
			presenter selectFlatTab.
			self waitUpTo: 500 until: [ false ].
			self assert: presenter decorators size equals: count.
			self
				assert: (self rubricSegmentCountOf: presenter)
				equals: segments.
			self assert: (self colorsOf: presenter) equals: colors ]

]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testBalloonOnAnEmptyZoneOfTheFlameRulerIsIgnoredWithoutError [

	| presenter ruler empty hand |
	self addOneLineAndLongNamedRegions.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			empty := ruler bounds bottomRight - (2 @ 2).
			(ruler frameAtPoint: empty) ifNotNil: [
				empty := ruler bounds topRight + (-2 @ 2) ].
			(ruler frameAtPoint: empty) ifNotNil: [ self skip: 'no empty zone' ].
			self moveMouseTo: empty buttons: 0.
			hand := ruler currentWorld activeHand.
			self assert: (ruler tooltipAt: empty) isNil.
			self deny: ruler wantsBalloon.
			self
				shouldnt: [
						hand spawnBalloonFor: ruler.
						ruler showBalloon: ruler balloonText hand: hand.
						ruler showBalloon: nil.
						ruler showBalloon: '' ]
				raise: Error.
			self moveMouseTo: ruler handleBounds center buttons: 0.
			self deny: ruler wantsBalloon.
			self shouldnt: [ hand spawnBalloonFor: ruler ] raise: Error ]
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTextTest >> testChangesMadeOnFlatAreAppliedWhenTheLayersTabIsSelectedInARealWindow [
	"The scheme changes (override, hidden type) and the theme while Flat is shown: the Layers tab is not touched, then it is rebuilt when selected (frames, legend, tints, summary)."
	| presenter overlay before |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			overlay := self tintOverlayOf: presenter.
			before := self frameColorOf: 'methodB' in: presenter.
			presenter selectFlatTab.
			self waitUpTo: 300 until: [ false ].
			presenter colorScheme overrideAt: 'Method' put: (Color r: 0.9 g: 0.1 b: 0.1).
			presenter colorScheme hideType: 'Class'.
			presenter applyTheme: (presenter theme = #dark ifTrue: [ #light ] ifFalse: [ #dark ]).
			self waitUpTo: 300 until: [ false ].
			self assert: (self tintOverlayOf: presenter) identicalTo: overlay.
			self deny: presenter isLayersKeyCurrent.
			self openLayersOf: presenter.
			self assert: presenter isLayersKeyCurrent.
			self deny: (self tintOverlayOf: presenter) identicalTo: overlay.
			self assert: presenter layersPresenter flameRuler columnCount equals: 1.
			self deny: (self frameColorOf: 'methodB' in: presenter) equals: before.
			self assert: (self legendTypeNamesOf: presenter) asArray equals: #( 'Method' ).
			self assert: presenter layersPresenter summaryTexts equals: presenter layeredSummaryRows ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testCheckingSmoothMakesTheRulerSmoothedAndUncheckingGivesTheRectanglesBack [

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			layers smoothFlame: true.
			self waitUpTo: 1000 until: [ layers flameRuler smoothed ].
			self assert: layers smoothFlame.
			self assert: layers flameRuler smoothed.
			self assert: layers flameRuler smoothing isNotNil.
			layers smoothFlame: false.
			self waitUpTo: 1000 until: [ layers flameRuler smoothed not ].
			self deny: layers smoothFlame.
			self deny: layers flameRuler smoothed ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testCheckingWrapLinesWrapsTheSourceTextAndTheFramesFollowTheLines [
	"On a file of one long line the wrapped paragraph has several visual lines; the frames start and end on the lines of their characters."

	| presenter before |
	self addSingleLongLineFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'F.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			before := self paragraphLineCountOf: presenter.
			self deny: presenter layersPresenter sourceWidget wrapped.
			self assert: before equals: 1.
			presenter layersPresenter wrapLines: true.
			self waitUpTo: 1000 until: [ false ].
			self assert: presenter layersPresenter wrapLines.
			self assert: presenter layersPresenter sourceWidget wrapped.
			self assert: (self paragraphLineCountOf: presenter) > before.
			self
				assertFrameOf: 'wholeLine'
				isAlignedOnItsParagraphLinesIn: presenter.
			self
				assertFrameOf: 'startOfLine'
				isAlignedOnItsParagraphLinesIn: presenter.
			self assert: (presenter layersPresenter flameRuler boundsOf:
					 (self frameOfEntityNamed: 'wholeLine' in: presenter)) height
				> (presenter layersPresenter flameRuler boundsOf:
						 (self frameOfEntityNamed: 'startOfLine' in: presenter)) height ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testClickOnAFrameSelectsTheEntityInTheTreeAndEmphasizesIt [

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self clickFrameOf: (entities at: 'spread2') in: presenter.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'spread2').
			self
				assert: layers flameRuler emphasizedEntity
				identicalTo: (entities at: 'spread2').
			self assert: (layers instVarNamed: 'emphasisMorphs') size equals: 1.
			self clickFrameOf: (entities at: 'spread4') in: presenter.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'spread4').
			self
				assert: layers flameRuler emphasizedEntity
				identicalTo: (entities at: 'spread4') ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testClickOnAFrameStillSelectsTheEntityAndHasATooltipOutOfTheHandle [

	| presenter ruler box |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self clickFrameOf: (entities at: 'spread3') in: presenter.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'spread3').
			box := ruler boundsOf:
				       (self frameOfEntityNamed: 'spread3' in: presenter).
			self moveMouseTo: box center buttons: 0.
			self deny: (ruler isOverResizeHandle: box center).
			self assert: ruler balloonText isNotNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testClickOnAPartlyHiddenFrameScrollsTheTextToItsFirstLine [
	"The first line of spread1 (line 8) is cut at the top of the viewport; clicking its visible bottom part selects it and scrolls the text so that its first line is visible."

	| presenter pane frame box top |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			frame := self frameOfEntityNamed: 'spread1' in: presenter.
			pane := presenter layersPresenter sourceWidget scrollPane.
			top := self lineTopOf: frame firstLine in: presenter.
			pane scrollBy: 0 @ (pane offset y - (top + 4)).
			self waitUpTo: 500 until: [ false ].
			self assert: pane offset y > top.
			box := presenter layersPresenter flameRuler boundsOf: frame.
			self clickAt: box left + (box width // 2) @ (box bottom - 4).
			self waitUpTo: 500 until: [ false ].
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'spread1').
			self assert: pane offset y <= top ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testClickOnAPolygonSelectsTheEntityInTheTree [

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self smoothRulerOf: presenter.
			self clickPolygonOf: (entities at: 'spread2') in: presenter.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'spread2').
			self
				assert: layers flameRuler emphasizedEntity
				identicalTo: (entities at: 'spread2').
			self clickPolygonOf: (entities at: 'spread4') in: presenter.
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: (entities at: 'spread4') ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testClickOnTheHandleSelectsNothingAndHasNoTooltip [

	| presenter ruler before center |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			before := presenter treePresenter selection selectedItem.
			center := ruler handleBounds center.
			self clickAt: center.
			self waitUpTo: 400 until: [ false ].
			self
				assert: presenter treePresenter selection selectedItem
				identicalTo: before.
			self assert: (ruler tooltipAt: center) isNil.
			self moveMouseTo: center buttons: 0.
			self assert: ruler balloonText isNil ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testClickingTheSmoothCheckBoxChecksIt [
	"The check box really drives the ruler (its state changes, not only the setter)."

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			layers smoothCheckBox state: true.
			self assert: layers flameRuler smoothed.
			self assert: layers smoothFlame.
			layers smoothCheckBox state: false.
			self deny: layers flameRuler smoothed ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testClickingTheTrackBelowTheThumbPagesDownAndAboveItPagesUp [
	| presenter layers pane bar offset |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			layers := presenter layersPresenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			self assert: pane offset y equals: 0.
			self clickAt: bar pagingArea bounds bottomCenter - (0 @ 4).
			self waitUpTo: 500 until: [ false ].
			offset := pane offset y.
			self assert: offset > 0.
			self assertScrollbarFollowsThePaneOf: presenter.
			self clickAt: bar pagingArea bounds topCenter + (0 @ 4).
			self waitUpTo: 500 until: [ false ].
			self assert: pane offset y < offset.
			self assertScrollbarFollowsThePaneOf: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testColumnWidthSharesTheRulerWidthWithinTheMinimumAndTheMaximum [
	"The minimum and the maximum are the ones of MMCFlameLayout (half the default column width, three times it); the column width is the share of the ruler between them, and the frames are one column wide, side by side."
	| presenter ruler frame box |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self
				assert: ruler minimumColumnWidth
				equals: MMCFlameLayout minimumColumnWidth.
			self
				assert: ruler maximumColumnWidth
				equals: MMCFlameLayout maximumColumnWidth.
			self assert: ruler columnWidth equals: (MMCFlameLayout
					 columnWidthFor: ruler width - ruler horizontalPadding - 2
					 columns: ruler columnCount
					 minimum: ruler minimumColumnWidth
					 maximum: ruler maximumColumnWidth).
			self assert: ruler columnWidth >= ruler minimumColumnWidth.
			self assert: ruler columnWidth <= ruler maximumColumnWidth.
			self assert: ruler barWidth equals: ruler columnWidth.
			frame := self frameOfEntityNamed: 'methodB' in: presenter.
			box := ruler boundsOf: frame.
			self assert: box width equals: ruler columnWidth.
			self
				assert: box left
				equals:
					(ruler boundsOf:
						 (self frameOfEntityNamed: 'ClassB' in: presenter)) right ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testCursorInTheTextPutsForwardTheFramesCoveringItsLine [
	"Cursor on the line 2 (ClassB and methodB cover it): both are full, methodB (the deepest) is accented, the other frames are dimmed."

	| presenter ruler classB methodB spread |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self assert: ruler emphasizedEntity isNil.
			classB := self frameOfEntityNamed: 'ClassB' in: presenter.
			methodB := self frameOfEntityNamed: 'methodB' in: presenter.
			spread := self frameOfEntityNamed: 'spread2' in: presenter.
			presenter layersPresenter sourcePresenter cursorPositionIndex:
				(self lineStart: 2) + 3.
			self waitUpTo: 1000 until: [ ruler cursorDeepestFrame notNil ].
			self assert: ruler cursorDeepestFrame identicalTo: methodB.
			self assert: ruler cursorFrames size equals: 2.
			self assert: (ruler cursorFrames includes: classB).
			self assert: (ruler cursorFrames includes: methodB).
			self assert: (ruler alphaOf: classB) equals: 1.
			self assert: (ruler alphaOf: methodB) equals: 1.
			self assert: (ruler alphaOf: spread) < 1.
			self assert: (ruler isAccented: methodB).
			self deny: (ruler isAccented: classB).
			self deny: (ruler isAccented: spread).
			presenter layersPresenter sourcePresenter cursorPositionIndex:
				(self lineStart: 9) + 3.
			self waitUpTo: 1000 until: [ ruler cursorDeepestFrame == spread ].
			self assert: ruler cursorFrames size equals: 1 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testDefaultColumnIsCompactAndTheRulerNatural [
	"By default a column is defaultColumnWidth wide and the ruler is its columns plus the handle and the padding."

	| presenter ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self assert: ruler columnCount > 0.
			self
				assert: ruler columnWidth
				equals: MMCFlameLayout defaultColumnWidth.
			self assert: ruler width equals: (MMCFlameLayout
					 naturalRulerWidthFor: ruler columnCount
					 columnWidth: MMCFlameLayout defaultColumnWidth
					 handle: ruler handleWidth
					 padding: ruler horizontalPadding - ruler handleWidth + 2) ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testDoubleClickOnTheHandleGivesBackTheDefaultFraction [
	"Double click on the handle: back to the automatic (nil) fraction and the natural width."

	| presenter ruler start |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self dragHandleOf: presenter toShare: 30.
			self
				assert: presenter layersPresenter flameFraction
				closeTo: 0.3
				precision: 0.02.
			ruler := presenter layersPresenter flameRuler.
			start := ruler handleBounds center.
			self pressMouseAt: start.
			self releaseMouseAt: start.
			self pressMouseAt: start.
			self releaseMouseAt: start.
			self waitUpTo: 500 until: [ false ].
			self assert: presenter layersPresenter flameFraction isNil.
			self assert: ruler flameFraction isNil.
			self
				assert: ruler columnWidth
				equals: MMCFlameLayout defaultColumnWidth.
			self deny: ruler isDraggingHandle.
			self assert: World activeHand mouseFocus isNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testDragContinuesWhenTheMouseLeavesTheBandAndTheFocusIsReleasedAtMouseUp [

	| presenter ruler hand start initialShare widerFraction |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			hand := World activeHand.
			initialShare := self rulerShareOf: presenter.
			start := ruler handleBounds center.
			[
				self pressMouseAt: start.
				self assert: ruler isDraggingHandle.
				self assert: hand mouseFocus identicalTo: ruler.
				self moveMouseTo: start + (-60 @ 200) buttons: 4.
				self assert: ruler isDraggingHandle.
				widerFraction := presenter layersPresenter flameFraction.
				self deny: widerFraction isNil.
				self assert: widerFraction > initialShare.
				self moveMouseTo: start + (60 @ -200) buttons: 4.
				self assert:
					presenter layersPresenter flameFraction < widerFraction ]
				ensure: [ self releaseMouseAt: start + (60 @ -200) ].
			self deny: ruler isDraggingHandle.
			self assert: hand mouseFocus isNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testDragWidensTheColumnsAndSetsAnExplicitFraction [

	| presenter layers ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			ruler := layers flameRuler.
			self assert: layers flameFraction isNil.
			self dragHandleOf: presenter toShare: 70.
			self assert: layers flameFraction closeTo: 0.7 precision: 0.03.
			self assert: ruler flameFraction equals: layers flameFraction.
			self assert: ruler columnWidth > MMCFlameLayout defaultColumnWidth ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testDraggingTheHandleMovesTheFractionAndTheRulerWidth [
	"Real simulated drag towards 20, 50 and 85 percent: the ruler takes the share of the width; 85 is bounded by the 150 px (scaled) kept by the text at this width of window (so the assertion is an upper bound)."

	| presenter layers total |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			total := layers sourceWidget width - layers scrollbarRuler width.
			self dragHandleOf: presenter toShare: 20.
			self assert: layers flameFraction closeTo: 0.2 precision: 0.02.
			self
				assert: layers flameRuler width
				closeTo: total * 0.2
				precision: 3.
			self dragHandleOf: presenter toShare: 50.
			self assert: layers flameFraction closeTo: 0.5 precision: 0.02.
			self
				assert: layers flameRuler width
				closeTo: total * 0.5
				precision: 3.
			self dragHandleOf: presenter toShare: 85.
			self assert: layers flameRuler width <= (total * 0.85 + 3).
			self assert:
				layers flameRuler width
				<= (total - (MMCFontMetrics scaled: 150) + 3).
			self assert: layers flameFraction > 0.5.
			self deny: layers flameRuler isDraggingHandle ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testDraggingTheThumbScrollsTheTextAndTheFlame [
	"Press on the thumb, move it down by a quarter of the track, release: the text scrolls proportionally and the frames follow."
	| presenter layers pane bar frame before start target |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			layers := presenter layersPresenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			frame := self frameOfEntityNamed: 'lowMethod' in: presenter.
			before := (layers flameRuler boundsOf: frame) top.
			start := bar slider bounds center.
			target := start + (0 @ (bar pagingArea height // 4)).
			self pressMouseAt: start.
			1 to: 4 do: [ :each |
				self moveMouseTo: start + (target - start * each / 4) rounded buttons: 4 ].
			self releaseMouseAt: target.
			self waitUpTo: 500 until: [ false ].
			self assert: pane offset y > 0.
			self assert: bar value > 0.
			self assertScrollbarFollowsThePaneOf: presenter.
			self assert: (layers flameRuler boundsOf: frame) top equals: before - pane offset y ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFlameFractionIsAutomaticByDefault [
	"No explicit fraction: nil on the presenter and on the ruler."

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self assert: presenter layersPresenter flameFraction isNil.
			self assert:
				presenter layersPresenter flameRuler flameFraction isNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFlameRulerHasOneColumnPerLevel [

	| presenter ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self assert: ruler isInWorld.
			self
				assert: ruler columnCount
				equals: presenter layersPresenter geometry bandCount.
			self assert: ruler columnCount equals: 2.
			self assert: ruler width >= (ruler columnCount * ruler columnWidth) ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFlameRulerIsAtTheRightOfTheSourceText [

	| presenter ruler textMorph |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			textMorph := presenter layersPresenter sourceWidget textArea.
			self assert: (window adapter widget allMorphs includes: ruler).
			self assert: (window adapter widget allMorphs includes: textMorph).
			self assert: ruler bounds left > textMorph bounds right.
			self assert: ruler side equals: #right.
			self assert: ruler class key equals: #flameDiagram ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFractionDraggedIsKeptAfterChangingOfFileAndResizingTheWindow [

	| presenter widget |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self dragHandleOf: presenter toShare: 40.
			presenter showFile: (self fileNamed: 'A.java' of: presenter).
			self openLayersOf: presenter.
			self
				assert: presenter layersPresenter flameFraction
				closeTo: 0.4
				precision: 0.02.
			widget := window adapter widget.
			widget extent: widget extent + (160 @ 0).
			self waitUpTo: 1000 until: [ false ].
			self
				assert: presenter layersPresenter flameFraction
				closeTo: 0.4
				precision: 0.02.
			self
				assert: (self rulerShareOf: presenter)
				closeTo: 0.4
				precision: 0.03 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFractionOutOfBoundsIsBounded [
	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			layers flameFraction: 0.01.
			self assert: layers flameFraction closeTo: 0.05.
			layers flameFraction: 0.1.
			self assert: layers flameFraction closeTo: 0.1.
			layers flameFraction: 3.
			self assert: layers flameFraction closeTo: 0.85.
			layers flameFraction: nil.
			self assert: layers flameFraction isNil.
			self assert: layers flameRuler flameFraction isNil.
			layers flameFraction: 0.4.
			self assert: layers flameFraction closeTo: 0.4.
			self assert: layers flameRuler flameFraction closeTo: 0.4 ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> testFractionPersistsAfterChangingOfFile [

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			presenter layersPresenter flameFraction: 0.4.
			self waitUpTo: 500 until: [ false ].
			presenter showFile: (self fileNamed: 'A.java' of: presenter).
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self assert: layers flameFraction closeTo: 0.4.
			self
				assert: (self rulerShareOf: presenter)
				closeTo: 0.4
				precision: 0.03.
			presenter loadFile: (self fileNamed: 'B.java' of: presenter).
			self openLayersOf: presenter.
			self assert: presenter layersPresenter flameFraction closeTo: 0.4.
			self
				assert: (self rulerShareOf: presenter)
				closeTo: 0.4
				precision: 0.03 ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testFrameAtPointInTheMiddleOfABandInSmoothedModeIsTheFrameOfThatBand [
	"With Smooth checked, the point at the middle of a line of a frame (the ordinate of the middle of the line, the abscissa halfway between the boundaries of its column) is inside its band, far from any border: the frame under it is that frame, as well as its tooltip, for every frame of the diagram."

	| presenter ruler checked |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := self smoothRulerOf: presenter.
			checked := 0.
			ruler layout frames do: [ :frame |
					| area |
					area := ruler smoothing areaOf: frame.
					area ifNotNil: [
							area firstLine to: area lastLine do: [ :line |
									| y x point |
									y := ruler smoothing middleOfLine: line.
									x := (ruler smoothing xOf: frame column - 1 atY: y)
									     + (ruler smoothing xOf: frame column atY: y) / 2.
									point := x @ y + ruler smoothedOffset.
									self
										assert: (ruler frameAtPoint: point) == frame
										description:
											'Not the frame of the entity ' , frame entity printString
											, ' at the middle of the line ' , line printString.
									self assert: (ruler smoothedFrameAtPoint: point) == frame.
									checked := checked + 1 ] ] ].
			self assert: checked >= 3 ]
]

{ #category : 'tests - frame search' }
MMCCoveragePresenterLayersTextTest >> testFrameAtPointIsNilOutsideOfTheColumnsAndBelowTheText [
	| presenter ruler bounds |
	self addManyLinesFile.
	self addNestedRegionsOnManyLines.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			bounds := ruler bounds.
			self assert: (ruler frameAtPoint: (bounds left - 5) @ (bounds top + 20)) isNil.
			self assert: (ruler frameAtPoint: (bounds right + 5) @ (bounds top + 20)) isNil.
			self assert: (ruler frameAtPoint: bounds center x @ (bounds top - 30)) isNil.
			"The handle band, at the left edge, holds no frame"
			self assert: (ruler frameAtPoint: ruler handleBounds center) isNil.
			"Right of the last column: nothing, even on the lines of frames"
			self assert: (ruler frameAtPoint: (bounds right - 1) @ (bounds top + 20)) isNil ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testFrameAtPointIsNilOutsideThePolygonsInSmoothedMode [
	"At the tapered corner of a polygon (where the rectangle of the former mode would answer the frame), and in the empty zone at the right of the stack (the column of methodB is absent at the level of spread2)."

	| presenter ruler corner right |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			corner := self taperedCornerOfPolygonOf: 'methodB' in: presenter.
			"Rectangles: the frame methodB is under the corner of its box."
			self
				assert: (ruler frameAtPoint: corner)
				identicalTo: (self frameOfEntityNamed: 'methodB' in: presenter).
			ruler := self smoothRulerOf: presenter.
			self assert: (ruler frameAtPoint: corner) isNil.
			right := (self polygonOf: 'spread2' in: presenter) bounds
				         rightCenter + ruler smoothedOffset + (3 @ 0).
			self assert: (ruler frameAtPoint: right) isNil.
			self assert: (ruler tooltipAt: right) isNil.
			"Above and under the whole stack."
			self assert:
				(ruler frameAtPoint: ruler smoothedOffset - (0 @ 2)) isNil ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testFrameAtPointIsTheFrameAtTheCentreOfItsPolygon [

	| presenter ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := self smoothRulerOf: presenter.
			#( 'ClassB' 'methodB' 'spread1' 'spread2' ) do: [ :name |
					self
						assert:
						(ruler frameAtPoint:
							 (self centreOfPolygonOf: name in: presenter))
						identicalTo: (self frameOfEntityNamed: name in: presenter) ] ]
]

{ #category : 'tests - frame search' }
MMCCoveragePresenterLayersTextTest >> testFrameAtPointIsTheOneOfAnExhaustiveSearchBeforeAndAfterScrolling [
	"The binary search of frameAtPoint: answers what a pass over all the frames answers, for a grid of points, at the top of the text and scrolled."
	| presenter pane hits |
	self addManyLinesFile.
	self addNestedRegionsOnManyLines.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			hits := self assertFrameAtPointAgreesWithTheExhaustiveSearchIn: presenter.
			self assert: hits > 20.
			pane := self scrollPaneOf: presenter.
			#( 0.3 0.7 1 ) do: [ :value |
				pane vScrollbarValue: value.
				self waitUpTo: 500 until: [ false ].
				hits := self assertFrameAtPointAgreesWithTheExhaustiveSearchIn: presenter.
				self assert: hits > 0 ] ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testFrameAtPointOnALineBoundaryInSmoothedModeIsTheFrameOfThePolygon [
	"On the exact y of the top and bottom edges of a polygon (a boundary between two lines), on the vertices of the edge, the frame of the polygon is answered (the boundary belongs to both adjacent lines)."

	| presenter ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := self smoothRulerOf: presenter.
			#( 'methodB' 'spread1' 'spread2' ) do: [ :name |
					| bounds frame |
					bounds := (self polygonOf: name in: presenter) bounds.
					frame := self frameOfEntityNamed: name in: presenter.
					{
						bounds top.
						bounds bottom } do: [ :y |
							| edge |
							edge := (self polygonOf: name in: presenter) points select: [
								        :each | each y = y ].
							self assert: edge notEmpty.
							edge do: [ :each |
									self
										assert: (ruler frameAtPoint: each + ruler smoothedOffset) == frame
										description: name , ' at ' , each printString ] ] ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFrameTitleStaysSourceTextOnFlatAndLayers [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			{
				[ presenter selectFlatTab ].
				[ self openLayersOf: presenter ] } do: [ :select |
					select value.
					self waitUpTo: 300 until: [ false ].
					self
						assert: (window adapter widget allMorphs select: [ :each |
									 (each isKindOf: SpMorphicFrameLayoutMorph) and: [
										 each label asString = 'Source text' ] ]) size
						equals: 1 ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFramesOfOneLineAreAlignedOnTheirLineBeforeAndAfterScrolling [
	"Frames of one line (oneLine) as well as the others stay on the tint of their first line (1 pixel), at rest and after the text scrolled."

	| presenter pane rows names |
	names := #( 'ClassB' 'methodB' 'spread1' 'spread4' 'oneLine' ).
	self addOneLineAndLongNamedRegions.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self
				assert:
				(self frameOfEntityNamed: 'oneLine' in: presenter) lineCount
				equals: 1.
			rows := self alignmentRowsOf: presenter named: names.
			self assert: rows size equals: names size.
			pane := presenter layersPresenter sourceWidget scrollPane.
			2 timesRepeat: [
					rows do: [ :row |
							self assert: row third notNil.
							self assert: row second closeTo: row third precision: 1 ].
					self assert: pane vLeftoverScrollRange > 0.
					pane scrollBy: 0 @ (pane vLeftoverScrollRange // 2) negated.
					self waitUpTo: 500 until: [ false ].
					self assert: pane offset y > 0.
					rows := self alignmentRowsOf: presenter named: names ] ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> testFramesStayAlignedAfterChangingTheFraction [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			#( 0.2 0.85 ) do: [ :fraction |
					presenter layersPresenter flameFraction: fraction.
					self waitUpTo: 500 until: [ false ].
					(self alignmentRowsOf: presenter) do: [ :row |
							self assert: row third notNil.
							self assert: row second closeTo: row third precision: 1 ] ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFramesStayAlignedAfterDraggingTheHandle [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			#( 20 85 40 ) do: [ :percent |
					self dragHandleOf: presenter toShare: percent.
					(self alignmentRowsOf: presenter) do: [ :row |
							self assert: row third notNil.
							self assert: row second closeTo: row third precision: 1 ] ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFramesStayAlignedOnTheTintsBeforeAndAfterScrolling [
	"For five lines spread over the text, the top of the frame is the top of the tint morph starting on the same line (1 pixel), at rest and after the text scrolled."

	| presenter pane rows |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			rows := self alignmentRowsOf: presenter.
			self assert: rows size equals: 5.
			rows do: [ :row |
					self assert: row third notNil.
					self assert: row second closeTo: row third precision: 1 ].
			pane := presenter layersPresenter sourceWidget scrollPane.
			self assert: pane vLeftoverScrollRange > 0.
			pane scrollBy: 0 @ (pane vLeftoverScrollRange // 2) negated.
			self waitUpTo: 500 until: [ false ].
			self assert: pane offset y > 0.
			rows := self alignmentRowsOf: presenter.
			rows do: [ :row |
					self assert: row third notNil.
					self assert: row second closeTo: row third precision: 1 ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testFramesStayAlignedOnTheirLineOfLongLinesAfterResizing [
	"Without word wrap, the frames of regions starting on lines of 298 characters stay on the top of the paragraph line of their first character (1 pixel), at the initial width, after dragging the handle and after narrowing the window."

	| presenter widget names |
	names := #( 'long3' 'long10' 'long20' ).
	self writeText: self longLinesText to: 'e/E.java'.
	#( 3 10 20 ) with: names do: [ :line :name |
			self
				add: FamixJavaMethod
				named: name
				on: 'e/E.java'
				from: 298 * (line - 1) + 1
				to: 298 * (line - 1) + 50 ].
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'E.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			widget := window adapter widget.
			self assertFramesAligned: names in: presenter.
			#( 40 85 ) do: [ :percent |
					self dragHandleOf: presenter toShare: percent.
					self assertFramesAligned: names in: presenter ].
			widget extent: widget extent - (300 @ 0).
			self bringToFrontWindowOf: presenter.
			self waitUpTo: 1000 until: [ false ].
			self assertFramesAligned: names in: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testHandleCenterStaysUnderTheMouseWhileDragging [

	| presenter ruler target |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self dragHandleOf: presenter toShare: 40.
			target := (ruler instVarNamed: 'widgetBounds') right
			          - ((ruler instVarNamed: 'widgetBounds') width * 40 / 100
				           - (ruler handleWidth / 2)).
			self
				assert: ruler handleBounds center x
				closeTo: target
				precision: 3 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testHandleIsVisibleOverTheBackgroundOfTheText [
	"Two pixels of the band (its left part and its central line) differ from the background of the text."

	| presenter ruler form background band |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			form := ruler imageForm.
			background := ruler backdropColor.
			band := ruler handleBounds translateBy: ruler bounds origin negated.
			self assert:
				((form colorAt: band left + 1 @ (band top + 3)) diff: background)
				> 0.02.
			self assert:
				((form colorAt: band center x @ (band top + 3)) diff: background)
				> 0.02.
			self assert:
				((form colorAt: band center x @ band center y) diff: background)
				> 0.02 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testHandleStaysAtTheLeftEdgeOfTheRuler [

	| presenter ruler handle |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			#( 0.3 0.65 ) do: [ :fraction |
					presenter layersPresenter flameFraction: fraction.
					self waitUpTo: 500 until: [ false ].
					handle := ruler handleBounds.
					self assert: handle left equals: ruler bounds left.
					self assert: handle top equals: ruler bounds top.
					self assert: handle width equals: ruler handleWidth.
					self assert: handle height equals: ruler bounds height.
					self assert:
						(ruler isOverResizeHandle: handle leftCenter + (1 @ 0)).
					self assert: (ruler isOverResizeHandle: handle center).
					self deny:
						(ruler isOverResizeHandle: handle leftCenter - (2 @ 0)).
					self deny:
						(ruler isOverResizeHandle: handle rightCenter + (3 @ 0)).
					self assert: ruler bounds left
						> presenter layersPresenter sourceWidget textArea bounds right ] ]
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTextTest >> testHidingATypeWithTheLayersTabShownUpdatesFramesLegendTintsAndSummary [
	| presenter rowsBefore tintsBefore |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			rowsBefore := presenter layersPresenter summaryTexts.
			tintsBefore := (self tintOverlayOf: presenter) tints size.
			self assert: (self legendTypeNamesOf: presenter) asArray sorted equals: #( 'Class' 'Method' ).
			presenter colorScheme hideType: 'Class'.
			self waitUpTo: 1000 until: [ (presenter layersPresenter flameRuler layout framesOf: (entities at: 'ClassB')) isEmpty ].
			self assert: (presenter layersPresenter flameRuler layout framesOf: (entities at: 'ClassB')) isEmpty.
			self assert: presenter layersPresenter flameRuler columnCount equals: 1.
			self assert: (self legendTypeNamesOf: presenter) asArray equals: #( 'Method' ).
			self assert: presenter layersPresenter summaryTexts equals: presenter layeredSummaryRows.
			self deny: presenter layersPresenter summaryTexts equals: rowsBefore.
			self assert: (self tintOverlayOf: presenter) tints size ~= tintsBefore.
			presenter colorScheme showType: 'Class'.
			self waitUpTo: 1000 until: [ presenter layersPresenter flameRuler columnCount = 2 ].
			self assert: presenter layersPresenter flameRuler columnCount equals: 2.
			self assert: (self legendTypeNamesOf: presenter) asArray sorted equals: #( 'Class' 'Method' ).
			self assert: (self tintOverlayOf: presenter) tints size equals: tintsBefore ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testHoveringAFrameOfTheFlameRulerShowsItsBalloonThroughMorphic [
	"The real Morphic path (mouse entering the ruler, balloon alarm of the hand, delay) on a frame: a balloon with the tooltip of the frame is shown, and no new window (debugger) appears. The mouse enters the ruler from the text, away from the handle."

	| presenter ruler frame box target windows balloons |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			frame := (ruler layout framesOf: (entities at: 'ClassB')) first.
			presenter layersPresenter scrollToPosition: frame interval first.
			self waitUpTo: 300 until: [ false ].
			box := ruler boundsOf: frame.
			target := box origin + (box width // 2 @ 4).
			windows := World submorphs select: [ :each | each isSystemWindow ].
			self moveMouseTo: ruler bounds left - 20 @ target y buttons: 0.
			self waitUpTo: 200 until: [ false ].
			self moveMouseTo: target buttons: 0.
			self assert: ruler wantsBalloon.
			self waitUpTo: ruler balloonHelpDelayTime + 3000 until: [
					World submorphs anySatisfy: [ :each |
						each isKindOf: SimpleBalloonMorph ] ].
			balloons := World submorphs select: [ :each |
				            each isKindOf: SimpleBalloonMorph ].
			self assert: balloons size equals: 1.
			self assert:
				((balloons first allMorphs select: [ :each |
					  each isKindOf: TextMorph ]) anySatisfy: [ :each |
					 each text asString = (ruler tooltipAt: target) ]).
			balloons do: [ :each | each delete ].
			self
				assert: (World submorphs select: [ :each | each isSystemWindow ])
				equals: windows ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testLayersRenderingIsLazyWhileFlatIsSelected [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self assert: (self layersKeyOf: presenter) isNil.
			self assert: (self tintMorphsOf: presenter) isEmpty.
			self assert: presenter layersPresenter geometry isNil.
			self openLayersOf: presenter.
			self assert: (self layersKeyOf: presenter) notNil.
			self assert: (self tintMorphsOf: presenter) notEmpty ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testLayersTabHasOneTintOverlayDrawingEveryPlanTint [
	"One morph in the text area draws all the tints (no more one morph per tint)."
	| presenter plan overlay |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			plan := MMCLayerTintPlan for: presenter fileCoverage layerProfile.
			self assert: plan tints size > 1.
			overlay := self tintOverlayOf: presenter.
			self assert: overlay notNil.
			self
				assert: (presenter layersPresenter sourceWidget textArea submorphs
						 count: [ :each | each isKindOf: MMCTintOverlayMorph ])
				equals: 1.
			self assert: overlay tints size equals: plan tints size.
			self
				assert: (self tintPlanOf: presenter) tints size
				equals: plan tints size.
			self
				assert: (presenter layersPresenter sourceWidget textArea segments
						 anySatisfy: [ :each | each isKindOf: MMCTintOverlayMorph ])
				equals: false ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testLayersTabShowsTheSourceText [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self
				assert: presenter layersPresenter sourcePresenter text
				equals: presenter fileCoverage text.
			self
				assert: presenter layersPresenter sourcePresenter text
				equals: self multilineText.
			self assert: presenter layersPresenter sourceWidget isInWorld ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testLongNameIsTruncatedOrOmittedNeverOverflowingASmallFrame [

	| presenter ruler font frame available text |
	self addOneLineAndLongNamedRegions.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			font := ruler labelFont.
			frame := self
				         frameOfEntityNamed:
				         'aVeryLongMethodNameThatCannotFitInOneLineOfTheDiagram'
				         in: presenter.
			self assert: frame lineCount equals: 1.
			available := (ruler boundsOf: frame) height - 4.
			text := ruler labelTextOf: frame fitting: available.
			self assert: (text isEmpty or: [
					 (text endsWith: '…') and: [ text size < frame entity name size ] ]).
			self assert: (font widthOfString: text) <= available.
			self
				assert: (ruler labelTextOf: frame fitting: 10000)
				equals: frame entity name.
			self assert: (ruler labelTextOf: frame fitting: 0) isEmpty.
			ruler frames do: [ :each |
					available := (ruler boundsOf: each) height - 4.
					self assert:
						(font widthOfString:
							 (ruler labelTextOf: each fitting: available))
						<= (available max: 0) ] ]
]

{ #category : 'tests - performance' }
MMCCoveragePresenterLayersTextTest >> testOpeningTheLayersTabOfALargeFileIsFastAndItsFramesStayCheap [
	"Non regression of the performance: 3000 lines and 1000 regions. The Layers tab is ready in seconds (a generous bound, the machine and the image may be busy), drawing the diagram of the visible lines and searching the frame under 1000 points are fast."
	| presenter ruler opening drawing searching form canvas |
	self addLargeFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'H.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			opening := Time millisecondsToRun: [
				           presenter selectLayersTab.
				           self waitUpTo: 60000 until: [
					           (self tintMorphsOf: presenter) notEmpty and: [
						           presenter layersPresenter flameRuler columnCount > 0 and: [
							           (presenter layersPresenter flameRuler boundsOf:
								            (self frameOfEntityNamed: 'method1' in: presenter))
								           notNil ] ] ] ].
			ruler := presenter layersPresenter flameRuler.
			self assert: ruler columnCount equals: 2.
			self assert: ruler layout frames size >= 1000.
			self assert: opening < 15000.
			form := Form extent: ruler extent depth: 32.
			canvas := FormCanvas on: form.
			canvas := canvas copyOffset: ruler bounds origin negated.
			drawing := Time millisecondsToRun: [ 20 timesRepeat: [ ruler drawOn: canvas ] ].
			self assert: drawing < 2000.
			searching := Time millisecondsToRun: [
				             1 to: 1000 do: [ :index |
					             ruler frameAtPoint:
						             ruler bounds left + 30 @ (ruler bounds top + index) ] ].
			self assert: searching < 1000 ]
]

{ #category : 'tests - settings' }
MMCCoveragePresenterLayersTextTest >> testOverridingATypeColorWithTheLayersTabShownUpdatesTheDiagramAndTheLegendAtOnce [
	| presenter before overlay |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			before := self frameColorOf: 'methodB' in: presenter.
			overlay := self tintOverlayOf: presenter.
			presenter colorScheme overrideAt: 'Method' put: (Color r: 0.1 g: 0.2 b: 0.9).
			self waitUpTo: 1000 until: [ (self frameColorOf: 'methodB' in: presenter) ~= before ].
			self deny: (self frameColorOf: 'methodB' in: presenter) equals: before.
			self
				assert: (self frameColorOf: 'methodB' in: presenter)
				equals: (presenter palette colorForType: 'Method' depth: 1).
			self
				assert: ((presenter layersPresenter legendMorph typeEntries detect: [ :each | each key = 'Method' ]) value)
				equals: (presenter palette colorForType: 'Method' depth: 0).
			self deny: (self tintOverlayOf: presenter) identicalTo: overlay.
			self assert: (self tintOverlayOf: presenter) tints size equals: (self tintPlanOf: presenter) tints size.
			self assert: presenter isLayersKeyCurrent.
			"The text and the frames are still aligned after the rebuild"
			(self alignmentRowsOf: presenter) do: [ :row |
				self assert: row third notNil.
				self assert: row second closeTo: row third precision: 1 ] ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testPolygonsStayAlignedOnTheLinesAfterScrolling [

	| presenter ruler before |
	self addManyLinesFile.
	self addNestedRegionsOnManyLines.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := self smoothRulerOf: presenter.
			before := self assertPolygonsAlignedOnTheParagraphLinesIn:
				          presenter.
			self assert: before > 5.
			#( 20 60 120 250 5 ) do: [ :line |
					presenter layersPresenter scrollToPosition:
						(self lineStart: line).
					self waitUpTo: 400 until: [ false ].
					self assert: ruler smoothed.
					self assertPolygonsAlignedOnTheParagraphLinesIn: presenter ].
			"The polygon of a frame in view is under its lines on the screen."
			presenter layersPresenter scrollToPosition: (self lineStart: 60).
			self waitUpTo: 400 until: [ false ].
			self
				assert:
				(ruler frameAtPoint:
					 (self centreOfPolygonOf: 'secondM' in: presenter))
				identicalTo: (self frameOfEntityNamed: 'secondM' in: presenter) ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testPolygonsStayAlignedOnTheLinesAfterWrapping [

	| presenter ruler before |
	self addSingleLongLineFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'F.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := self smoothRulerOf: presenter.
			self assertPolygonsAlignedOnTheParagraphLinesIn: presenter.
			presenter layersPresenter wrapLines: true.
			self waitUpTo: 1000 until: [ false ].
			self assert: (self paragraphLineCountOf: presenter) > 1.
			before := self assertPolygonsAlignedOnTheParagraphLinesIn:
				          presenter.
			self assert: before equals: 2.
			self assert:
				(self polygonOf: 'wholeLine' in: presenter) bounds height
				> (self polygonOf: 'startOfLine' in: presenter) bounds height.
			presenter layersPresenter wrapLines: false.
			self waitUpTo: 1000 until: [ false ].
			self assertPolygonsAlignedOnTheParagraphLinesIn: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testProportionIsKeptAfterResizingTheWindow [

	| presenter widget before |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			presenter layersPresenter flameFraction: 0.5.
			self waitUpTo: 500 until: [ false ].
			widget := window adapter widget.
			before := presenter layersPresenter flameRuler width.
			widget extent: widget extent + (160 @ 0).
			self
				waitUpTo: 1000
				until: [ presenter layersPresenter flameRuler width ~= before ].
			self waitUpTo: 500 until: [ false ].
			self assert: presenter layersPresenter flameRuler width > before.
			self assert: presenter layersPresenter flameFraction closeTo: 0.5.
			self
				assert: (self rulerShareOf: presenter)
				closeTo: 0.5
				precision: 0.03 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testResizeCursorShowsOverTheHandleAndGoesAwayOutsideAndAfterLeaving [

	| presenter ruler hand center |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			hand := World activeHand.
			center := ruler handleBounds center.
			[
				self moveMouseTo: center buttons: 0.
				self assert: hand temporaryCursor isNotNil.
				self
					moveMouseTo: ruler bounds center + (ruler width // 3 @ 0)
					buttons: 0.
				self assert: hand temporaryCursor isNil.
				self moveMouseTo: center buttons: 0.
				self assert: hand temporaryCursor isNotNil.
				self
					moveMouseTo: window adapter widget bounds topLeft - (30 @ 30)
					buttons: 0.
				self assert: hand temporaryCursor isNil ] ensure: [
				hand showTemporaryCursor: nil ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testRulerWithoutLayoutHasNoTooltipNorBalloon [

	| ruler |
	ruler := MMCFlameRuler new.
	self assert: (ruler tooltipAt: 5 @ 5) isNil.
	self assert: ruler balloonText isNil.
	self deny: ruler wantsBalloon.
	ruler showBalloon: nil hand: nil.
	ruler showBalloon: '' hand: nil
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testSelectingAnEntityInTheTreeEmphasizesItsIntervalsInTheLayers [

	| presenter layers morphs |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self assert: (layers instVarNamed: 'emphasisMorphs') isEmpty.
			presenter selectEntityInTree: (entities at: 'spread3').
			self waitUpTo: 500 until: [ false ].
			self
				assert: layers flameRuler emphasizedEntity
				identicalTo: (entities at: 'spread3').
			morphs := layers instVarNamed: 'emphasisMorphs'.
			self assert: morphs size equals: 1.
			self assert: morphs first firstIndex equals: (self lineStart: 22).
			self
				assert:
				(presenter layerEmphasisIntervalsOf: (entities at: 'spread3'))
					asArray
				equals: { ((self lineStart: 22) to: (self lineStart: 26) - 1) }.
			presenter treePresenter unselectAll.
			self
				waitUpTo: 500
				until: [ (layers instVarNamed: 'emphasisMorphs') isEmpty ].
			self assert: (layers instVarNamed: 'emphasisMorphs') isEmpty.
			self assert: layers flameRuler emphasizedEntity isNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testSelectionInTheTreeAccentsTheFrameOfTheEntity [

	| presenter ruler classB methodB |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			classB := self frameOfEntityNamed: 'ClassB' in: presenter.
			methodB := self frameOfEntityNamed: 'methodB' in: presenter.
			self deny: (ruler isAccented: methodB).
			presenter selectEntityInTree: (entities at: 'methodB').
			self waitUpTo: 500 until: [ false ].
			self assert: (ruler isAccented: methodB).
			self deny: (ruler isAccented: classB).
			self assert: (ruler alphaOf: methodB) equals: 1.
			self assert: (ruler alphaOf: classB) < 1.
			presenter treePresenter unselectAll.
			self waitUpTo: 500 until: [ ruler emphasizedEntity isNil ].
			self deny: (ruler isAccented: methodB).
			self assert: ruler emphasizedEntity isNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testSettingTheFractionMovesTheRulerWidth [
	"Measured for 20, 50 and 85: the ruler takes the share of the width, the text keeps at least 150 px (scaled)."

	| presenter layers total |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			total := layers sourceWidget width - layers scrollbarRuler width.
			#( 20 50 85 ) do: [ :percent |
					| expected |
					layers flameFraction: percent / 100.
					self waitUpTo: 500 until: [ false ].
					self assert: layers flameFraction closeTo: percent / 100.
					expected := total * percent / 100 min:
						            total - (MMCFontMetrics scaled: 150).
					self
						assert: layers flameRuler width
						closeTo: expected
						precision: 2 ].
			self assert: (self rulerShareOf: presenter) < 0.85 ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testSmoothCheckBoxExistsAndIsUncheckedByDefault [

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self assert: layers smoothCheckBox isNotNil.
			self assert: layers smoothCheckBox label equals: 'Smooth'.
			self deny: layers smoothCheckBox state.
			self deny: layers smoothFlame.
			self deny: layers flameRuler smoothed.
			"The check box is a real widget of the window."
			self assert: layers smoothCheckBox adapter widget isNotNil.
			self assert: layers smoothCheckBox adapter widget isInWorld ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testSmoothStaysCheckedWhenTheFileChanges [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			presenter layersPresenter smoothFlame: true.
			self waitUpTo: 500 until: [ false ].
			presenter showFile: (self fileNamed: 'A.java' of: presenter).
			self openLayersOf: presenter.
			self assert: presenter layersPresenter smoothFlame.
			self assert: presenter layersPresenter flameRuler smoothed.
			presenter showFile: (self fileNamed: 'B.java' of: presenter).
			self openLayersOf: presenter.
			self assert: presenter layersPresenter smoothFlame.
			self assert: presenter layersPresenter flameRuler smoothed.
			self
				waitUpTo: 3000
				until: [ presenter layersPresenter flameRuler smoothing isNotNil ].
			self assert:
				presenter layersPresenter flameRuler smoothing areas isNotEmpty ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testSmoothStaysCheckedWhenTheTabChanges [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			presenter layersPresenter smoothFlame: true.
			self waitUpTo: 500 until: [ false ].
			2 timesRepeat: [
					presenter selectFlatTab.
					self waitUpTo: 300 until: [ false ].
					self deny: presenter isLayersTabSelected.
					self assert: presenter layersPresenter smoothFlame.
					self openLayersOf: presenter.
					self assert: presenter isLayersTabSelected.
					self assert: presenter layersPresenter smoothFlame.
					self assert: presenter layersPresenter flameRuler smoothed ] ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testSmoothStaysUncheckedWhenTheFileChanges [

	| presenter |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			presenter showFile: (self fileNamed: 'A.java' of: presenter).
			self openLayersOf: presenter.
			self deny: presenter layersPresenter smoothFlame.
			self deny: presenter layersPresenter flameRuler smoothed ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testSmoothingIsRebuiltAfterWrappingAndAfterChangingTheFractionAndKeptOtherwise [

	| presenter ruler first second third fourth |
	self addSingleLongLineFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'F.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := self smoothRulerOf: presenter.
			first := ruler smoothing.
			self assert: first isNotNil.
			"Kept while nothing changes."
			self assert: ruler smoothing identicalTo: first.
			self waitUpTo: 300 until: [ false ].
			self assert: ruler smoothing identicalTo: first.
			"Wrapping gives other lines."
			presenter layersPresenter wrapLines: true.
			self waitUpTo: 1000 until: [ false ].
			second := ruler smoothing.
			self deny: second == first.
			self assert: ruler smoothing identicalTo: second.
			"Another fraction gives other columns (the narrowest, then a wide one: the width of a column is bounded)."
			presenter layersPresenter flameFraction: 0.05.
			self waitUpTo: 500 until: [ false ].
			third := ruler smoothing.
			self deny: third == second.
			presenter layersPresenter flameFraction: 0.4.
			self waitUpTo: 500 until: [ false ].
			fourth := ruler smoothing.
			self deny: fourth == third.
			self deny: fourth columnWidth = third columnWidth.
			self assertPolygonsAlignedOnTheParagraphLinesIn: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testSourceTextIsNeverWrappedWhateverTheWidth [

	| presenter widget lineCount |
	self writeText: self longLinesText to: 'e/E.java'.
	self
		add: FamixJavaMethod
		named: 'longMethod'
		on: 'e/E.java'
		from: 1
		to: 100.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'E.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			lineCount := self paragraphLineCountOf: presenter.
			self deny: presenter layersPresenter sourceWidget wrapped.
			self assert: lineCount equals: self longLinesText lines size + 1.
			widget := window adapter widget.
			widget extent: 300 @ widget extent y.
			self waitUpTo: 1000 until: [ false ].
			self
				assert: (self paragraphLineCountOf: presenter)
				equals: lineCount.
			presenter showFile: (self fileNamed: 'B.java' of: presenter).
			self openLayersOf: presenter.
			presenter showFile: (self fileNamed: 'E.java' of: presenter).
			self openLayersOf: presenter.
			self deny: presenter layersPresenter sourceWidget wrapped.
			self
				assert: (self paragraphLineCountOf: presenter)
				equals: lineCount.
			self dragHandleOf: presenter toShare: 85.
			self
				assert: (self paragraphLineCountOf: presenter)
				equals: lineCount ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testTheScrollBarAndTheTextScrollTogether [
	"Scrolling the text moves the scroll bar; moving the scroll bar scrolls the text and the frames follow."

	| presenter layers bar widget frame before |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			widget := layers scrollbarRuler scrollPane.
			bar := layers scrollbarRuler scrollbar.
			self assert: widget vScrollbarValue equals: 0.
			self assert: bar value equals: 0.
			frame := self frameOfEntityNamed: 'lowMethod' in: presenter.
			before := (layers flameRuler boundsOf: frame) top.
			layers scrollToPosition: (self lineStart: 150).
			self waitUpTo: 500 until: [ false ].
			self assert: widget vScrollbarValue > 0.
			self
				assert: bar value
				closeTo: widget vScrollbarValue
				precision: 0.01.
			self assert: (layers flameRuler boundsOf: frame) top < before.
			widget vScrollbarValue: 0.
			self waitUpTo: 500 until: [ false ].
			self assert: bar value closeTo: 0 precision: 0.01.
			self assert: (layers flameRuler boundsOf: frame) top equals: before.
			bar setValue: 1.0.
			self waitUpTo: 500 until: [ false ].
			self assert: widget vScrollbarValue > 0.
			self assert: (layers flameRuler boundsOf: frame) top < before ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testTheScrollBarBandIsReservedEvenWhenThereIsNothingToScroll [

	| presenter layers |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'A.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			self assert: layers scrollbarRuler width equals: 13.
			self
				assert: layers scrollbarRuler bounds right
				equals: layers sourceWidget bounds right.
			self assert:
				layers flameRuler bounds right
				<= layers scrollbarRuler bounds left ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testTheScrollBarIsAtTheRightEdgeOfTheWidgetRightOfTheFlameRuler [

	| presenter layers bar |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			layers := presenter layersPresenter.
			bar := layers scrollbarRuler scrollbar.
			self assert: layers scrollbarRuler width equals: 13.
			self assert: bar bounds left >= layers flameRuler bounds right.
			self
				assert: bar bounds right
				equals: layers sourceWidget bounds right.
			self
				assert: layers scrollbarRuler bounds right
				equals: layers sourceWidget bounds right.
			self assert: bar visible ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testTheScrollbarFollowsTheFileShown [
	"A file with nothing to scroll hides the bar; a file with many lines shows it again, back at the top."
	| presenter pane bar |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'A.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			self deny: bar visible.
			self assertScrollbarFollowsThePaneOf: presenter.
			presenter showFile: (self fileNamed: 'G.java' of: presenter).
			self waitUpTo: 3000 until: [ bar visible ].
			self assert: bar visible.
			self assertScrollbarFollowsThePaneOf: presenter.
			pane vScrollbarValue: 1.
			self waitUpTo: 500 until: [ false ].
			self assert: bar value > 0.9.
			presenter showFile: (self fileNamed: 'A.java' of: presenter).
			self waitUpTo: 3000 until: [ bar visible not ].
			self deny: bar visible.
			self assertScrollbarFollowsThePaneOf: presenter ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testTheScrollbarFollowsTheWrapLinesChange [
	"On the file of one long line: unwrapped, nothing to scroll; wrapped, the paragraph has more lines and the bar and the pane agree (value, interval, visibility) after the change and after unwrapping."
	| presenter |
	self addSingleLongLineFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'F.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self assertScrollbarFollowsThePaneOf: presenter.
			presenter layersPresenter wrapLines: true.
			self waitUpTo: 1000 until: [ false ].
			self assertScrollbarFollowsThePaneOf: presenter.
			presenter layersPresenter wrapLines: false.
			self waitUpTo: 1000 until: [ false ].
			self assertScrollbarFollowsThePaneOf: presenter.
			self deny: (self scrollbarOf: presenter) visible ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testTheThumbSizeFollowsTheWindowResizing [
	"A window taller shows more lines: the thumb gets bigger; shorter: smaller. The bar keeps the pane (value and interval)."
	| presenter pane bar widget before after |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			widget := window adapter widget.
			before := (self intervalOf: bar).
			widget extent: widget extent + (0 @ 200).
			self waitUpTo: 1000 until: [ (self intervalOf: bar) > before ].
			self assert: (self intervalOf: bar) > before.
			self assertScrollbarFollowsThePaneOf: presenter.
			after := (self intervalOf: bar).
			widget extent: widget extent - (0 @ 300).
			self waitUpTo: 1000 until: [ (self intervalOf: bar) < after ].
			self assert: (self intervalOf: bar) < after.
			self assertScrollbarFollowsThePaneOf: presenter ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testTheThumbSizeIsTheVisibleShareOfTheText [
	"The interval of the bar is the height of the viewport over the height of the text (300 lines of 17 pixels or so), and the thumb takes this share of the track (at least a minimum size)."
	| presenter pane bar share |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			self assert: bar visible.
			share := pane height / (pane height + pane vLeftoverScrollRange).
			self assert: (self intervalOf: bar) closeTo: share precision: 0.02.
			self assert: (self intervalOf: bar) < 0.5.
			self
				assert: bar slider height / bar pagingArea height
				closeTo: (self intervalOf: bar)
				precision: 0.15 ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> testThereIsNoMoreFlameWidthSlider [
	"The horizontal slider (and its label) was replaced by the resize handle of the ruler."

	| presenter |
	presenter := self newPresenter.
	self deny: (presenter layersPresenter respondsTo: #fractionSlider).
	self deny: (presenter layersPresenter respondsTo: #fractionLabel).
	self deny: (presenter layersPresenter class includesSelector:
			 #initializeFractionSlider).
	self assert: (presenter layersPresenter respondsTo: #flameFraction:)
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testTogglingSmoothRaisesNoErrorAndNoDrawError [
	"Several switches in both directions, each time with a real redraw of the world and of the ruler on a canvas: no error, the ruler never marked as in error by Morphic, no window (debugger) opened (checked by withOpenWindowOf:do:)."

	| presenter ruler canvas |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			canvas := (Form extent: World extent) getCanvas.
			#( true false true true false true ) do: [ :state |
					self
						shouldnt: [
								presenter layersPresenter smoothFlame: state.
								self waitUpTo: 300 until: [ false ].
								ruler fullDrawOn: canvas ]
						raise: Error.
					self assert: ruler smoothed equals: state.
					self deny: (ruler hasProperty: #errorOnDraw).
					self deny:
						(presenter layersPresenter sourceWidget hasProperty:
							 #errorOnDraw) ] ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testTogglingSmoothSeveralTimesGivesBackTheRectanglesHitTestAndNeverMarksADrawError [
	"Smooth on, off, on, off, with a real redraw of the ruler (fullDrawOn:) at each step: no error on draw, and each time it is unchecked, the frame under every point of a grid is the one of the rectangles mode, as before the first check."

	| presenter ruler canvas before |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			canvas := (Form extent: World extent) getCanvas.
			before := self frameSamplesOf: ruler.
			#( true false true false ) do: [ :state |
					presenter layersPresenter smoothFlame: state.
					self waitUpTo: 300 until: [ false ].
					self shouldnt: [ ruler fullDrawOn: canvas ] raise: Error.
					self assert: ruler smoothed equals: state.
					self deny: (ruler hasProperty: #errorOnDraw).
					state ifFalse: [
						self assert: (self frameSamplesOf: ruler) equals: before ] ] ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testTooltipDepthIsOneBasedLikeTheHtmlExport [
	"The tooltip of a frame of the outermost column says 'Depth 1', the one of the 2nd column 'Depth 2' (as the HTML export)."

	| presenter ruler outer inner |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			outer := self frameOfEntityNamed: 'ClassB' in: presenter.
			inner := self frameOfEntityNamed: 'methodB' in: presenter.
			self assert: outer column equals: 1.
			self assert: inner column equals: 2.
			self assert:
				((ruler tooltipAt: (ruler boundsOf: outer) center)
					 includesSubstring: 'Depth 1,').
			self assert:
				((ruler tooltipAt: (ruler boundsOf: inner) center)
					 includesSubstring: 'Depth 2,') ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testTooltipIsInThePolygonAndNotOutsideAndTheBalloonFollows [

	| presenter ruler inside outside |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			ruler := self smoothRulerOf: presenter.
			inside := self centreOfPolygonOf: 'methodB' in: presenter.
			outside := self taperedCornerOfPolygonOf: 'methodB' in: presenter.
			self assert: (ruler tooltipAt: inside) isNotNil.
			self assert:
				((ruler tooltipAt: inside) includesSubstring: 'methodB').
			self assert: (ruler tooltipAt: outside) isNil.
			self moveMouseTo: ruler bounds left - 20 @ inside y buttons: 0.
			self waitUpTo: 200 until: [ false ].
			self moveMouseTo: inside buttons: 0.
			self assert: ruler wantsBalloon.
			self moveMouseTo: outside buttons: 0.
			self deny: ruler wantsBalloon.
			self moveMouseTo: ruler bounds left - 20 @ inside y buttons: 0 ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testTooltipOfAFrameDescribesItsRegion [

	| presenter ruler frame box tooltip |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			frame := self frameOfEntityNamed: 'spread2' in: presenter.
			box := ruler boundsOf: frame.
			tooltip := ruler tooltipAt: box center.
			self assert: tooltip notNil.
			self assert: (tooltip includesSubstring: 'spread2').
			self assert: (tooltip includesSubstring:
					 'Lines ' , frame firstLine printString , '-'
					 , frame lastLine printString).
			self assert: (tooltip includesSubstring:
					 'Interval ' , frame interval first printString , '-'
					 , frame interval last printString).
			self assert: (tooltip includesSubstring:
					 frame characterCount printString , ' characters').
			self assert: (tooltip includesSubstring: 'Depth ').
			self assert: (tooltip includesSubstring: 'leaf: yes').
			self assert:
				(ruler tooltipAt: box center + (ruler width * 3 @ 0)) isNil.
			self assert:
				(ruler tooltipAt: ruler bounds topLeft - (5 @ 5)) isNil ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testTooltipOfAFrameOfOneLine [

	| presenter ruler frame tooltip |
	self addOneLineAndLongNamedRegions.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			frame := self frameOfEntityNamed: 'oneLine' in: presenter.
			tooltip := ruler tooltipAt: (ruler boundsOf: frame) center.
			self assert: tooltip notNil.
			self assert: (tooltip includesSubstring: 'oneLine').
			self assert: (tooltip includesSubstring: 'Lines 35-35').
			self assert: (tooltip includesSubstring:
					 'Interval ' , (self lineStart: 35) printString , '-'
					 , ((self lineStart: 36) - 1) printString , ', 17 characters').
			self assert: (tooltip includesSubstring: 'Depth ').
			self assert: (tooltip includesSubstring: 'leaf: yes') ]
]

{ #category : 'tests - smooth' }
MMCCoveragePresenterLayersTextTest >> testUncheckingSmoothGivesBackTheRectanglesHitTest [
	"The frames under a grid of points are the same before checking Smooth and after unchecking it, and they differ while it is checked (tapered corners)."

	| presenter ruler before smoothedSamples after |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			before := self frameSamplesOf: ruler.
			self assert: (before count: [ :each | each isNotNil ]) > 20.
			self smoothRulerOf: presenter.
			smoothedSamples := self frameSamplesOf: ruler.
			self deny: smoothedSamples = before.
			presenter layersPresenter smoothFlame: false.
			self waitUpTo: 500 until: [ false ].
			after := self frameSamplesOf: ruler.
			self assert: after equals: before ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testUncheckingWrapLinesGivesBackTheLinesOfTheFile [

	| presenter before |
	self addSingleLongLineFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'F.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			before := self paragraphLineCountOf: presenter.
			presenter layersPresenter wrapLines: true.
			self waitUpTo: 500 until: [ false ].
			self assert: (self paragraphLineCountOf: presenter) > before.
			presenter layersPresenter wrapLines: false.
			self waitUpTo: 500 until: [ false ].
			self deny: presenter layersPresenter wrapLines.
			self deny: presenter layersPresenter sourceWidget wrapped.
			self assert: (self paragraphLineCountOf: presenter) equals: before.
			self
				assertFrameOf: 'wholeLine'
				isAlignedOnItsParagraphLinesIn: presenter ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testWheelOverTheFlameRulerAndOverTheScrollbarScrollByTheSameStep [
	| presenter layers pane first |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			layers := presenter layersPresenter.
			pane := self scrollPaneOf: presenter.
			self wheel: Character arrowDown at: layers flameRuler bounds center.
			self waitUpTo: 300 until: [ false ].
			first := pane offset y.
			pane vScrollbarValue: 0.
			self waitUpTo: 300 until: [ false ].
			self assert: pane offset y equals: 0.
			self wheel: Character arrowDown at: layers scrollbarRuler bounds center.
			self waitUpTo: 300 until: [ false ].
			self assert: pane offset y equals: first ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testWheelOverTheFlameRulerScrollsTheTextTheFlameAndTheThumb [
	"The wheel over the diagram (Character arrowDown then arrowUp) scrolls the text as over the text: the frames follow and the thumb moves."
	| presenter layers pane bar frame before offset |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			layers := presenter layersPresenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			frame := self frameOfEntityNamed: 'lowMethod' in: presenter.
			before := (layers flameRuler boundsOf: frame) top.
			self assert: pane offset y equals: 0.
			self assert: (layers flameRuler handlesMouseWheel: nil).
			self wheel: Character arrowDown at: layers flameRuler bounds center.
			self waitUpTo: 500 until: [ false ].
			offset := pane offset y.
			self assert: offset > 0.
			self assert: bar value > 0.
			self assertScrollbarFollowsThePaneOf: presenter.
			self assert: (layers flameRuler boundsOf: frame) top < before.
			self assert: (layers flameRuler boundsOf: frame) top equals: before - offset.
			self wheel: Character arrowUp at: layers flameRuler bounds center.
			self waitUpTo: 500 until: [ false ].
			self assert: pane offset y < offset.
			self assertScrollbarFollowsThePaneOf: presenter ]
]

{ #category : 'tests - scrollbar' }
MMCCoveragePresenterLayersTextTest >> testWheelOverTheScrollbarScrollsTheTextTheFlameAndTheThumb [
	| presenter layers pane bar frame before offset |
	self addManyLinesFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'G.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			self bringToFrontWindowOf: presenter.
			layers := presenter layersPresenter.
			pane := self scrollPaneOf: presenter.
			bar := self scrollbarOf: presenter.
			frame := self frameOfEntityNamed: 'lowMethod' in: presenter.
			before := (layers flameRuler boundsOf: frame) top.
			self assert: (layers scrollbarRuler handlesMouseWheel: nil).
			self wheel: Character arrowDown at: layers scrollbarRuler bounds center.
			self waitUpTo: 500 until: [ false ].
			offset := pane offset y.
			self assert: offset > 0.
			self assert: bar value > 0.
			self assertScrollbarFollowsThePaneOf: presenter.
			self assert: (layers flameRuler boundsOf: frame) top equals: before - offset.
			self wheel: Character arrowUp at: layers scrollbarRuler bounds center.
			self waitUpTo: 500 until: [ false ].
			self assert: pane offset y < offset.
			self assertScrollbarFollowsThePaneOf: presenter ]
]

{ #category : 'tests' }
MMCCoveragePresenterLayersTextTest >> testWithoutTheGuardAnEmptyBalloonWouldFailInMorph [
	"Documents why MMCFlameRuler>>showBalloon:hand: ignores nil: the balloon of Morph itself (the behavior of the ruler when it answered wantsBalloon true everywhere, on the handle and on the empty zones) fails with a nil text. Morph's implementation is called directly on the ruler: no subclass, nothing installed."

	| presenter ruler |
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'B.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			ruler := presenter layersPresenter flameRuler.
			self
				should: [
						Morph >> #showBalloon:hand:
							valueWithReceiver: ruler
							arguments: {
									nil.
									ruler currentWorld activeHand } ]
				raise: Error.
			self
				shouldnt: [
				ruler showBalloon: nil hand: ruler currentWorld activeHand ]
				raise: Error ]
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testWrapLinesIsUncheckedByDefault [

	| presenter |
	presenter := self newPresenter.
	self deny: presenter layersPresenter wrapLines.
	self deny: presenter layersPresenter wrapCheckBox state.
	self
		assert: presenter layersPresenter wrapCheckBox label
		equals: 'Wrap lines'
]

{ #category : 'tests - wrap and scroll bar' }
MMCCoveragePresenterLayersTextTest >> testWrapLinesStaysCheckedWhenTheFileChanges [

	| presenter |
	self addSingleLongLineFile.
	presenter := self newPresenter.
	presenter showFile: (self fileNamed: 'F.java' of: presenter).
	self withOpenWindowOf: presenter do: [ :window |
			self openLayersOf: presenter.
			presenter layersPresenter wrapLines: true.
			self waitUpTo: 500 until: [ false ].
			presenter showFile: (self fileNamed: 'B.java' of: presenter).
			self openLayersOf: presenter.
			self assert: presenter layersPresenter wrapLines.
			self assert: presenter layersPresenter sourceWidget wrapped.
			presenter showFile: (self fileNamed: 'F.java' of: presenter).
			self openLayersOf: presenter.
			self assert: presenter layersPresenter wrapLines.
			self assert: presenter layersPresenter sourceWidget wrapped.
			self assert: (self paragraphLineCountOf: presenter) > 1 ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> tintMorphsOf: aPresenter [

	^ aPresenter layersPresenter instVarNamed: 'tintMorphs'
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> tintOverlayOf: aPresenter [
	"The overlay morph drawing all the tints, in the text area of the Layers tab (nil when there is none)."
	^ aPresenter layersPresenter sourceWidget ifNotNil: [ :widget |
		  widget textArea submorphs
			  detect: [ :each | each isKindOf: MMCTintOverlayMorph ]
			  ifNone: [ nil ] ]
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> tintPlanOf: aPresenter [

	^ aPresenter layersPresenter instVarNamed: 'tintPlan'
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> waitUpTo: someMilliseconds until: aBlock [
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
MMCCoveragePresenterLayersTextTest >> wheel: aCharacter at: aPoint [
	"Dispatch a synthetic mouse wheel event (aCharacter: Character arrowDown to scroll down, Character arrowUp to scroll up) at aPoint (screen coordinates)."
	| hand |
	hand := World activeHand.
	hand handleEvent: (MouseWheelEvent
			 fromCharacter: aCharacter
			 position: aPoint
			 buttons: 0
			 hand: hand
			 stamp: Time millisecondClockValue)
]

{ #category : 'helpers' }
MMCCoveragePresenterLayersTextTest >> withOpenWindowOf: aPresenter do: aBlock [
	"Skipped without World. Open aPresenter, put its window in front, wait for the tree rows and for the layout to be stable, evaluate aBlock, then always close the window opened by this test (and only it) and check that the number of windows is the same as before."

	| window windowsBefore previous |
	World ifNil: [ self skip: 'no world' ].
	windowsBefore := self systemWindowCount.
	self guarded: [
			[
				window := aPresenter open.
				window adapter widget extent: aPresenter initialExtent.
				window adapter widget comeToFront.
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
MMCCoveragePresenterLayersTextTest >> writeText: aString to: aRelativeName [

	| ref |
	ref := folder resolve: aRelativeName.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: aString utf8Encoded ]
]
