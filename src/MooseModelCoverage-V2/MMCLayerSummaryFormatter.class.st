"
I format the layered coverage figures of a MMCLayerSummary (model) or of a MMCLayerProfile (current file), as one line of text (modelTextFor:fileTotal:isComplete:, fileTextFor:) or as the cells of a row of the summary table of the Layers tab (rowFor:scope:files:, finePercentageTextOf:, ...). I only need an object answering finePercentage, meanDepth, maxDepth and totalSurface. A missing figure (nil) is written as ?. I know nothing about presenters.
"
Class {
	#name : 'MMCLayerSummaryFormatter',
	#superclass : 'Object',
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> figuresOf: aFigureSource on: aStream [
	"Write 'fine P % | mean depth D | max depth M | surface S' on aStream, ? for a nil figure."

	aStream
		nextPutAll: 'fine ';
		nextPutAll: (self finePercentageTextOf: aFigureSource);
		nextPutAll: ' | mean depth ';
		nextPutAll: (self meanDepthTextOf: aFigureSource);
		nextPutAll: ' | max depth ';
		nextPutAll: (self maxDepthTextOf: aFigureSource);
		nextPutAll: ' | surface ';
		nextPutAll: (self surfaceTextOf: aFigureSource)
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> fileTextFor: aLayerProfile [
	"Answer 'Current file: fine P % | mean depth D | max depth M | surface S'."

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'Current file: '.
			  self figuresOf: aLayerProfile on: stream ]
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> filesTextFor: aLayerSummary fileTotal: anInteger isComplete: aBoolean [
	"Answer 'K/N (complete|uncomplete)': the files computed on the files of the model."

	^ String streamContents: [ :stream |
			  stream
				  print: aLayerSummary fileCount;
				  nextPut: $/;
				  print: anInteger;
				  nextPutAll: ' (';
				  nextPutAll: (aBoolean
						   ifTrue: [ 'complete' ]
						   ifFalse: [ 'uncomplete' ]);
				  nextPut: $) ]
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> finePercentageTextOf: aFigureSource [
	"Answer 'P %' with one decimal, '?' for a nil figure."

	^ aFigureSource finePercentage
		  ifNil: [ '?' ]
		  ifNotNil: [ :percentage |
		  (percentage printShowingDecimalPlaces: 1) , ' %' ]
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> maxDepthTextOf: aFigureSource [

	^ aFigureSource maxDepth printString
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> meanDepthTextOf: aFigureSource [
	"Answer the mean depth with two decimals, '?' for a nil figure."

	^ aFigureSource meanDepth
		  ifNil: [ '?' ]
		  ifNotNil: [ :mean | mean printShowingDecimalPlaces: 2 ]
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> modelTextFor: aLayerSummary fileTotal: anInteger isComplete: aBoolean [
	"Answer 'Layered coverage: fine P % | mean depth D | max depth M | surface S (K/N files, complete|uncomplete)'."

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'Layered coverage: '.
			  self figuresOf: aLayerSummary on: stream.
			  stream
				  nextPutAll: ' (';
				  print: aLayerSummary fileCount;
				  nextPut: $/;
				  print: anInteger;
				  nextPutAll: ' files, ';
				  nextPutAll: (aBoolean
						   ifTrue: [ 'complete' ]
						   ifFalse: [ 'uncomplete' ]);
				  nextPut: $) ]
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> rowFor: aFigureSource scope: aString files: aFilesString [
	"Answer the cells of one row of the summary table: scope, fine coverage, mean depth, max depth, surface, files (see MMCLayersPresenter>>showSummaryRows:)."

	^ {
		  aString.
		  (self finePercentageTextOf: aFigureSource).
		  (self meanDepthTextOf: aFigureSource).
		  (self maxDepthTextOf: aFigureSource).
		  (self surfaceTextOf: aFigureSource).
		  aFilesString }
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> surfaceTextOf: aFigureSource [

	^ aFigureSource totalSurface printString
]
