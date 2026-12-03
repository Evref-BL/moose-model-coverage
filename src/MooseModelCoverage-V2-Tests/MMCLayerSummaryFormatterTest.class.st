"
Tests of MMCLayerSummaryFormatter texts: ? for nil figures, uncomplete/complete, one decimal for percentages and two for the mean depth.
"
Class {
	#name : 'MMCLayerSummaryFormatterTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> modelTextOf: aCollectionOfProfiles total: anInteger complete: aBoolean [

	^ MMCLayerSummaryFormatter
		  modelTextFor:
		  (MMCLayerSummary fromProfiles: aCollectionOfProfiles)
		  fileTotal: anInteger
		  isComplete: aBoolean
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> profileOfSize: aSize regionTo: aLast [
	"A profile of aSize characters with one region 1 to: aLast (none when aLast is 0)."

	^ MMCLayerProfile
		  forRegions: (aLast = 0
				   ifTrue: [ #(  ) ]
				   ifFalse: [
						   { (MMCEntityRegion
							    entity: 'R'
							    anchor: nil
							    interval: (1 to: aLast)
							    text: '') } ])
		  size: aSize
		  text: nil
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testFileTextOfAFlatFile [

	self
		assert: (MMCLayerSummaryFormatter fileTextFor:
				 (self profileOfSize: 100 regionTo: 100))
		equals:
		'Current file: fine 100.0 % | mean depth 1.00 | max depth 1 | surface 100'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testFileTextOfAnEmptyFileShowsQuestionMarks [

	self
		assert: (MMCLayerSummaryFormatter fileTextFor:
				 (self profileOfSize: 0 regionTo: 0))
		equals:
		'Current file: fine ? | mean depth ? | max depth 0 | surface 0'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testFileTextRoundsPercentagesToOneDecimalAndDepthToTwo [

	self
		assert: (MMCLayerSummaryFormatter fileTextFor:
				 (self profileOfSize: 3 regionTo: 1))
		equals:
		'Current file: fine 33.3 % | mean depth 0.33 | max depth 1 | surface 1'.
	self
		assert: (MMCLayerSummaryFormatter fileTextFor:
				 (self profileOfSize: 3 regionTo: 2))
		equals:
		'Current file: fine 66.7 % | mean depth 0.67 | max depth 1 | surface 2'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testFileTextWithoutRegionShowsZeros [

	self
		assert: (MMCLayerSummaryFormatter fileTextFor:
				 (self profileOfSize: 10 regionTo: 0))
		equals:
		'Current file: fine 0.0 % | mean depth 0.00 | max depth 0 | surface 0'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testModelTextComplete [

	self
		assert: (self
				 modelTextOf: {
						 (self profileOfSize: 100 regionTo: 100).
						 (self profileOfSize: 100 regionTo: 0) }
				 total: 2
				 complete: true)
		equals:
		'Layered coverage: fine 50.0 % | mean depth 0.50 | max depth 1 | surface 100 (2/2 files, complete)'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testModelTextOfOnlyEmptyFilesShowsQuestionMarks [

	self
		assert: (self
				 modelTextOf: { (self profileOfSize: 0 regionTo: 0) }
				 total: 3
				 complete: false)
		equals:
		'Layered coverage: fine ? | mean depth ? | max depth 0 | surface 0 (1/3 files, uncomplete)'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testModelTextRoundsLikeTheFileText [

	self
		assert: (self
				 modelTextOf: { (self profileOfSize: 3 regionTo: 1) }
				 total: 1
				 complete: true)
		equals:
		'Layered coverage: fine 33.3 % | mean depth 0.33 | max depth 1 | surface 1 (1/1 files, complete)'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testModelTextUncomplete [

	self
		assert: (self
				 modelTextOf: { (self profileOfSize: 100 regionTo: 100) }
				 total: 4
				 complete: false)
		equals:
		'Layered coverage: fine 100.0 % | mean depth 1.00 | max depth 1 | surface 100 (1/4 files, uncomplete)'
]

{ #category : 'tests' }
MMCLayerSummaryFormatterTest >> testModelTextWithoutComputedFileShowsQuestionMarks [

	self
		assert: (self modelTextOf: #(  ) total: 4 complete: false)
		equals:
		'Layered coverage: fine ? | mean depth ? | max depth 0 | surface 0 (0/4 files, uncomplete)'
]
