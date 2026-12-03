"
Logic tests of MMCLayerHtmlExporter: data structure, JSON, escaping, HTML document and export in a memory file system. No window, no World, no real disk, no font, no time.
"
Class {
	#name : 'MMCLayerHtmlExporterTest',
	#superclass : 'TestCase',
	#instVars : [
		'model',
		'palette'
	],
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> assertIsHexColor: aString [

	self assert: aString isString.
	self assert: aString size equals: 7.
	self assert: (aString matchesRegex: '#[0-9a-f]{6}')
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> countOf: aSubstring in: aString [
	"Number of non overlapping occurrences."

	| count index |
	count := 0.
	index := 1.
	[
		(index := aString indexOfSubCollection: aSubstring startingAt: index)
		> 0 ] whileTrue: [
			count := count + 1.
			index := index + aSubstring size ].
	^ count
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> coverageOnText: aString regions: aCollection [

	^ MMCFileCoverage fromReadResult: (MMCAnchorReadResult
			   fileReference: 'x.java' asFileReference
			   text: aString
			   regions: aCollection
			   ignoredAnchors: #(  )
			   otherFileAnchorCount: 0)
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> entity: anEntityClass named: aName [

	| entity |
	entity := anEntityClass new.
	entity name: aName.
	model add: entity.
	^ entity
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> exporterOn: aCoverage [

	^ MMCLayerHtmlExporter
		  for: aCoverage
		  palette: palette
		  fileName: 'B.java'
		  modelName: 'M'
		  metricsText: 'metrics'
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> hostileExporter [

	| exporter |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: palette
		            fileName: self hostileName
		            modelName: self hostileName
		            metricsText: self hostileName.
	^ exporter
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> hostileName [
	"Closing script tag, comment opening, line and paragraph separators, quotes, backslash, accents and a character outside the BMP."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'a</script><!-- ';
				  nextPut: (Character value: 16r2028);
				  nextPut: (Character value: 16r2029);
				  nextPutAll: ' "q" ''s'' \ éè ';
				  nextPut: (Character value: 16r1D11E);
				  nextPutAll: ' &amp; <b>' ]
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> layerOf: anExporter named: aName [

	^ (anExporter dataStructure at: 'layers') detect: [ :each |
		  (each at: 'entityName') = aName ]
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> regionOf: anEntity from: first to: last [

	^ MMCEntityRegion
		  entity: anEntity
		  anchor: nil
		  interval: (first to: last)
		  text: ''
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> sanitizedNameOf: aFileName [

	^ (MMCLayerHtmlExporter
		   for: self standardCoverage
		   palette: palette
		   fileName: aFileName
		   modelName: 'M'
		   metricsText: '') sanitizedName
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> setUp [
	"A Famix model in memory (no file) and a palette for the types Class and Method."

	super setUp.
	model := FamixJavaModel new.
	model name: 'M'.
	palette := MMCColorPalette
		           forTypeNames: #( 'Class' 'Method' )
		           theme: #light
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> standardCoverage [
	"The class ClassB 1-90 holding the methods m1 10-40 and m2 50-60."

	| class m1 m2 |
	class := self entity: FamixJavaClass named: 'ClassB'.
	m1 := self entity: FamixJavaMethod named: 'm1'.
	m2 := self entity: FamixJavaMethod named: 'm2'.
	^ self coverageOnText: self standardText regions: {
			  (self regionOf: class from: 1 to: 90).
			  (self regionOf: m1 from: 10 to: 40).
			  (self regionOf: m2 from: 50 to: 60) }
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> standardExporter [

	^ self exporterOn: self standardCoverage
]

{ #category : 'fixtures' }
MMCLayerHtmlExporterTest >> standardText [
	"120 characters on 2 lines: 49 a, a line feed (character 50) and 70 b."

	^ (String new: 49 withAll: $a) , (String with: Character lf)
	  , (String new: 70 withAll: $b)
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testColorsAreLowercaseSevenCharactersHexadecimal [

	| data |
	data := self standardExporter dataStructure.
	(data at: 'layers') do: [ :each |
		self assertIsHexColor: (each at: 'color') ].
	(data at: 'types') do: [ :each |
		self assertIsHexColor: (each at: 'color') ]
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testDataStructureKeys [

	| data |
	data := self standardExporter dataStructure.
	self
		assert: data keys asSortedCollection asArray
		equals:
			#( 'file' 'layers' 'lineCount' 'metrics' 'metricsText'
			   'model' 'segments' 'size' 'types' ).
	self
		assert: (data at: 'metrics') keys asSortedCollection asArray
		equals:
			#( 'coveredPercentage' 'finePercentage' 'fineSignificantPercentage'
			   'maxDepth' 'meanDepth' 'totalSurface' )
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testDataStructureValuesAndTypes [

	| data |
	data := self standardExporter dataStructure.
	self assert: (data at: 'model') equals: 'M'.
	self assert: (data at: 'file') equals: 'B.java'.
	self assert: (data at: 'metricsText') equals: 'metrics'.
	self assert: (data at: 'size') equals: 120.
	self assert: (data at: 'lineCount') equals: 2.
	self assert: (data at: 'layers') class equals: Array.
	self assert: (data at: 'types') class equals: Array.
	self assert: (data at: 'segments') class equals: Array.
	self assert: ((data at: 'metrics') at: 'totalSurface') equals: 132.
	self assert: ((data at: 'metrics') at: 'maxDepth') equals: 2.
	self assert: ((data at: 'metrics') at: 'meanDepth') closeTo: 1.1.
	self
		assert: ((data at: 'metrics') at: 'coveredPercentage')
		closeTo: 75.0
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testDefaultFileReferenceIsInTheTemporaryFolderAndHasASafeName [

	| exporter file |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: palette
		            fileName: '../a b/c\\d é.java'
		            modelName: 'M'
		            metricsText: ''.
	file := exporter defaultFileReference.
	self
		assert: file basename
		equals: 'mmc-layers-.._a_b_c__d__.java.html'.
	self assert: file parent resolve equals: FileLocator temp resolve.
	self deny: (file basename includes: $/).
	self deny: (file basename includes: Character space)
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testDefaultFileReferenceOfAnEmptyNameIsStillAValidName [

	| exporter |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: palette
		            fileName: ''
		            modelName: 'M'
		            metricsText: ''.
	self
		assert: exporter defaultFileReference basename
		equals: 'mmc-layers-file.html'
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testDocumentContainsTheCanvasTheHeadersAndTheJson [

	| exporter html |
	exporter := self standardExporter.
	html := exporter htmlString.
	self assert: (html beginsWith: '<!DOCTYPE html>').
	self assert: (html includesSubstring: '<canvas').
	self assert: (html includesSubstring: 'id="chart"').
	self assert:
		(html includesSubstring: '<title>Layers - B.java</title>').
	self assert: (html includesSubstring: 'id="file"').
	self assert: (html includesSubstring: 'id="model"').
	self assert: (html includesSubstring: 'id="metricsText"').
	self assert: (html includesSubstring: 'id="legend"').
	self assert: (html includesSubstring: exporter jsonString).
	self assert: (html includesSubstring: '</html>')
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testDocumentHasASingleDataElement [

	| html |
	html := self standardExporter htmlString.
	self assert: (self countOf: 'id="data"' in: html) equals: 1.
	self
		assert:
		(self countOf: '<script type="application/json" id="data">' in: html)
		equals: 1.
	self assert: (self countOf: '</script>' in: html) equals: 2
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testDocumentHasNoCarriageReturn [

	| html |
	html := self hostileExporter htmlString.
	self deny: (html includes: Character cr).
	self assert: (html includes: Character lf)
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testDocumentHasNoExternalReference [

	| html |
	html := self standardExporter htmlString.
	self deny: (html includesSubstring: 'http://').
	self deny: (html includesSubstring: 'https://').
	self deny: (html includesSubstring: '<link').
	self deny: (html includesSubstring: 'src=')
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testDocumentHasNoPlaceholderLeft [

	| html |
	html := self hostileExporter htmlString.
	self deny: (html includesSubstring: '{{TITLE}}').
	self deny: (html includesSubstring: '{{CSS}}').
	self deny: (html includesSubstring: '{{JS}}').
	self deny: (html includesSubstring: '{{JSON}}')
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testEmptyFileHasNilPercentagesAndNoLayers [

	| data metrics |
	data := (self exporterOn: (self coverageOnText: '' regions: #(  )))
		        dataStructure.
	metrics := data at: 'metrics'.
	self assert: (data at: 'size') equals: 0.
	self assert: (data at: 'layers') isEmpty.
	self assert: (data at: 'segments') isEmpty.
	self assert: (data at: 'types') isEmpty.
	self assert: (metrics at: 'coveredPercentage') isNil.
	self assert: (metrics at: 'finePercentage') isNil.
	self assert: (metrics at: 'fineSignificantPercentage') isNil.
	self assert: (metrics at: 'meanDepth') isNil.
	self assert: (metrics at: 'totalSurface') equals: 0.
	self assert: (metrics at: 'maxDepth') equals: 0
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testEmptyFileJsonRoundTrips [

	| exporter |
	exporter := self exporterOn: (self coverageOnText: '' regions: #(  )).
	self
		assert: (NeoJSONReader fromString: exporter jsonString)
		equals: exporter dataStructure
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testEntityNamedNilDoesNotRaise [

	| coverage exporter |
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: nil from: 1 to: 20) }.
	exporter := self exporterOn: coverage.
	self
		assert:
		((exporter dataStructure at: 'layers') first at: 'entityName')
		equals: ''.
	self assert: (exporter dataStructure at: 'types') isEmpty
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testEntityOutsideTheModelDoesNotRaise [
	"An entity never added to a model has no usable mooseName: the export falls back and never fails."

	| class coverage exporter |
	class := FamixJavaClass new.
	class name: 'Orphan'.
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: class from: 1 to: 20) }.
	exporter := self exporterOn: coverage.
	self assert: exporter dataStructure notNil.
	self assert:
		((exporter dataStructure at: 'layers') first at: 'entityName')
			isString.
	self assert: (exporter htmlString includesSubstring: 'id="data"').
	self
		assert: (NeoJSONReader fromString: exporter jsonString)
		equals: exporter dataStructure
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testEscapedTitleOfANilNameUsesFile [

	| exporter |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: palette
		            fileName: nil
		            modelName: nil
		            metricsText: nil.
	self assert: exporter escapedTitle equals: 'Layers - file'.
	self assert: (exporter htmlString includesSubstring: 'id="data"').
	self
		assert: (NeoJSONReader fromString: exporter jsonString)
		equals: exporter dataStructure
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testExportToAMemoryFileSystemWritesTheDocumentInUtf8 [

	| exporter target result written |
	exporter := self hostileExporter.
	target := FileSystem memory root / 'out' / 'layers.html'.
	result := exporter exportTo: target.
	self assert: result equals: target.
	self assert: target exists.
	written := target binaryReadStreamDo: [ :stream | stream upToEnd ].
	self assert: written equals: exporter htmlString utf8Encoded.
	self
		assert: (target readStreamEncoded: 'utf-8') upToEnd
		equals: exporter htmlString
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testExportToReplacesAnExistingFile [

	| exporter target |
	exporter := self standardExporter.
	target := FileSystem memory root / 'layers.html'.
	target writeStreamDo: [ :stream |
			stream nextPutAll:
				'old content that is longer than nothing ' , exporter htmlString ].
	exporter exportTo: target.
	self
		assert: (target readStreamEncoded: 'utf-8') upToEnd
		equals: exporter htmlString
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testHostileDocumentHasOnlyTheTwoLegitimateScriptEnds [

	| html |
	html := self hostileExporter htmlString.
	self assert: (self countOf: '</script>' in: html) equals: 2.
	self assert: (self countOf: '<script' in: html) equals: 2.
	self assert: (self countOf: '<!--' in: html) equals: 0.
	self assert: (self countOf: 'id="data"' in: html) equals: 1
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testHostileDocumentJsonIsExtractedAndValid [

	| exporter html start end json |
	exporter := self hostileExporter.
	exporter includeText: 120.
	html := exporter htmlString.
	start := html indexOfSubCollection:
		         '<script type="application/json" id="data">'.
	self assert: start > 0.
	start := start + '<script type="application/json" id="data">' size.
	end := html indexOfSubCollection: '</script>' startingAt: start.
	json := html copyFrom: start to: end - 1.
	self assert: json equals: exporter jsonString.
	self
		assert: (NeoJSONReader fromString: json)
		equals: exporter dataStructure
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testHostileNamesRoundTripThroughJson [

	| exporter back |
	exporter := self hostileExporter.
	back := NeoJSONReader fromString: exporter jsonString.
	self assert: (back at: 'file') equals: self hostileName.
	self assert: (back at: 'model') equals: self hostileName.
	self assert: (back at: 'metricsText') equals: self hostileName.
	self assert: back equals: exporter dataStructure
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testHostileTitleIsEscaped [

	| exporter title |
	exporter := self hostileExporter.
	title := exporter escapedTitle.
	self deny: (title includes: $<).
	self assert: (title beginsWith: 'Layers - a&lt;/script>').
	self assert: (title includesSubstring: '&amp;amp;')
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testHtmlStringAndJsonStringAreIdempotent [

	| exporter other |
	exporter := self hostileExporter.
	exporter includeText: 50.
	self assert: exporter htmlString equals: exporter htmlString.
	self assert: exporter jsonString equals: exporter jsonString.
	self assert: exporter dataStructure equals: exporter dataStructure.
	other := self hostileExporter.
	other includeText: 50.
	self assert: other jsonString equals: exporter jsonString
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testIncludeTextGivesTheFirstCharacters [

	| exporter |
	exporter := self standardExporter.
	exporter includeText: 10.
	self assert: exporter textPreviewSize equals: 10.
	self
		assert: (exporter dataStructure at: 'text')
		equals: (String new: 10 withAll: $a)
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testIncludeTextIsLimitedToTheSizeOfTheFile [

	| exporter |
	exporter := self standardExporter.
	exporter includeText: 100000.
	self
		assert: (exporter dataStructure at: 'text')
		equals: self standardText.
	self assert: (exporter dataStructure at: 'size') equals: 120
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testIncludeTextZeroNilOrNegativeRemovesTheText [

	| exporter |
	exporter := self standardExporter.
	exporter includeText: 10.
	exporter includeText: 0.
	self deny: (exporter dataStructure includesKey: 'text').
	exporter includeText: 10.
	exporter includeText: nil.
	self assert: exporter textPreviewSize equals: 0.
	self deny: (exporter dataStructure includesKey: 'text').
	exporter includeText: -5.
	self assert: exporter textPreviewSize equals: 0.
	self deny: (exporter dataStructure includesKey: 'text')
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testJsonCanBeReadBackAndEqualsTheDataStructure [

	| exporter |
	exporter := self standardExporter.
	exporter includeText: 30.
	self
		assert: (NeoJSONReader fromString: exporter jsonString)
		equals: exporter dataStructure
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testJsonIsAsciiOnlyWithoutRawLineSeparators [

	| json |
	json := self hostileExporter jsonString.
	self assert: (json allSatisfy: [ :each | each asInteger < 128 ]).
	self deny: (json includes: (Character value: 16r2028)).
	self deny: (json includes: (Character value: 16r2029)).
	self deny: (json includes: Character lf).
	self deny: (json includes: Character cr)
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testJsonNeverContainsAClosingTagOrACommentOpening [

	| exporter json |
	exporter := self hostileExporter.
	exporter includeText: 120.
	json := exporter jsonString.
	self deny: (json includesSubstring: '</').
	self deny: (json includesSubstring: '<!--').
	self assert: (json includesSubstring: '<\/script>')
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testLayerCharacterIntervalsAndLineNumbers [

	| exporter layer |
	exporter := self standardExporter.
	layer := self layerOf: exporter named: 'ClassB'.
	self assert: (layer at: 'first') equals: 1.
	self assert: (layer at: 'last') equals: 90.
	self assert: (layer at: 'firstLine') equals: 1.
	self assert: (layer at: 'lastLine') equals: 2.
	layer := self layerOf: exporter named: 'm1'.
	self assert: (layer at: 'first') equals: 10.
	self assert: (layer at: 'last') equals: 40.
	self assert: (layer at: 'firstLine') equals: 1.
	self assert: (layer at: 'lastLine') equals: 1.
	layer := self layerOf: exporter named: 'm2'.
	self assert: (layer at: 'firstLine') equals: 1.
	self assert: (layer at: 'lastLine') equals: 2
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testLayerColorComesFromThePaletteForTheTypeAndTheRow [

	| exporter layer expected |
	exporter := self standardExporter.
	layer := self layerOf: exporter named: 'm1'.
	expected := '#'
	            ,
	            (palette colorForType: 'Method' depth: 1) asHexString
		            asLowercase.
	self assert: (layer at: 'color') equals: expected
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testLayerNamesAndTypes [

	| exporter |
	exporter := self standardExporter.
	self
		assert: ((self layerOf: exporter named: 'ClassB') at: 'typeName')
		equals: 'Class'.
	self
		assert: ((self layerOf: exporter named: 'm2') at: 'typeName')
		equals: 'Method'
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testLayersHaveTheExpectedKeysAndTypes [

	| layers |
	layers := self standardExporter dataStructure at: 'layers'.
	self assert: layers size equals: 3.
	layers do: [ :each |
			self
				assert: each keys asSortedCollection asArray
				equals:
					#( 'color' 'depth' 'entityName' 'first' 'firstLine' 'isLeaf'
					   'last' 'lastLine' 'row' 'typeName' ).
			self assert: (each at: 'row') isInteger.
			self assert: (each at: 'first') isInteger.
			self assert: (each at: 'last') isInteger.
			self assert: (each at: 'entityName') isString.
			self assert: (each at: 'typeName') isString.
			self assert: ((each at: 'isLeaf') isKindOf: Boolean) ]
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testNoTextByDefault [

	| exporter |
	exporter := self standardExporter.
	self assert: exporter textPreviewSize equals: 0.
	self deny: (exporter dataStructure includesKey: 'text')
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testNormalizedLinesKeepsOnlyLineFeeds [

	| exporter |
	exporter := self standardExporter.
	self
		assert: (exporter normalizedLines:
				 'a' , String crlf , 'b' , String cr , 'c' , String lf , 'd')
		equals: 'a' , String lf , 'b' , String lf , 'c' , String lf , 'd'.
	self assert: (exporter normalizedLines: '') equals: ''
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testOnlyTheInnermostLayersAreLeaves [

	| exporter |
	exporter := self standardExporter.
	self deny: ((self layerOf: exporter named: 'ClassB') at: 'isLeaf').
	self assert: ((self layerOf: exporter named: 'm1') at: 'isLeaf').
	self assert: ((self layerOf: exporter named: 'm2') at: 'isLeaf')
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testPercentagesAreRoundedToTwoDecimals [

	| class coverage metrics |
	class := self entity: FamixJavaClass named: 'Third'.
	coverage := self
		            coverageOnText: 'abc'
		            regions: { (self regionOf: class from: 1 to: 1) }.
	metrics := (self exporterOn: coverage) dataStructure at: 'metrics'.
	self assert: (metrics at: 'coveredPercentage') equals: 33.33.
	self assert: (metrics at: 'finePercentage') equals: 33.33.
	self assert: (metrics at: 'fineSignificantPercentage') equals: 33.33.
	self assert: (metrics at: 'meanDepth') equals: 0.33
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testRoundedKeepsNilAndRoundsToTwoDecimals [

	| exporter |
	exporter := self standardExporter.
	self assert: (exporter rounded: nil) isNil.
	self assert: (exporter rounded: 2 / 3.0) equals: 0.67.
	self assert: (exporter rounded: 12.344) equals: 12.34.
	self assert: (exporter rounded: 5) equals: 5
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testRowStartsAtZeroAndDepthIsRowPlusOne [

	| exporter |
	exporter := self standardExporter.
	self
		assert: ((self layerOf: exporter named: 'ClassB') at: 'row')
		equals: 0.
	self
		assert: ((self layerOf: exporter named: 'ClassB') at: 'depth')
		equals: 1.
	self
		assert: ((self layerOf: exporter named: 'm1') at: 'row')
		equals: 1.
	self
		assert: ((self layerOf: exporter named: 'm1') at: 'depth')
		equals: 2.
	(exporter dataStructure at: 'layers') do: [ :each |
		self assert: (each at: 'depth') equals: (each at: 'row') + 1 ]
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testSanitizedNameKeepsLettersDigitsDotDashAndUnderscore [

	| exporter |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: palette
		            fileName: 'My-File_1.v2.java'
		            modelName: 'M'
		            metricsText: ''.
	self assert: exporter sanitizedName equals: 'My-File_1.v2.java'
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testSanitizedNameOfAnEmptyOrNilNameIsFile [

	self assert: (self sanitizedNameOf: '') equals: 'file'.
	self assert: (self sanitizedNameOf: nil) equals: 'file'
]

{ #category : 'tests - export' }
MMCLayerHtmlExporterTest >> testSanitizedNameReplacesSpacesSlashesAndExoticCharacters [

	self assert: (self sanitizedNameOf: 'a b') equals: 'a_b'.
	self
		assert: (self sanitizedNameOf: 'src/main/A.java')
		equals: 'src_main_A.java'.
	self
		assert: (self sanitizedNameOf: 'a\b:c*d?"e<f>g|h')
		equals: 'a_b_c_d__e_f_g_h'.
	self assert: (self sanitizedNameOf: 'café') equals: 'caf_'.
	self
		assert: (self sanitizedNameOf:
				 'x' , (String with: (Character value: 16r1D11E)))
		equals: 'x_'.
	self assert: (self sanitizedNameOf: '../x') equals: '.._x'.
	self
		assert: (self sanitizedNameOf: self hostileName) size
		equals: self hostileName size
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testSegmentsData [

	| segments |
	segments := self standardExporter dataStructure at: 'segments'.
	self assert: segments size equals: 5.
	segments do: [ :each |
			self
				assert: each keys asSortedCollection asArray
				equals: #( 'depth' 'fine' 'first' 'last' ) ].
	self
		assert: (segments collect: [ :each | each at: 'depth' ])
		equals: #( 1 2 1 2 1 ).
	self
		assert: (segments collect: [ :each | each at: 'fine' ])
		equals: #( false true false true false ).
	self assert: (segments first at: 'first') equals: 1.
	self assert: (segments last at: 'last') equals: 90
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testTextOfTheFileWithAScriptEndStaysInertInTheDocument [

	| class coverage exporter html |
	class := self entity: FamixJavaClass named: 'Evil'.
	coverage := self
		            coverageOnText: '</script><!-- x'
		            regions: { (self regionOf: class from: 1 to: 5) }.
	exporter := self exporterOn: coverage.
	exporter includeText: 100.
	html := exporter htmlString.
	self assert: (self countOf: '</script>' in: html) equals: 2.
	self assert: (self countOf: '<!--' in: html) equals: 0.
	self
		assert: ((NeoJSONReader fromString: exporter jsonString) at: 'text')
		equals: '</script><!-- x'
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testTypeOfAnEntityThatIsNotAFamixEntityIsItsClassName [
	"A region on a plain string: the type is the name of its class, with the neutral color, and no failure."

	| coverage data |
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: 'plain' from: 1 to: 10) }.
	data := (self exporterOn: coverage) dataStructure.
	self assert: (data at: 'layers') size equals: 1.
	self
		assert: ((data at: 'layers') first at: 'entityName')
		equals: 'plain'.
	self
		assert: ((data at: 'types') collect: [ :each | each at: 'name' ])
		equals: #( 'ByteString' ).
	self assertIsHexColor: ((data at: 'layers') first at: 'color')
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testTypesAreThoseOfTheFileOnlySortedByName [

	| types class coverage |
	types := self standardExporter dataStructure at: 'types'.
	self
		assert: (types collect: [ :each | each at: 'name' ])
		equals: #( 'Class' 'Method' ).
	class := self entity: FamixJavaClass named: 'Only'.
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: class from: 1 to: 50) }.
	types := (self exporterOn: coverage) dataStructure at: 'types'.
	self
		assert: (types collect: [ :each | each at: 'name' ])
		equals: #( 'Class' ).
	self
		assert: (types first at: 'color')
		equals:
		'#'
		, (palette colorForType: 'Class' depth: 0) asHexString asLowercase
]

{ #category : 'tests - json and html' }
MMCLayerHtmlExporterTest >> testUnreadableFileHasNilPercentagesAndNoLayers [

	| exporter data |
	exporter := self exporterOn: MMCCoveragePresenter emptyCoverage.
	data := exporter dataStructure.
	self assert: (data at: 'layers') isEmpty.
	self assert: ((data at: 'metrics') at: 'coveredPercentage') isNil.
	self assert: ((data at: 'metrics') at: 'finePercentage') isNil.
	self assert: (exporter jsonString includesSubstring: 'null').
	self assert: (exporter htmlString includesSubstring: 'id="data"')
]

{ #category : 'tests - data' }
MMCLayerHtmlExporterTest >> testWithoutPaletteTheColorsAreHexadecimalGrays [

	| exporter data |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: nil
		            fileName: 'B.java'
		            modelName: 'M'
		            metricsText: ''.
	data := exporter dataStructure.
	(data at: 'layers') do: [ :each |
		self assertIsHexColor: (each at: 'color') ].
	(data at: 'types') do: [ :each |
		self assertIsHexColor: (each at: 'color') ]
]
