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

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testFilesTextComplete [

	self
		assert: (MMCLayerSummaryFormatter
				 filesTextFor: (MMCLayerSummary fromProfiles: {
							  (self profileOfSize: 10 regionTo: 5).
							  (self profileOfSize: 10 regionTo: 5) })
				 fileTotal: 2
				 isComplete: true)
		equals: '2/2 (complete)'
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testFilesTextUncomplete [

	self
		assert: (MMCLayerSummaryFormatter
				 filesTextFor: (MMCLayerSummary fromProfiles:
						  { (self profileOfSize: 10 regionTo: 5) })
				 fileTotal: 85
				 isComplete: false)
		equals: '1/85 (uncomplete)'
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testFinePercentageTextHasOneDecimalAndAPercentSign [

	self
		assert: (MMCLayerSummaryFormatter finePercentageTextOf:
				 (self profileOfSize: 100 regionTo: 100))
		equals: '100.0 %'.
	self
		assert: (MMCLayerSummaryFormatter finePercentageTextOf:
				 (self profileOfSize: 3 regionTo: 2))
		equals: '66.7 %'
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testFinePercentageTextOfAnEmptyFileIsAQuestionMark [

	self
		assert: (MMCLayerSummaryFormatter finePercentageTextOf:
				 (self profileOfSize: 0 regionTo: 0))
		equals: '?'
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testMaxDepthTextIsAnInteger [

	self
		assert: (MMCLayerSummaryFormatter maxDepthTextOf:
				 (self profileOfSize: 100 regionTo: 100))
		equals: '1'.
	self
		assert: (MMCLayerSummaryFormatter maxDepthTextOf:
				 (self profileOfSize: 10 regionTo: 0))
		equals: '0'
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testMeanDepthTextHasTwoDecimals [

	self
		assert: (MMCLayerSummaryFormatter meanDepthTextOf:
				 (self profileOfSize: 100 regionTo: 100))
		equals: '1.00'.
	self
		assert: (MMCLayerSummaryFormatter meanDepthTextOf:
				 (self profileOfSize: 3 regionTo: 1))
		equals: '0.33'
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testMeanDepthTextOfAnEmptyFileIsAQuestionMark [

	self
		assert: (MMCLayerSummaryFormatter meanDepthTextOf:
				 (self profileOfSize: 0 regionTo: 0))
		equals: '?'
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

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testRowHasTheScopeThenTheFiguresThenTheFiles [

	self
		assert: (MMCLayerSummaryFormatter
				 rowFor: (self profileOfSize: 100 regionTo: 100)
				 scope: 'Current file'
				 files: '')
		equals: #( 'Current file' '100.0 %' '1.00' '1' '100' '' )
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testRowOfAModelSummaryUsesItsFigures [

	| summary |
	summary := MMCLayerSummary fromProfiles: {
			           (self profileOfSize: 100 regionTo: 100).
			           (self profileOfSize: 100 regionTo: 0) }.
	self
		assert: (MMCLayerSummaryFormatter
				 rowFor: summary
				 scope: 'Layered coverage'
				 files: '2/2 (complete)')
		equals:
		#( 'Layered coverage' '50.0 %' '0.50' '1' '100' '2/2 (complete)' )
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testRowOfAnEmptyFileShowsQuestionMarks [

	self
		assert: (MMCLayerSummaryFormatter
				 rowFor: (self profileOfSize: 0 regionTo: 0)
				 scope: 'Layered coverage'
				 files: '0/3 (uncomplete)')
		equals: #( 'Layered coverage' '?' '?' '0' '0' '0/3 (uncomplete)' )
]

{ #category : 'tests - table' }
MMCLayerSummaryFormatterTest >> testSurfaceTextIsTheTotalSurface [

	self
		assert: (MMCLayerSummaryFormatter surfaceTextOf:
				 (self profileOfSize: 100 regionTo: 14))
		equals: '14'
]
