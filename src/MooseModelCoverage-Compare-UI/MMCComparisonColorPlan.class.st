"
I turn the segments of an MMCFileComparison into colors for a given theme (#light or #dark): both=green, onlyA=blue, onlyB=orange, neither=no highlight. The palette is class-side and replaceable (see palette:). I give decorator specs (label, color, firstIndex, endIndexExclusive) for non neutral segments and a legend.
"
Class {
	#name : 'MMCComparisonColorPlan',
	#superclass : 'Object',
	#instVars : [
		'fileComparison',
		'theme'
	],
	#classVars : [
		'Palette'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'palette' }
MMCComparisonColorPlan class >> colorForLabel: aLabel theme: aTheme [
	"Answer the palette color of aLabel for aTheme (light when the theme is unknown), nil when neutral."

	| colors |
	colors := self palette
		          at: aTheme
		          ifAbsent: [ self palette at: #light ifAbsent: [ ^ nil ] ].
	^ colors at: aLabel ifAbsent: [ nil ]
]

{ #category : 'palette' }
MMCComparisonColorPlan class >> defaultPalette [
	"Answer a new palette: theme -> (label -> color). #neither has no color."

	^ Dictionary new
		  at: #light put: (Dictionary new
				   at: #both put: (Color r: 0.66 g: 0.88 b: 0.66);
				   at: #onlyA put: (Color r: 0.66 g: 0.8 b: 1.0);
				   at: #onlyB put: (Color r: 1.0 g: 0.8 b: 0.52);
				   yourself);
		  at: #dark put: (Dictionary new
			   at: #both put: (Color r: 0.15 g: 0.4 b: 0.17);
			   at: #onlyA put: (Color r: 0.14 g: 0.3 b: 0.62);
			   at: #onlyB put: (Color r: 0.66 g: 0.4 b: 0.08);
			   yourself);
		  yourself
]

{ #category : 'instance creation' }
MMCComparisonColorPlan class >> for: aFileComparison theme: aTheme [

	^ self new setFileComparison: aFileComparison theme: aTheme
]

{ #category : 'palette' }
MMCComparisonColorPlan class >> legendLabels [
	"Non neutral labels with their legend text."

	^ {
		  (#both -> 'Covered in A and B').
		  (#onlyA -> 'Covered only in A').
		  (#onlyB -> 'Covered only in B') }
]

{ #category : 'palette' }
MMCComparisonColorPlan class >> palette [
	"Answer the current palette (theme -> (label -> color))."

	^ Palette ifNil: [ Palette := self defaultPalette ]
]

{ #category : 'palette' }
MMCComparisonColorPlan class >> palette: aDictionary [
	"Replace the palette (theme -> (label -> color))."

	Palette := aDictionary
]

{ #category : 'palette' }
MMCComparisonColorPlan class >> resetPalette [
	"Back to the default palette."

	Palette := nil
]

{ #category : 'accessing' }
MMCComparisonColorPlan >> colorForLabel: aLabel [
	"Color of aLabel (#both #onlyA #onlyB #neither) for the theme, nil for #neither."

	^ self class colorForLabel: aLabel theme: theme
]

{ #category : 'accessing' }
MMCComparisonColorPlan >> decoratorSpecs [
	"One Dictionary (#label #color #firstIndex #endIndex) per non neutral segment; endIndex is exclusive (last + 1), as Rubric expects."

	^ (self segments select: [ :each |
		   (self colorForLabel: each label) notNil ]) collect: [ :each |
			  Dictionary new
				  at: #label put: each label;
				  at: #color put: (self colorForLabel: each label);
				  at: #firstIndex put: each interval first;
				  at: #endIndex put: each interval last + 1;
				  yourself ]
]

{ #category : 'accessing' }
MMCComparisonColorPlan >> legendEntries [
	"One Dictionary (#label #text #color) per non neutral label; empty when the file is not comparable."

	self segments ifEmpty: [ ^ #(  ) ].
	^ self class legendLabels collect: [ :each |
			  Dictionary new
				  at: #label put: each key;
				  at: #text put: each value;
				  at: #color put: (self colorForLabel: each key);
				  yourself ]
]

{ #category : 'accessing' }
MMCComparisonColorPlan >> segments [
	"Segments of the file, empty when it is nil or not comparable."

	(fileComparison isNil or: [ fileComparison isComparable not ])
		ifTrue: [ ^ #(  ) ].
	^ fileComparison segments
]

{ #category : 'initialization' }
MMCComparisonColorPlan >> setFileComparison: aFileComparison theme: aTheme [

	fileComparison := aFileComparison.
	theme := aTheme
]

{ #category : 'accessing' }
MMCComparisonColorPlan >> theme [

	^ theme
]
