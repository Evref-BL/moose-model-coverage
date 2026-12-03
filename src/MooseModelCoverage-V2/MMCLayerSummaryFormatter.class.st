"
I format the layered coverage figures of a MMCLayerSummary (model) or of a MMCLayerProfile (current file) as one line of text. I only need an object answering finePercentage, meanDepth, maxDepth and totalSurface. A missing figure (nil) is written as ?. I know nothing about presenters.
"
Class {
	#name : 'MMCLayerSummaryFormatter',
	#superclass : 'Object',
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'private' }
MMCLayerSummaryFormatter class >> figuresOf: aFigureSource on: aStream [
	"Write 'fine P % | mean depth D | max depth M | surface S' on aStream, ? for a nil figure."

	aStream nextPutAll: 'fine '.
	aFigureSource finePercentage
		ifNil: [ aStream nextPut: $? ]
		ifNotNil: [ :percentage |
				aStream
					nextPutAll: (percentage printShowingDecimalPlaces: 1);
					nextPutAll: ' %' ].
	aStream nextPutAll: ' | mean depth '.
	aFigureSource meanDepth
		ifNil: [ aStream nextPut: $? ]
		ifNotNil: [ :mean |
		aStream nextPutAll: (mean printShowingDecimalPlaces: 2) ].
	aStream
		nextPutAll: ' | max depth ';
		print: aFigureSource maxDepth;
		nextPutAll: ' | surface ';
		print: aFigureSource totalSurface
]

{ #category : 'formatting' }
MMCLayerSummaryFormatter class >> fileTextFor: aLayerProfile [
	"Answer 'Current file: fine P % | mean depth D | max depth M | surface S'."

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'Current file: '.
			  self figuresOf: aLayerProfile on: stream ]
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
