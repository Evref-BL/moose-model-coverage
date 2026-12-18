"
Backend (no UI) comparing the coverage of two Famix models A and B imported from the SAME source, possibly by different import processes. Coverage is measured per file with MMCModelFiles / MMCFileCoverage (package MooseModelCoverage-V2, which is not modified).

Creation: MMCCoverageComparison between: aModelA and: aModelB builds one MMCModelFiles per side; betweenFiles: filesA and: filesB reuses existing MMCModelFiles. The comparison has NO notion of hidden type: coverages are computed with an empty set of hidden types on both sides, independently of the MMCColorSchemeRegistry. With between:and: the MMCModelFiles are created here with an empty hidden type set. With betweenFiles:and:, the MMCModelFiles of the caller are never modified: when they have no hidden type they are reused (and then shared with the caller: invalidate invalidates them too), otherwise a fresh MMCModelFiles with no hidden type is built on their model (limit: the model is read through the instance variable #model of MMCModelFiles, which has no accessor).

Verdict, computed at creation WITHOUT reading any file text, in this order: #nilModel; #missingRootFolder (the model has no EXPLICIT rootFolder attribute, MooseModel>>rootFolder never being nil is misleading); #rootFolderNotFound (the explicit root folder does not exist on disk); #differentRootFolders (canonical paths differ); #noFileInModel; #noCommonFile (no common relative name). When the verdict is incomparable no method raises an error: they answer empty collections or nil, and summary is empty.

Warnings (see MMCComparisonWarning): #sameModel when both sides are the same model (accepted), #fileOnlyInA / #fileOnlyInB (one per file), #externalFile (relative name that is an absolute path) at creation; #textsDiffer, #unreadableInA/B and #outOfBoundsAnchors (with count, per side) for the files already computed.

Files: commonFileNames are the relative names present on both sides, sorted like MMCModelFiles>>files (lowercase). fileComparisonFor: computes lazily one MMCFileComparison (cached; the text of the file is read once per side by MMCModelFiles). A file whose texts differ is excluded (state #textsDiffer). summary aggregates only the files already computed (call computeAll or use fullSummary for the exact global value). rankedByDivergence sorts the computed comparable files by decreasing significantDivergenceSize, then decreasing relativeDivergence, then lowercase name. Default unit: significant characters (see MMCFileComparison). invalidate drops the comparisons and invalidates both MMCModelFiles.

PHASE B: entity types and layers aggregated over the files ALREADY computed and comparable (never computing a file by themselves; the full... versions call computeAll first): typeComparisons / fullTypeComparisons (MMCTypeComparison summed per type, shares measured against the total divergence of those files), typeNamesOnlyInA / typeNamesOnlyInB, layerSummary / fullLayerSummary (MMCLayerComparisonSummary, secondary: depths depend on the granularity of the regions of each importer). Filters for a view, all on the computed files, sorted like rankedByDivergence and empty when incomparable: comparisonsWithState:, divergentComparisons (significantDivergenceSize > 0), identicalComparisons (comparable with no significant divergence), excludedComparisons (not comparable), comparisonsInvolvingType: (divergence of the type > 0). The divergence zones, type and layer comparisons are cached in the MMCFileComparisons, so invalidate drops them as well. The result objects keep no model entity.
"
Class {
	#name : 'MMCCoverageComparison',
	#superclass : 'Object',
	#instVars : [
		'modelA',
		'modelB',
		'filesA',
		'filesB',
		'verdict',
		'staticWarnings',
		'comparisons',
		'rootFolderA',
		'rootFolderB',
		'commonNames',
		'namesOnlyA',
		'namesOnlyB',
		'fileByNameA',
		'fileByNameB'
	],
	#category : 'MooseModelCoverage-Compare',
	#package : 'MooseModelCoverage-Compare'
}

{ #category : 'instance creation' }
MMCCoverageComparison class >> between: aModelA and: aModelB [
	"Compare two models (either may be nil: the verdict is then #nilModel). No file text is read."

	^ self new
		  setModelA: aModelA
		  modelB: aModelB
		  filesA: nil
		  filesB: nil;
		  yourself
]

{ #category : 'instance creation' }
MMCCoverageComparison class >> betweenFiles: aModelFilesA and: aModelFilesB [
	"Compare the models of two existing MMCModelFiles. They are not modified; see the class comment for the hidden types."

	^ self new
		  setModelA: (self modelOfFiles: aModelFilesA)
		  modelB: (self modelOfFiles: aModelFilesB)
		  filesA: aModelFilesA
		  filesB: aModelFilesB;
		  yourself
]

{ #category : 'instance creation' }
MMCCoverageComparison class >> modelOfFiles: aModelFilesOrNil [
	"MMCModelFiles has no accessor for its model."

	^ aModelFilesOrNil ifNotNil: [ :files | files instVarNamed: 'model' ]
]

{ #category : 'private' }
MMCCoverageComparison >> addFileWarningsFrom: allNames [

	namesOnlyA do: [ :name |
			staticWarnings add: (MMCComparisonWarning
					 kind: #fileOnlyInA
					 side: #A
					 file: name
					 message: 'File only in model A: ' , name) ].
	namesOnlyB do: [ :name |
			staticWarnings add: (MMCComparisonWarning
					 kind: #fileOnlyInB
					 side: #B
					 file: name
					 message: 'File only in model B: ' , name) ].
	allNames do: [ :name |
			name asFileReference isAbsolute ifTrue: [
					| side |
					side := self
						        sideOfA: (fileByNameA includesKey: name)
						        b: (fileByNameB includesKey: name).
					staticWarnings add: (MMCComparisonWarning
							 kind: #externalFile
							 side: side
							 file: name
							 message: 'File outside the root folder: ' , name) ] ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> commonFileNames [
	"Relative names present on both sides, sorted like MMCModelFiles>>files; empty when incomparable."

	^ commonNames copy
]

{ #category : 'private' }
MMCCoverageComparison >> comparableFileComparisons [
	"Answer the computed MMCFileComparisons that are comparable, in commonFileNames order."

	^ self computedFileComparisons select: [ :each | each isComparable ]
]

{ #category : 'filters' }
MMCCoverageComparison >> comparisonsInvolvingType: aTypeName [
	"Answer the computed comparable files where the divergence attributed to the type aTypeName (see MMCFileComparison>>typeComparisonFor:) is not 0, sorted like rankedByDivergence."

	^ self rankedByDivergence select: [ :each |
			  (each typeComparisonFor: aTypeName)
				  ifNil: [ false ]
				  ifNotNil: [ :typeComparison | typeComparison divergenceSize > 0 ] ]
]

{ #category : 'filters' }
MMCCoverageComparison >> comparisonsWithState: aState [
	"Answer the computed MMCFileComparisons whose state is aState (#comparable, #textsDiffer, #unreadableA, #unreadableB, #unreadableBoth), sorted like rankedByDivergence. Empty when incomparable."

	^ self sortedByDivergence:
		  (self computedFileComparisons select: [ :each |
			   each state = aState ])
]

{ #category : 'filters' }
MMCCoverageComparison >> comparisonsWithTypeMismatch [
	"Answer the computed comparable files with a type mismatch (hasTypeMismatch), by decreasing significantTypeMismatchSize, then lowercase relative name. Nothing is computed; empty when nothing is comparable."

	^ (self comparableFileComparisons select: [ :each |
		   each hasTypeMismatch ]) sorted: [ :a :b |
			  a significantTypeMismatchSize = b significantTypeMismatchSize
				  ifTrue: [
				  a relativeName asLowercase <= b relativeName asLowercase ]
				  ifFalse: [
				  a significantTypeMismatchSize > b significantTypeMismatchSize ] ]
]

{ #category : 'actions' }
MMCCoverageComparison >> computeAll [
	"Compute the comparison of every common file (nothing when incomparable)."

	commonNames do: [ :name | self fileComparisonFor: name ]
]

{ #category : 'private' }
MMCCoverageComparison >> computeVerdict [

	| found |
	self nilModelVerdict ifNotNil: [ :v | ^ v ].
	modelA == modelB ifTrue: [
			staticWarnings add: (MMCComparisonWarning
					 kind: #sameModel
					 side: #both
					 file: nil
					 message: 'Both sides are the same model') ].
	found := self missingRootFolderVerdict.
	found ifNotNil: [ ^ found ].
	found := self rootFolderNotFoundVerdict.
	found ifNotNil: [ ^ found ].
	found := self differentRootFoldersVerdict.
	found ifNotNil: [ ^ found ].
	self prepareFiles.
	found := self noFileVerdict.
	found ifNotNil: [ ^ found ].
	commonNames ifEmpty: [
			^ MMCComparisonVerdict
				  incomparable: #noCommonFile
				  message: 'The two models have no file in common' ].
	^ MMCComparisonVerdict comparable
]

{ #category : 'accessing' }
MMCCoverageComparison >> computedFileComparisons [
	"Answer the already computed MMCFileComparisons in commonFileNames order, nothing is computed."

	^ (commonNames select: [ :name | comparisons includesKey: name ])
		  collect: [ :name | comparisons at: name ]
]

{ #category : 'private' }
MMCCoverageComparison >> differentRootFoldersVerdict [

	| details |
	rootFolderA path segments asArray = rootFolderB path segments asArray
		ifTrue: [ ^ nil ].
	details := Dictionary new.
	details at: #pathA put: rootFolderA pathString.
	details at: #pathB put: rootFolderB pathString.
	^ MMCComparisonVerdict
		  incomparable: #differentRootFolders
		  message:
			  'Different root folders: A = ' , rootFolderA pathString
			  , ', B = ' , rootFolderB pathString
		  sides: #both
		  details: details
]

{ #category : 'filters' }
MMCCoverageComparison >> divergentComparisons [
	"Answer the computed comparable files whose significantDivergenceSize is not 0, sorted like rankedByDivergence."

	^ self rankedByDivergence select: [ :each |
		  each significantDivergenceSize > 0 ]
]

{ #category : 'filters' }
MMCCoverageComparison >> excludedComparisons [
	"Answer the computed files whose state is not #comparable (texts differ, unreadable), sorted like rankedByDivergence (that is by name, their sizes being 0)."

	^ self sortedByDivergence:
		  (self computedFileComparisons reject: [ :each | each isComparable ])
]

{ #category : 'private' }
MMCCoverageComparison >> explicitRootOf: aModel [
	"Answer the explicit rootFolder attribute of aModel (String or FileReference), nil when absent or empty."

	| root |
	root := aModel attributeAt: #rootFolder ifAbsent: [ nil ].
	^ (root isNil or: [ root isString and: [ root isEmpty ] ])
		  ifTrue: [ nil ]
		  ifFalse: [ root ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> fileComparisonFor: aRelativeName [
	"Answer the MMCFileComparison of the common file named aRelativeName (computed on first request, then cached), nil when the comparison is incomparable or the file is not common."

	verdict isComparable ifFalse: [ ^ nil ].
	(fileByNameA includesKey: aRelativeName) ifFalse: [ ^ nil ].
	(fileByNameB includesKey: aRelativeName) ifFalse: [ ^ nil ].
	^ comparisons at: aRelativeName ifAbsentPut: [
			  MMCFileComparison
				  relativeName: aRelativeName
				  coverageA: (filesA coverageFor: (fileByNameA at: aRelativeName))
				  coverageB: (filesB coverageFor: (fileByNameB at: aRelativeName)) ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> fileComparisons [
	"Compute every common file, then answer the MMCFileComparisons in commonFileNames order."

	self computeAll.
	^ commonNames collect: [ :name | comparisons at: name ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> fileNamesOnlyInA [

	^ namesOnlyA copy
]

{ #category : 'accessing' }
MMCCoverageComparison >> fileNamesOnlyInB [

	^ namesOnlyB copy
]

{ #category : 'accessing' }
MMCCoverageComparison >> filesA [
	"The MMCModelFiles of side A (nil when the verdict was decided before their construction)."

	^ filesA
]

{ #category : 'accessing' }
MMCCoverageComparison >> filesB [

	^ filesB
]

{ #category : 'layers' }
MMCCoverageComparison >> fullLayerSummary [
	"Compute every common file, then answer the layerSummary."

	self computeAll.
	^ self layerSummary
]

{ #category : 'accessing' }
MMCCoverageComparison >> fullSummary [
	"Compute every common file, then answer the summary."

	self computeAll.
	^ self summary
]

{ #category : 'entity types' }
MMCCoverageComparison >> fullTypeComparisons [
	"Compute every common file, then answer the typeComparisons."

	self computeAll.
	^ self typeComparisons
]

{ #category : 'filters' }
MMCCoverageComparison >> identicalComparisons [
	"Answer the computed comparable files without any significant divergence (a divergence made only of blanks does not count), sorted like rankedByDivergence."

	^ self rankedByDivergence select: [ :each |
		  each significantDivergenceSize = 0 ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> incomparableReason [
	"nil when comparable."

	^ verdict reason
]

{ #category : 'actions' }
MMCCoverageComparison >> invalidate [
	"Drop the cached comparisons and invalidate both MMCModelFiles (the file inventories are kept)."

	comparisons := Dictionary new.
	filesA ifNotNil: [ :files | files invalidate ].
	filesB ifNotNil: [ :files | files invalidate ]
]

{ #category : 'testing' }
MMCCoverageComparison >> isComparable [

	^ verdict isComparable
]

{ #category : 'testing' }
MMCCoverageComparison >> isComplete [
	"Every common file is computed (true when incomparable: nothing is left to compute)."

	^ comparisons size >= commonNames size
]

{ #category : 'accessing' }
MMCCoverageComparison >> labelA [
	"Name of model A ('nil' when there is no model)."

	^ modelA ifNil: [ 'nil' ] ifNotNil: [ :m | m name ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> labelB [

	^ modelB ifNil: [ 'nil' ] ifNotNil: [ :m | m name ]
]

{ #category : 'layers' }
MMCCoverageComparison >> layerSummary [
	"Answer the MMCLayerComparisonSummary of the files ALREADY computed and comparable (the layer comparison of each of them is computed on demand and cached in it; see fullLayerSummary). SECONDARY: depths depend on the granularity of the regions of each importer. Empty when incomparable."

	^ MMCLayerComparisonSummary comparisons:
		  (self comparableFileComparisons collect: [ :each |
			   each layerComparison ])
]

{ #category : 'private' }
MMCCoverageComparison >> missingRootFolderVerdict [

	| rootA rootB side |
	rootA := self explicitRootOf: modelA.
	rootB := self explicitRootOf: modelB.
	rootA ifNotNil: [ rootFolderA := rootA asFileReference canonicalize ].
	rootB ifNotNil: [ rootFolderB := rootB asFileReference canonicalize ].
	side := self sideOfA: rootA isNil b: rootB isNil.
	side ifNil: [ ^ nil ].
	^ MMCComparisonVerdict
		  incomparable: #missingRootFolder
		  message: (self sideLabel: side) , ': no explicit root folder'
		  sides: side
		  details: Dictionary new
]

{ #category : 'accessing' }
MMCCoverageComparison >> modelA [

	^ modelA
]

{ #category : 'accessing' }
MMCCoverageComparison >> modelB [

	^ modelB
]

{ #category : 'private' }
MMCCoverageComparison >> nilModelVerdict [

	| side |
	side := self sideOfA: modelA isNil b: modelB isNil.
	side ifNil: [ ^ nil ].
	^ MMCComparisonVerdict
		  incomparable: #nilModel
		  message: (self sideLabel: side) , ': nil model'
		  sides: side
		  details: Dictionary new
]

{ #category : 'private' }
MMCCoverageComparison >> noFileVerdict [

	| side |
	side := self sideOfA: fileByNameA isEmpty b: fileByNameB isEmpty.
	side ifNil: [ ^ nil ].
	^ MMCComparisonVerdict
		  incomparable: #noFileInModel
		  message: (self sideLabel: side) , ': no file anchored in the model'
		  sides: side
		  details: Dictionary new
]

{ #category : 'private' }
MMCCoverageComparison >> prepareFiles [

	| namesA namesB |
	filesA := self usableFilesFor: modelA given: filesA.
	filesB := self usableFilesFor: modelB given: filesB.
	namesA := filesA files collect: [ :each |
			          | name |
			          name := filesA relativeNameOf: each.
			          fileByNameA at: name put: each.
			          name ].
	namesB := filesB files collect: [ :each |
			          | name |
			          name := filesB relativeNameOf: each.
			          fileByNameB at: name put: each.
			          name ].
	commonNames := (namesA select: [ :each |
		                fileByNameB includesKey: each ]) asArray.
	namesOnlyA := (namesA reject: [ :each |
		               fileByNameB includesKey: each ]) asArray.
	namesOnlyB := (namesB reject: [ :each |
		               fileByNameA includesKey: each ]) asArray.
	self addFileWarningsFrom: namesA , namesOnlyB
]

{ #category : 'private' }
MMCCoverageComparison >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: verdict;
		nextPut: $)
]

{ #category : 'accessing' }
MMCCoverageComparison >> rankedByDivergence [
	"Answer the computed comparable MMCFileComparisons by decreasing significantDivergenceSize, then decreasing relativeDivergence, then lowercase relative name. Use computeAll first to rank every file."

	^ self sortedByDivergence: self comparableFileComparisons
]

{ #category : 'accessing' }
MMCCoverageComparison >> rootFolderA [
	"Canonical path of the explicit root folder of model A (a String), nil when it has none."

	^ rootFolderA ifNotNil: [ :root | root pathString ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> rootFolderB [

	^ rootFolderB ifNotNil: [ :root | root pathString ]
]

{ #category : 'private' }
MMCCoverageComparison >> rootFolderNotFoundVerdict [

	| side details |
	side := self
		        sideOfA: rootFolderA exists not
		        b: rootFolderB exists not.
	side ifNil: [ ^ nil ].
	details := Dictionary new.
	details at: #pathA put: rootFolderA pathString.
	details at: #pathB put: rootFolderB pathString.
	^ MMCComparisonVerdict
		  incomparable: #rootFolderNotFound
		  message:
			  (self sideLabel: side) , ' root folder not found: ' , (side = #B
				   ifTrue: [ rootFolderB pathString ]
				   ifFalse: [
						   side = #A
							   ifTrue: [ rootFolderA pathString ]
							   ifFalse: [
							   rootFolderA pathString , ' / ' , rootFolderB pathString ] ])
		  sides: side
		  details: details
]

{ #category : 'private' }
MMCCoverageComparison >> setModelA: aModelA modelB: aModelB filesA: aFilesA filesB: aFilesB [

	modelA := aModelA.
	modelB := aModelB.
	filesA := aFilesA.
	filesB := aFilesB.
	staticWarnings := OrderedCollection new.
	comparisons := Dictionary new.
	commonNames := #(  ).
	namesOnlyA := #(  ).
	namesOnlyB := #(  ).
	fileByNameA := Dictionary new.
	fileByNameB := Dictionary new.
	verdict := self computeVerdict
]

{ #category : 'private' }
MMCCoverageComparison >> sideLabel: aSide [

	^ aSide = #both
		  ifTrue: [ 'Both models' ]
		  ifFalse: [ 'Model ' , aSide ]
]

{ #category : 'private' }
MMCCoverageComparison >> sideOfA: aBooleanA b: aBooleanB [
	"Answer #both, #A, #B or nil according to the sides where the booleans hold."

	(aBooleanA and: [ aBooleanB ]) ifTrue: [ ^ #both ].
	aBooleanA ifTrue: [ ^ #A ].
	aBooleanB ifTrue: [ ^ #B ].
	^ nil
]

{ #category : 'filters' }
MMCCoverageComparison >> significantTypeMismatchSize [
	"Total significant type mismatch characters over the computed comparable files."

	^ self comparableFileComparisons
		  inject: 0
		  into: [ :sum :each | sum + each significantTypeMismatchSize ]
]

{ #category : 'private' }
MMCCoverageComparison >> sortedByDivergence: aCollectionOfFileComparisons [
	"Sort by decreasing significantDivergenceSize, then decreasing relativeDivergence (nil counts as 0), then lowercase relative name."

	^ aCollectionOfFileComparisons sorted: [ :a :b |
			  a significantDivergenceSize ~= b significantDivergenceSize
				  ifTrue: [
				  a significantDivergenceSize > b significantDivergenceSize ]
				  ifFalse: [
						  | relativeA relativeB |
						  relativeA := a relativeDivergence ifNil: [ 0 ].
						  relativeB := b relativeDivergence ifNil: [ 0 ].
						  relativeA ~= relativeB
							  ifTrue: [ relativeA > relativeB ]
							  ifFalse: [
							  a relativeName asLowercase <= b relativeName asLowercase ] ] ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> summary [
	"Aggregate of the files already computed (empty when incomparable); see fullSummary for an exact global value."

	verdict isComparable ifFalse: [ ^ MMCComparisonSummary empty ].
	^ MMCComparisonSummary
		  comparisons: self computedFileComparisons
		  commonFileCount: commonNames size
		  filesOnlyA: namesOnlyA size
		  filesOnlyB: namesOnlyB size
]

{ #category : 'entity types' }
MMCCoverageComparison >> typeComparisons [
	"Answer one MMCTypeComparison per entity type, summed over the files ALREADY computed and comparable (nothing is computed here; see fullTypeComparisons), sorted by decreasing significantDivergenceSize then type name. The share of each type is measured against the total divergence of these files. Empty when incomparable."

	| files names |
	files := self comparableFileComparisons.
	names := Set new.
	files do: [ :each | names addAll: each typeNames ].
	^ (names collect: [ :name |
			   MMCTypeComparison sum: (files collect: [ :each |
						    (each typeComparisonFor: name) ifNil: [
								    MMCTypeComparison
									    typeName: name
									    intervalsA: #(  )
									    intervalsB: #(  )
									    in: each ] ]) ]) sorted: [ :a :b | a sortsBefore: b ]
]

{ #category : 'filters' }
MMCCoverageComparison >> typeMismatchSize [
	"Total raw type mismatch characters over the computed comparable files."

	^ self comparableFileComparisons
		  inject: 0
		  into: [ :sum :each | sum + each typeMismatchSize ]
]

{ #category : 'entity types' }
MMCCoverageComparison >> typeNamesOnlyInA [
	"Answer the sorted type names that have regions in A and none in B over the files already computed and comparable."

	^ ((self typeComparisons select: [ :each | each isOnlyInA ])
		   collect: [ :each | each typeName ]) sorted
]

{ #category : 'entity types' }
MMCCoverageComparison >> typeNamesOnlyInB [
	"Answer the sorted type names that have regions in B and none in A over the files already computed and comparable."

	^ ((self typeComparisons select: [ :each | each isOnlyInB ])
		   collect: [ :each | each typeName ]) sorted
]

{ #category : 'private' }
MMCCoverageComparison >> usableFilesFor: aModel given: aModelFilesOrNil [
	"Never modify the MMCModelFiles of the caller: reuse it when it has no hidden type, otherwise build a clean one."

	^ (aModelFilesOrNil notNil and: [
		   aModelFilesOrNil hiddenTypeNames isEmpty ])
		  ifTrue: [ aModelFilesOrNil ]
		  ifFalse: [
				  (MMCModelFiles on: aModel)
					  hiddenTypeNames: Set new;
					  yourself ]
]

{ #category : 'accessing' }
MMCCoverageComparison >> verdict [

	^ verdict
]

{ #category : 'accessing' }
MMCCoverageComparison >> warnings [
	"Answer the creation warnings followed by those of the files already computed (in commonFileNames order)."

	| result |
	result := staticWarnings copy.
	commonNames do: [ :name |
			comparisons
				at: name
				ifPresent: [ :each | result addAll: (self warningsOf: each) ] ].
	^ result
]

{ #category : 'private' }
MMCCoverageComparison >> warningsOf: aFileComparison [
	"Answer the warnings raised by a computed comparison."

	| result name state |
	result := OrderedCollection new.
	name := aFileComparison relativeName.
	state := aFileComparison state.
	state = #textsDiffer ifTrue: [
			result add: (MMCComparisonWarning
					 kind: #textsDiffer
					 side: #both
					 file: name
					 message: 'Texts differ, file excluded: ' , name) ].
	(state = #unreadableA or: [ state = #unreadableBoth ]) ifTrue: [
			result add: (MMCComparisonWarning
					 kind: #unreadableInA
					 side: #A
					 file: name
					 message: 'Unreadable in model A: ' , name) ].
	(state = #unreadableB or: [ state = #unreadableBoth ]) ifTrue: [
			result add: (MMCComparisonWarning
					 kind: #unreadableInB
					 side: #B
					 file: name
					 message: 'Unreadable in model B: ' , name) ].
	aFileComparison isComparable ifTrue: [
			{
				(#A -> aFileComparison coverageA).
				(#B -> aFileComparison coverageB) } do: [ :each |
					| count |
					count := each value ignoredAnchors count: [ :ignored |
						         ignored reason = #outOfBounds ].
					count > 0 ifTrue: [
							result add: (MMCComparisonWarning
									 kind: #outOfBoundsAnchors
									 side: each key
									 file: name
									 message:
										 count printString , ' out of bounds anchor(s) in model '
										 , each key , ': ' , name) ] ] ].
	^ result
]
