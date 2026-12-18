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

{ #category : 'helpers' }
MMCLayerHtmlExporterTest >> flameLayoutOf: aCoverage [
	"The layout computed like MMCCoveragePresenter>>rebuildLayers (fixed metrics, no font)."

	| geometry |
	geometry := MMCLayerGeometry
		            for: aCoverage
		            lineHeight: 20
		            bandWidth: 28.
	^ MMCFlameLayout for: geometry
]

{ #category : 'helpers' }
MMCLayerHtmlExporterTest >> frameOf: anExporter named: aName [

	| data index |
	data := anExporter dataStructure.
	index := (data at: 'entities') detectIndex: [ :each |
		         (each at: 'name') = aName ].
	^ (data at: 'frames') detect: [ :each |
		  (each at: 'entity') = (index - 1) ]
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
MMCLayerHtmlExporterTest >> lineBandOf: aFrame lineHeight: aLineHeight [
	"Smalltalk twin of the JavaScript lineBand(f) of the script: whole lines, answers top @ height in pixels."

	^ (aFrame at: 'firstLine') - 1 * aLineHeight
	  @
	  ((aFrame at: 'lastLine') - (aFrame at: 'firstLine') + 1
	   * aLineHeight)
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
MMCLayerHtmlExporterTest >> sectionOf: aString from: aStartMarker to: anEndMarker [
	"The part of aString from aStartMarker up to anEndMarker (both must be found)."

	| start end |
	start := aString findString: aStartMarker.
	end := aString findString: anEndMarker startingAt: start + 1.
	self assert: start > 0 description: aStartMarker , ' not found'.
	self assert: end > start description: anEndMarker , ' not found'.
	^ aString copyFrom: start to: end - 1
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testColorsAreLowercaseSevenCharactersHexadecimal [

	| data |
	data := self standardExporter dataStructure.
	(data at: 'frames') do: [ :each |
		self assertIsHexColor: (each at: 'color') ].
	(data at: 'types') do: [ :each |
		self assertIsHexColor: (each at: 'color') ].
	(data at: 'depths') do: [ :each |
		self assertIsHexColor: (each at: 'color') ]
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testColumnStartsAtOneAndDepthIsTheColumn [

	| exporter |
	exporter := self standardExporter.
	self
		assert: ((self frameOf: exporter named: 'ClassB') at: 'column')
		equals: 1.
	self
		assert: ((self frameOf: exporter named: 'm1') at: 'column')
		equals: 2.
	(exporter dataStructure at: 'frames') do: [ :each |
		self assert: (each at: 'depth') equals: (each at: 'column') ]
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testDataStructureKeys [

	| data |
	data := self standardExporter dataStructure.
	self
		assert: data keys asSortedCollection asArray
		equals: #( 'depths' 'entities' 'file' 'frames' 'layout' 'lineCount'
			   'lineStarts' 'lines' 'metrics' 'metricsText' 'model' 'size'
			   'summary' 'theme' 'tintStyles' 'tints' 'types' ).
	self
		assert: (data at: 'metrics') keys asSortedCollection asArray
		equals:
			#( 'coveredPercentage' 'finePercentage' 'fineSignificantPercentage'
			   'maxDepth' 'meanDepth' 'totalSurface' ).
	self
		assert: (data at: 'theme') keys asSortedCollection asArray
		equals: #( 'accent' 'background' 'foreground' 'name' ).
	self
		assert: (data at: 'layout') keys asSortedCollection asArray
		equals: #( 'columnCount' 'columnWidth' 'cursorAlpha' 'dimmedAlpha'
			   'fontSize' 'labelFontHeight' 'lineCount' 'lineHeight' ).
	self
		assert: (data at: 'summary') keys asSortedCollection asArray
		equals: #( 'columns' 'rows' )
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testDataStructureValuesAndTypes [

	| data |
	data := self standardExporter dataStructure.
	self assert: (data at: 'model') equals: 'M'.
	self assert: (data at: 'file') equals: 'B.java'.
	self assert: (data at: 'metricsText') equals: 'metrics'.
	self assert: (data at: 'size') equals: 120.
	self assert: (data at: 'lineCount') equals: 2.
	#( 'frames' 'entities' 'types' 'depths' 'tints' 'tintStyles'
	   'lines' 'lineStarts' ) do: [ :key |
		self assert: (data at: key) class equals: Array ].
	self assert: ((data at: 'metrics') at: 'totalSurface') equals: 132.
	self assert: ((data at: 'metrics') at: 'maxDepth') equals: 2.
	self assert: ((data at: 'metrics') at: 'meanDepth') closeTo: 1.1.
	self
		assert: ((data at: 'metrics') at: 'coveredPercentage')
		closeTo: 75.0.
	self assert: ((data at: 'theme') at: 'name') equals: 'light'
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testDefaultDimmedAlphaIsAQuarter [

	self
		assert:
		((self standardExporter dataStructure at: 'layout') at:
			 'dimmedAlpha')
		equals: 0.25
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testDefaultSummaryHasTheCurrentFileRow [

	| rows |
	rows := (self standardExporter dataStructure at: 'summary') at:
		        'rows'.
	self assert: rows size equals: 1.
	self assert: rows first first equals: 'Current file'
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testDocumentContainsTheViewerTheHeadersAndTheJson [

	| exporter html |
	exporter := self standardExporter.
	html := exporter htmlString.
	self assert: (html beginsWith: '<!DOCTYPE html>').
	self assert: (html includesSubstring: 'id="viewer"').
	self assert:
		(html includesSubstring: '<title>Layers - B.java</title>').
	self assert: (html includesSubstring: 'id="file"').
	self assert: (html includesSubstring: 'id="model"').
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testDocumentHasNoCanvasAndASingleViewer [

	| html |
	html := self standardExporter htmlString.
	self deny: (html includesSubstring: 'canvas').
	self deny: (html includesSubstring: 'id="chart"').
	self deny: (html includesSubstring: 'id="metricsText"').
	self assert: (self countOf: 'id="viewer"' in: html) equals: 1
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testEmptyFileDoesNotRaiseAndTheDocumentIsComplete [

	| exporter html |
	exporter := self exporterOn: (self coverageOnText: '' regions: #(  )).
	html := exporter htmlString.
	self assert: (html includesSubstring: 'id="data"').
	self assert: (html includesSubstring: 'id="viewer"').
	self deny: (html includesSubstring: '{{').
	self assert: (exporter dataStructure at: 'lines') isEmpty
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testEmptyFileHasNilPercentagesAndNoFrames [

	| data metrics |
	data := (self exporterOn: (self coverageOnText: '' regions: #(  )))
		        dataStructure.
	metrics := data at: 'metrics'.
	self assert: (data at: 'size') equals: 0.
	self assert: (data at: 'frames') isEmpty.
	self assert: (data at: 'entities') isEmpty.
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testEntityIndexOfTheFramesIsValidOrNil [

	| class coverage data entityCount |
	data := self standardExporter dataStructure.
	entityCount := (data at: 'entities') size.
	(data at: 'frames') do: [ :frame |
			(frame at: 'entity') ifNotNil: [ :index |
				self assert: (index between: 0 and: entityCount - 1) ] ].
	class := self entity: FamixJavaClass named: 'Nil'.
	coverage := self coverageOnText: self standardText regions: {
			            (self regionOf: nil from: 1 to: 20).
			            (self regionOf: class from: 5 to: 10) }.
	data := (self exporterOn: coverage) dataStructure.
	entityCount := (data at: 'entities') size.
	(data at: 'frames') do: [ :frame |
			(frame at: 'entity') ifNotNil: [ :index |
				self assert: (index between: 0 and: entityCount - 1) ] ]
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testEntityNamedNilDoesNotRaise [

	| coverage exporter data |
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: nil from: 1 to: 20) }.
	exporter := self exporterOn: coverage.
	data := exporter dataStructure.
	self assert: (data at: 'frames') size equals: 1.
	self assert: ((data at: 'frames') first at: 'entity') isNil.
	self assert: (data at: 'entities') isEmpty.
	self assert: (data at: 'types') isEmpty.
	self assert: exporter htmlString notEmpty
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testEntityNamesAndTypes [

	| exporter entities |
	exporter := self standardExporter.
	entities := exporter dataStructure at: 'entities'.
	self
		assert: (entities collect: [ :each | each at: 'name' ])
		equals: #( 'ClassB' 'm1' 'm2' ).
	self
		assert: (entities collect: [ :each | each at: 'type' ])
		equals: #( 'Class' 'Method' 'Method' ).
	entities do: [ :each |
			self
				assert: each keys asSortedCollection asArray
				equals: #( 'name' 'short' 'type' ).
			self assert: (each at: 'short') isString ]
]

{ #category : 'tests' }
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
		((exporter dataStructure at: 'entities') first at: 'name') isString.
	self assert:
		((exporter dataStructure at: 'entities') first at: 'short') isString.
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testFrameColorComesFromThePaletteForTheTypeAndTheColumn [

	| exporter frame expected |
	exporter := self standardExporter.
	frame := self frameOf: exporter named: 'm1'.
	expected := '#'
	            ,
		            (palette
			             colorForType: 'Method'
			             depth: (frame at: 'column') - 1) asHexString
			            asLowercase.
	self assert: (frame at: 'color') equals: expected
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testFramesCarryTheSubSlotsOfTheSiblingsSharingLines [
	"In the standard file the class is alone in column 1 and the methods m1 (line 1) and m2 (lines 1-2) collide in column 2."

	| frames |
	frames := self standardExporter dataStructure at: 'frames'.
	self
		assert: (frames collect: [ :each | each at: 'subSlot' ])
		equals: #( 0 0 1 ).
	self
		assert: (frames collect: [ :each | each at: 'subSlotCount' ])
		equals: #( 1 2 2 )
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testFramesCharacterIntervalsAndLineNumbers [

	| exporter frame |
	exporter := self standardExporter.
	frame := self frameOf: exporter named: 'ClassB'.
	self assert: (frame at: 'first') equals: 1.
	self assert: (frame at: 'last') equals: 90.
	self assert: (frame at: 'characters') equals: 90.
	self assert: (frame at: 'firstLine') equals: 1.
	self assert: (frame at: 'lastLine') equals: 2.
	frame := self frameOf: exporter named: 'm1'.
	self assert: (frame at: 'first') equals: 10.
	self assert: (frame at: 'last') equals: 40.
	self assert: (frame at: 'firstLine') equals: 1.
	self assert: (frame at: 'lastLine') equals: 1.
	frame := self frameOf: exporter named: 'm2'.
	self assert: (frame at: 'firstLine') equals: 1.
	self assert: (frame at: 'lastLine') equals: 2
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testFramesColumnsAndLinesEqualTheFlameLayout [
	"The export is computed like MMCCoveragePresenter>>rebuildLayers: same frames, columns and lines as MMCFlameLayout."

	| coverage data layout |
	coverage := self standardCoverage.
	data := (self exporterOn: coverage) dataStructure.
	layout := self flameLayoutOf: coverage.
	self assert: (data at: 'frames') size equals: layout frames size.
	self
		assert: ((data at: 'layout') at: 'columnCount')
		equals: layout columnCount.
	self
		assert: ((data at: 'layout') at: 'lineCount')
		equals: layout lineCount.
	self assert: (data at: 'lineCount') equals: layout lineCount.
	(data at: 'frames') with: layout frames do: [ :each :frame |
			self assert: (each at: 'column') equals: frame column.
			self assert: (each at: 'firstLine') equals: frame firstLine.
			self assert: (each at: 'lastLine') equals: frame lastLine.
			self assert: (each at: 'first') equals: frame interval first.
			self assert: (each at: 'last') equals: frame interval last.
			self assert: (each at: 'leaf') equals: frame isLeaf ]
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testFramesHaveTheExpectedKeysAndTypes [

	| frames integerKeys |
	frames := self standardExporter dataStructure at: 'frames'.
	self assert: frames size equals: 3.
	integerKeys := #( 'column' 'depth' 'first' 'last' 'firstLine'
	                  'lastLine' 'characters' 'subSlot' 'subSlotCount'
	                  'firstLineSlot' 'firstLineCount' 'lastLineSlot'
	                  'lastLineCount' 'groupFirstLine' 'groupLastLine'
	                  'entity' ).
	frames do: [ :each |
			self
				assert: each keys asSet
				equals: (integerKeys , #( 'color' 'leaf' 'grouped' )) asSet.
			integerKeys do: [ :key | self assert: (each at: key) isInteger ].
			self assert: ((each at: 'leaf') isKindOf: Boolean).
			self assert: ((each at: 'grouped') isKindOf: Boolean).
			self assert: (each at: 'color') isString.
			self assert: (each at: 'subSlot') >= 0.
			self assert: (each at: 'subSlotCount') >= 1.
			self assert: (each at: 'subSlot') < (each at: 'subSlotCount').
			self assert: ((each at: 'firstLineSlot')
					 between: 0
					 and: (each at: 'firstLineCount') - 1).
			self assert: ((each at: 'lastLineSlot')
					 between: 0
					 and: (each at: 'lastLineCount') - 1).
			self assert: (each at: 'groupFirstLine') <= (each at: 'firstLine').
			self assert: (each at: 'groupLastLine') >= (each at: 'lastLine').
			"A frame alone keeps one slice and no group."
			(each at: 'grouped') ifFalse: [
					self assert: (each at: 'firstLineCount') equals: 1.
					self assert: (each at: 'lastLineCount') equals: 1 ] ]
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testFramesSubSlotsEqualThoseOfTheFlameLayout [

	| coverage data layout |
	coverage := self standardCoverage.
	data := (self exporterOn: coverage) dataStructure.
	layout := self flameLayoutOf: coverage.
	(data at: 'frames') with: layout frames do: [ :each :frame |
			self assert: (each at: 'subSlot') equals: frame subSlot.
			self assert: (each at: 'subSlotCount') equals: frame subSlotCount ]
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testHostileDocumentJsonIsExtractedAndValid [

	| exporter html start end json |
	exporter := self hostileExporter.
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testHtmlStringAndJsonStringAreIdempotent [

	| exporter other |
	exporter := self hostileExporter.
	self assert: exporter htmlString equals: exporter htmlString.
	self assert: exporter jsonString equals: exporter jsonString.
	self assert: exporter dataStructure equals: exporter dataStructure.
	other := self hostileExporter.
	self assert: other jsonString equals: exporter jsonString
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testInjectedColorBlocksAreUsed [

	| exporter data styles |
	exporter := self standardExporter.
	exporter
		heatColorBlock: [ :depth | Color red ];
		tintColorBlock: [ :tint | Color blue ];
		underlineColorBlock: [ :tint | Color green ];
		dimmedAlpha: 0.5.
	data := exporter dataStructure.
	(data at: 'depths') do: [ :each |
		self assert: (each at: 'color') equals: '#ff0000' ].
	styles := data at: 'tintStyles'.
	styles do: [ :each |
		self assert: (each at: 'color') equals: '#0000ff' ].
	self assert: (styles last at: 'underline') equals: '#00ff00'.
	self assert: ((data at: 'layout') at: 'dimmedAlpha') equals: 0.5
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testJsonCanBeReadBackAndEqualsTheDataStructure [

	| exporter |
	exporter := self standardExporter.
	self
		assert: (NeoJSONReader fromString: exporter jsonString)
		equals: exporter dataStructure
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testJsonIsAsciiOnlyAndWithoutClosingTagNorCommentOpening [

	| json |
	json := self hostileExporter jsonString.
	self assert: (json allSatisfy: [ :each | each asInteger < 128 ]).
	self deny: (json includesSubstring: '</').
	self deny: (json includesSubstring: '<!--')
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testJsonNeverContainsAClosingTagOrACommentOpening [

	| exporter json |
	exporter := self hostileExporter.
	json := exporter jsonString.
	self deny: (json includesSubstring: '</').
	self deny: (json includesSubstring: '<!--').
	self assert: (json includesSubstring: '<\/script>')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testJsonStringCarriesTheSubSlotKeys [

	| json |
	json := self standardExporter jsonString.
	self assert: (json includesSubstring: '"subSlot"').
	self assert: (json includesSubstring: '"subSlotCount"')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testLineBandIsTheWholeLinesOfAFrameSharingItsLine [
	"Hand-derived with the lineHeight of the exported layout. Three siblings on the single line 1 (subSlotCount 3): the mark is the whole line, top 0 and height lineHeight, not a third of it (nor its 90 %). The parent frame and a frame cut on lines 3 to 4 of a text of 5 lines of 10 characters (line n starts at 11 * (n - 1) + 1): top 2 * lineHeight, height 2 * lineHeight."

	| coverage frames lineHeight band exporter frame |
	coverage := self
		            coverageOnText: (String new: 30 withAll: $a)
		            regions: {
				            (self
					             regionOf: (self entity: FamixJavaClass named: 'C')
					             from: 1
					             to: 30).
				            (self
					             regionOf: (self entity: FamixJavaMethod named: 'a')
					             from: 2
					             to: 9).
				            (self
					             regionOf: (self entity: FamixJavaMethod named: 'b')
					             from: 11
					             to: 19).
				            (self
					             regionOf: (self entity: FamixJavaMethod named: 'c')
					             from: 21
					             to: 29) }.
	exporter := self exporterOn: coverage.
	frames := exporter dataStructure at: 'frames'.
	lineHeight := (exporter dataStructure at: 'layout') at: 'lineHeight'.
	self assert: lineHeight > 3.
	frames do: [ :each |
			band := self lineBandOf: each lineHeight: lineHeight.
			self assert: band x equals: 0.
			self assert: band y equals: lineHeight ].
	self
		assert: (frames collect: [ :each | each at: 'subSlotCount' ])
		equals: #( 1 3 3 3 ).
	"the 90 % slice of the flame would be a third of the line: the band is not it"
	self assert:
		(self lineBandOf: frames third lineHeight: lineHeight) y
		> (lineHeight // 3).
	coverage := self
		            coverageOnText: (String streamContents: [ :stream |
					             5 timesRepeat: [
							             stream
								             nextPutAll: 'aaaaaaaaaa';
								             nextPut: Character lf ] ])
		            regions: { (self
				             regionOf: (self entity: FamixJavaMethod named: 'm')
				             from: 25
				             to: 40) }.
	exporter := self exporterOn: coverage.
	frame := (exporter dataStructure at: 'frames') first.
	self assert: (frame at: 'firstLine') equals: 3.
	self assert: (frame at: 'lastLine') equals: 4.
	band := self lineBandOf: frame lineHeight: lineHeight.
	self assert: band x equals: 2 * lineHeight.
	self assert: band y equals: 2 * lineHeight
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testLineStartsAreConsistentWithTheLines [

	| coverage data lines starts text |
	coverage := self standardCoverage.
	data := (self exporterOn: coverage) dataStructure.
	lines := data at: 'lines'.
	starts := data at: 'lineStarts'.
	text := coverage text.
	self assert: starts size equals: lines size.
	self assert: starts first equals: 1.
	starts with: lines do: [ :start :line |
			self
				assert: (text copyFrom: start to: start + line size - 1)
				equals: line ].
	2 to: starts size do: [ :index |
			self
				assert: (starts at: index)
				equals: (starts at: index - 1) + (lines at: index - 1) size + 1 ]
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testLinesConcatenatedAreTheTextOfTheFile [

	| coverage lines |
	coverage := self standardCoverage.
	lines := (self exporterOn: coverage) dataStructure at: 'lines'.
	self assert: lines size equals: coverage lineCount.
	self
		assert: (String streamContents: [ :stream |
					 lines
						 do: [ :line | stream nextPutAll: line ]
						 separatedBy: [ stream nextPut: Character lf ] ])
		equals: coverage text
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testMarksOfTheCodeUseTheWholeLinesAndTheFlameKeepsItsBoxes [
	"The mark .m of the highlighted entity spans the full code width, so it is a band of whole lines (lineBand), no longer the sub-line box of the flame (frameBox, 90 % of a slice when frames share a line) which gave a bordered strip across the text. frameBox is untouched and still used by the flame frames only."

	| html update flame |
	html := self standardExporter htmlString.
	self assert: (html includesSubstring: 'function lineBand(f) {').
	self assert: (html includesSubstring:
			 '"top:" + ((f.firstLine - 1) * L.lineHeight) + "px;height:" + ((f.lastLine - f.firstLine + 1) * L.lineHeight) + "px"').
	update := self
		          sectionOf: html
		          from: 'function update() {'
		          to: 'function setColumnWidth('.
	self assert: (update includesSubstring:
			 '<div class=\"m\" style=\"" + lineBand(f) + "\">').
	self deny: (update includesSubstring: 'frameBox(').
	flame := self
		         sectionOf: html
		         from: 'function renderFlame() {'
		         to: 'function statusText('.
	self assert: (flame includesSubstring: 'frameBox(f)').
	self deny: (flame includesSubstring: 'lineBand(').
	self assert: (html includesSubstring: 'function frameBox(f) {')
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testOnlyTheInnermostFramesAreLeaves [

	| exporter |
	exporter := self standardExporter.
	self deny: ((self frameOf: exporter named: 'ClassB') at: 'leaf').
	self assert: ((self frameOf: exporter named: 'm1') at: 'leaf').
	self assert: ((self frameOf: exporter named: 'm2') at: 'leaf')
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testScriptHasNoWidthBasedNameToggle [
	"The siblings keep the whole column width: the names are no longer hidden by a per-frame width (the nw class and the --fw variable are gone)."

	| html |
	html := self standardExporter htmlString.
	self deny: (html includesSubstring: '--fw').
	self deny: (html includesSubstring: '.nw').
	self deny: (html includesSubstring: '"nw"').
	self deny: (html includesSubstring: 'f.subSlotCount').
	self assert: (html includesSubstring: 'function sliceTop(').
	self assert: (html includesSubstring: 'function boxEdges(').
	self assert: (html includesSubstring: 'function frameBox(')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testScriptStacksTheFramesVerticallyInTheirSlices [
	"The viewer script cuts a line into count slices (first frame on top), a box is 90 % of its slice centred in it; the top of a frame is its slice on its first line, its bottom its slice on its last line; the column offset only moves it horizontally."

	| html |
	html := self standardExporter htmlString.
	self assert:
		(html includesSubstring: 'Math.floor(L.lineHeight * slot / count)').
	self assert: (html includesSubstring: 'Math.floor(h * 9 / 10)').
	self assert: (html includesSubstring:
			 'boxEdges(f.firstLine, f.firstLineSlot, f.firstLineCount)').
	self assert: (html includesSubstring:
			 'boxEdges(f.lastLine, f.lastLineSlot, f.lastLineCount)').
	self assert: (html includesSubstring:
			 '"top:" + a[0] + "px;height:" + Math.max(b[1] - a[0], 1) + "px"').
	self assert:
		(html includesSubstring: 'var(--colw) * " + (f.column - 1)')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testStyleSheetGroupOutlineIsDashedAndNeverATarget [
	"The .g divs of the groups are a dashed rounded outline of the column, decorative: the mouse goes through them."

	| html start rule |
	html := self standardExporter htmlString.
	start := html findString: '.g {'.
	self assert: start > 0.
	rule := html copyFrom: start to: (html indexOf: $} startingAt: start).
	self assert: (rule includesSubstring: 'dashed').
	self assert: (rule includesSubstring: 'border-radius: 3px').
	self assert: (rule includesSubstring: 'pointer-events: none')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testStyleSheetPutsTheTextAboveTheThinFaintMarks [
	"#marks is behind (z-index 0) the text (#lines is positioned, z-index 1), the mark has a 1 px border and a 0.1 opaque veil."

	| html marks lines mark veil |
	html := self standardExporter htmlString.
	marks := self sectionOf: html from: '#marks {' to: '}'.
	self assert: (marks includesSubstring: 'z-index: 0').
	self deny: (marks includesSubstring: 'z-index: 1').
	lines := self sectionOf: html from: '#lines {' to: '}'.
	self assert: (lines includesSubstring: 'position: relative').
	self assert: (lines includesSubstring: 'z-index: 1').
	mark := self sectionOf: html from: '.m {' to: '}'.
	self assert:
		(mark includesSubstring: 'border: 1px solid var(--accent)').
	self deny: (mark includesSubstring: '2px').
	veil := self sectionOf: html from: '.m::before {' to: '}'.
	self assert: (veil includesSubstring: 'opacity: 0.1;').
	self deny: (veil includesSubstring: '0.15')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testSummaryRowsAreUsedInTheSummary [

	| exporter summary |
	exporter := self standardExporter.
	exporter summaryRows: {
			#( 'Current file' '1' '2' '3' '4' '' ).
			#( 'Package' '5' '6' '7' '8' '3' ) }.
	summary := exporter dataStructure at: 'summary'.
	self assert: (summary at: 'columns') size equals: 6.
	self assert: (summary at: 'rows') size equals: 2.
	self
		assert: (summary at: 'rows') last
		equals: #( 'Package' '5' '6' '7' '8' '3' )
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testTextOfTheFileWithAScriptEndStaysInertInTheDocument [

	| class coverage exporter html back |
	class := self entity: FamixJavaClass named: 'Evil'.
	coverage := self
		            coverageOnText: '</script><!-- x'
		            regions: { (self regionOf: class from: 1 to: 5) }.
	exporter := self exporterOn: coverage.
	html := exporter htmlString.
	self assert: (self countOf: '</script>' in: html) equals: 2.
	self assert: (self countOf: '<!--' in: html) equals: 0.
	back := NeoJSONReader fromString: exporter jsonString.
	self assert: (back at: 'lines') equals: #( '</script><!-- x' ).
	self assert: (back at: 'lineStarts') equals: #( 1 )
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testThreeSiblingsOnOneLineAreCutInThreeParts [

	| coverage frames |
	coverage := self
		            coverageOnText: (String new: 30 withAll: $a)
		            regions: {
				            (self
					             regionOf: (self entity: FamixJavaClass named: 'C')
					             from: 1
					             to: 30).
				            (self
					             regionOf: (self entity: FamixJavaMethod named: 'a')
					             from: 2
					             to: 9).
				            (self
					             regionOf: (self entity: FamixJavaMethod named: 'b')
					             from: 11
					             to: 19).
				            (self
					             regionOf: (self entity: FamixJavaMethod named: 'c')
					             from: 21
					             to: 29) }.
	frames := (self exporterOn: coverage) dataStructure at: 'frames'.
	self assert: frames size equals: 4.
	self
		assert: (frames collect: [ :each | each at: 'subSlot' ])
		equals: #( 0 0 1 2 ).
	self
		assert: (frames collect: [ :each | each at: 'subSlotCount' ])
		equals: #( 1 3 3 3 )
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testTintsAndTintStylesOfTheStandardFile [

	| data styles |
	data := self standardExporter dataStructure.
	self
		assert: (data at: 'tints')
		equals:
			#( #( 1 9 1 ) #( 10 40 2 ) #( 41 49 1 ) #( 50 60 2 ) #( 61 90 1 )
			   #( 91 120 0 ) ).
	styles := data at: 'tintStyles'.
	self
		assert: (styles collect: [ :each | each at: 'depth' ])
		equals: #( 0 1 2 ).
	self
		assert: (styles collect: [ :each | each at: 'fine' ])
		equals: #( false false true ).
	styles do: [ :each |
			self
				assert: each keys asSortedCollection asArray
				equals: #( 'color' 'depth' 'fine' 'underline' ) ].
	self assert: (styles first at: 'underline') isNil.
	self assert: (styles last at: 'underline') isString
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testTintsAreContiguousAndCoverTheWholeText [

	| coverage data tints previousLast styleCount |
	coverage := self standardCoverage.
	data := (self exporterOn: coverage) dataStructure.
	tints := data at: 'tints'.
	styleCount := (data at: 'tintStyles') size.
	self assert: tints isNotEmpty.
	self assert: tints first first equals: 1.
	self assert: tints last second equals: (data at: 'size').
	previousLast := 0.
	tints do: [ :tint |
			self assert: tint size equals: 3.
			self assert: tint first equals: previousLast + 1.
			self assert: tint second >= tint first.
			self assert: (tint third between: 0 and: styleCount - 1).
			previousLast := tint second ].
	self assert: previousLast equals: coverage text size
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testTintsOfAFileWithATrailingGapStillHaveNoHole [

	| class coverage data previousLast |
	class := self entity: FamixJavaClass named: 'Gap'.
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: class from: 30 to: 60) }.
	data := (self exporterOn: coverage) dataStructure.
	previousLast := 0.
	(data at: 'tints') do: [ :tint |
			self assert: tint first equals: previousLast + 1.
			previousLast := tint second ].
	self assert: previousLast equals: 120
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testTypeOfAnEntityThatIsNotAFamixEntityIsItsClassName [
	"A region on a plain string: the type is the name of its class, with the neutral color, and no failure."

	| coverage data |
	coverage := self
		            coverageOnText: self standardText
		            regions: { (self regionOf: 'plain' from: 1 to: 10) }.
	data := (self exporterOn: coverage) dataStructure.
	self assert: (data at: 'frames') size equals: 1.
	self assert: (data at: 'entities') size equals: 1.
	self assert: ((data at: 'entities') first at: 'name') equals: 'plain'.
	self
		assert: ((data at: 'entities') first at: 'type')
		equals: 'ByteString'.
	self
		assert: ((data at: 'types') collect: [ :each | each at: 'name' ])
		equals: #( 'ByteString' ).
	self assertIsHexColor: ((data at: 'frames') first at: 'color')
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

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testUnreadableFileHasNilPercentagesAndNoFrames [

	| exporter data |
	exporter := self exporterOn: MMCCoveragePresenter emptyCoverage.
	data := exporter dataStructure.
	self assert: (data at: 'frames') isEmpty.
	self assert: (data at: 'lines') isEmpty.
	self assert: (data at: 'lineStarts') isEmpty.
	self assert: (data at: 'tints') isEmpty.
	self assert: ((data at: 'metrics') at: 'coveredPercentage') isNil.
	self assert: ((data at: 'metrics') at: 'finePercentage') isNil.
	self assert: (exporter jsonString includesSubstring: 'null').
	self assert: (exporter htmlString includesSubstring: 'id="data"')
]

{ #category : 'tests' }
MMCLayerHtmlExporterTest >> testWithoutPaletteTheColorsAreHexadecimalGrays [

	| exporter data |
	exporter := MMCLayerHtmlExporter
		            for: self standardCoverage
		            palette: nil
		            fileName: 'B.java'
		            modelName: 'M'
		            metricsText: ''.
	data := exporter dataStructure.
	self assert: (data at: 'frames') isNotEmpty.
	(data at: 'frames') do: [ :each |
		self assertIsHexColor: (each at: 'color') ].
	(data at: 'types') do: [ :each |
		self assertIsHexColor: (each at: 'color') ]
]
