"
I am the headless state of the comparison view: the comparison, the file filter, the selected file comparison (lazy, via fileComparisonFor:) and its navigator. I answer rows, header, type rows, layer rows and color plans. No UI.
"
Class {
	#name : 'MMCComparisonViewState',
	#superclass : 'Object',
	#instVars : [
		'comparison',
		'filter',
		'selectedFile',
		'navigator',
		'navigatorA',
		'navigatorB'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonViewState class >> on: aCoverageComparison [
	"Answer the state of the view of aCoverageComparison (computeAll is up to the caller)."

	^ self new setComparison: aCoverageComparison
]

{ #category : 'presentation' }
MMCComparisonViewState >> colorPlanFor: aTheme [
	"Color plan of the selected file (empty plan when none is selected)."

	^ MMCComparisonColorPlan for: selectedFile theme: aTheme
]

{ #category : 'accessing' }
MMCComparisonViewState >> comparison [

	^ comparison
]

{ #category : 'sides' }
MMCComparisonViewState >> coverageOfSide: aSide [
	"Coverage of the selected file on aSide (#A or #B); nil when no file is selected, the file is not comparable, or that side is unreadable."

	| coverage |
	(selectedFile isNil or: [ selectedFile isComparable not ]) ifTrue: [
		^ nil ].
	coverage := aSide == #A
		            ifTrue: [ selectedFile coverageA ]
		            ifFalse: [
				            aSide == #B
					            ifTrue: [ selectedFile coverageB ]
					            ifFalse: [ self error: 'Side must be #A or #B' ] ].
	^ (coverage notNil and: [ coverage isReadable ])
		  ifTrue: [ coverage ]
		  ifFalse: [ nil ]
]

{ #category : 'entities' }
MMCComparisonViewState >> entityAt: aPosition side: aSide [
	"Entity of the innermost (smallest) region containing aPosition in aSide coverage, nil when none."

	| best |
	(self coverageOfSide: aSide)
		ifNil: [ ^ nil ]
		ifNotNil: [ :coverage |
				coverage regions do: [ :region |
						(region interval includes: aPosition) ifTrue: [
								(best isNil or: [ region interval size <= best interval size ])
									ifTrue: [ best := region ] ] ] ].
	^ best ifNotNil: [ :region | region entity ]
]

{ #category : 'entities' }
MMCComparisonViewState >> entityIntervalsFor: anEntity side: aSide [
	"The intervals (inclusive characters, 1-based) of ALL the regions of anEntity in the coverage of aSide for the selected file, an Array sorted by start (then by end); empty when the entity has no region there, when there is none or when no file is comparable. Pure (see MMCCodePanelPresenter class>>normalizeOutlineIntervals:textSize: to merge them)."

	| coverage |
	anEntity ifNil: [ ^ #(  ) ].
	coverage := self coverageOfSide: aSide.
	coverage ifNil: [ ^ #(  ) ].
	^ (((coverage regions select: [ :region | region entity == anEntity ])
		    collect: [ :region | region interval ]) asSortedCollection: [
		   :a
		   :b |
		   a first < b first or: [
			   a first = b first and: [ a last <= b last ] ] ]) asArray
]

{ #category : 'entities' }
MMCComparisonViewState >> entityRegionsInfoFor: anEntity side: aSide [
	"Interval of the first region (smallest start, then largest end) of anEntity in aSide coverage, nil when none."

	| best |
	(self coverageOfSide: aSide)
		ifNil: [ ^ nil ]
		ifNotNil: [ :coverage |
				coverage regions do: [ :region |
						region entity == anEntity ifTrue: [
								(best isNil or: [
										 region interval first < best interval first or: [
												 region interval first = best interval first and: [
													 region interval last > best interval last ] ] ])
									ifTrue: [ best := region ] ] ] ].
	^ best ifNotNil: [ :region | region interval ]
]

{ #category : 'accessing' }
MMCComparisonViewState >> filter [

	^ filter
]

{ #category : 'sides' }
MMCComparisonViewState >> geometryA: aLineHeight bandWidth: aBandWidth [

	^ self geometryFor: #A lineHeight: aLineHeight bandWidth: aBandWidth
]

{ #category : 'sides' }
MMCComparisonViewState >> geometryB: aLineHeight bandWidth: aBandWidth [

	^ self geometryFor: #B lineHeight: aLineHeight bandWidth: aBandWidth
]

{ #category : 'sides' }
MMCComparisonViewState >> geometryFor: aSide lineHeight: aLineHeight bandWidth: aBandWidth [
	"Layer geometry of aSide (#A or #B) for the selected file, nil when unavailable."

	^ (self coverageOfSide: aSide) ifNotNil: [ :coverage |
			  MMCLayerGeometry
				  for: coverage
				  lineHeight: aLineHeight
				  bandWidth: aBandWidth ]
]

{ #category : 'presentation' }
MMCComparisonViewState >> header [

	^ MMCComparisonHeader on: comparison
]

{ #category : 'presentation' }
MMCComparisonViewState >> layerRows [

	^ (MMCComparisonLayerRows from: comparison) rows
]

{ #category : 'accessing' }
MMCComparisonViewState >> navigator [
	"Navigator on the selected file (without zone when none is selected)."

	^ navigator
]

{ #category : 'sides' }
MMCComparisonViewState >> navigatorA [
	"Model navigator of model A on the selected file, nil when unavailable."

	^ self navigatorFor: #A
]

{ #category : 'sides' }
MMCComparisonViewState >> navigatorB [

	^ self navigatorFor: #B
]

{ #category : 'sides' }
MMCComparisonViewState >> navigatorFor: aSide [
	"Navigation model of aSide (no hidden types, no filter), nil when unavailable. Cached per selected file."

	| coverage built |
	coverage := self coverageOfSide: aSide.
	coverage ifNil: [ ^ nil ].
	aSide == #A ifTrue: [ navigatorA ifNotNil: [ ^ navigatorA ] ].
	aSide == #B ifTrue: [ navigatorB ifNotNil: [ ^ navigatorB ] ].
	built := MMCModelNavigator
		         on: (aSide == #A
				          ifTrue: [ comparison modelA ]
				          ifFalse: [ comparison modelB ])
		         coverage: coverage.
	built hiddenTypeNames: #(  ).
	aSide == #A
		ifTrue: [ navigatorA := built ]
		ifFalse: [ navigatorB := built ].
	^ built
]

{ #category : 'presentation' }
MMCComparisonViewState >> rows [
	"Filtered and sorted file rows."

	^ filter rowsFrom: comparison
]

{ #category : 'selection' }
MMCComparisonViewState >> select: aFileRowOrNil [
	"Select the file of aFileRow (nil clears the selection)."

	aFileRowOrNil ifNil: [ ^ self selectFile: nil ].
	self selectFile: aFileRowOrNil fileComparison
]

{ #category : 'selection' }
MMCComparisonViewState >> selectFile: aFileComparisonOrNil [

	selectedFile := aFileComparisonOrNil.
	navigatorA := navigatorB := nil.
	navigator := MMCComparisonNavigator
		             on: aFileComparisonOrNil
		             typeName: filter typeName
]

{ #category : 'selection' }
MMCComparisonViewState >> selectFileNamed: aRelativeName [
	"Select the common file named aRelativeName (computed on demand); the selection is cleared when there is no such file."

	self selectFile: (comparison fileComparisonFor: aRelativeName)
]

{ #category : 'zones' }
MMCComparisonViewState >> selectZone: aZone [
	"Select aZone in the navigator (ignored when not in the filtered zones; nil clears) and answer the interval to select in the text, nil when none."

	navigator selectZone: aZone.
	^ navigator selectionInterval
]

{ #category : 'zones' }
MMCComparisonViewState >> selectZoneAt: anIndex [
	"Select the zone at the 1-based index of zoneRows; out of range clears the selection. Answers the interval to select, nil when none."

	| zones |
	zones := navigator zones.
	^ self selectZone:
		  ((anIndex between: 1 and: zones size) ifTrue: [ zones at: anIndex ])
]

{ #category : 'accessing' }
MMCComparisonViewState >> selectedFile [
	"The selected MMCFileComparison, nil when none."

	^ selectedFile
]

{ #category : 'zones' }
MMCComparisonViewState >> selectionInterval [
	"Interval of the current zone, nil when none."

	^ navigator selectionInterval
]

{ #category : 'initialization' }
MMCComparisonViewState >> setComparison: aCoverageComparison [

	comparison := aCoverageComparison.
	filter := MMCComparisonFileFilter new.
	navigator := MMCComparisonNavigator on: nil
]

{ #category : 'sides' }
MMCComparisonViewState >> sharedText [
	"Text of the selected file (coverage A text, else B), nil when no file is selected or no side is readable."

	| coverage |
	selectedFile ifNil: [ ^ nil ].
	coverage := ({
		             selectedFile coverageA.
		             selectedFile coverageB } select: [ :each |
		             each notNil and: [ each isReadable ] ])
		            ifEmpty: [ ^ nil ]
		            ifNotEmpty: [ :all | all first ].
	^ coverage text
]

{ #category : 'sides' }
MMCComparisonViewState >> textsAreConsistent [
	"True when the selected file is comparable and both sides are readable with identical texts."

	| a b |
	(selectedFile notNil and: [ selectedFile isComparable ]) ifFalse: [
		^ false ].
	a := self coverageOfSide: #A.
	b := self coverageOfSide: #B.
	(a notNil and: [ b notNil ]) ifFalse: [ ^ false ].
	^ a text = b text
]

{ #category : 'selection' }
MMCComparisonViewState >> typeName: aTypeNameOrNil [
	"Filter the files and the zones navigated on a type (nil = all)."

	filter typeName: aTypeNameOrNil.
	navigator typeName: aTypeNameOrNil
]

{ #category : 'presentation' }
MMCComparisonViewState >> typeRows [

	^ MMCComparisonTypeRow rowsFrom: comparison
]

{ #category : 'zones' }
MMCComparisonViewState >> zoneIndexOfCurrent [
	"1-based index of the current zone in zoneRows, 0 when none."

	^ navigator currentZone
		  ifNil: [ 0 ]
		  ifNotNil: [ :zone | navigator zones indexOf: zone ]
]

{ #category : 'zones' }
MMCComparisonViewState >> zoneRows [
	"Rows (MMCComparisonZoneRow: zone, label, 1-based index) of the zones of the selected file, filtered by the type like the navigator; empty when no file."

	| index |
	index := 0.
	^ navigator zones collect: [ :each |
			  index := index + 1.
			  MMCComparisonZoneRow
				  zone: each
				  label: (navigator zoneLabelFor: each)
				  index: index ]
]
