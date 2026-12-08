"
I show a file with the text covered by the FileAnchors of a Moose model highlighted (one color per entity type and nesting depth, a specific color for the uncovered text). The window has three columns. On the left, the file selector (with an inventory, see below) above the tree of the Moose model (a MMCModelNavigator): by default only the entities covered by the file and their ancestors are shown; the ""Whole model"" check box (or #treeFilter: #all) shows the entire model; entities without a region of their own are drawn in grey. In the middle, the highlighted text. On the right, the list of the uncovered zones (selecting one selects it in the text) and the details of the entities at the cursor position. On top, a summary of the coverage. The coverage is an MMCFileCoverage; the Moose model may be nil (empty tree). Build me with #on:, #on:theme:, #on:model:, #on:model:theme:, #forModel:file: or #openOn:file:; #updateFileCoverage: keeps the model and the tree filter, #updateFileCoverage:model: replaces the model too.

Synchronisation tree <-> text: selecting an entity in the tree selects its first region in the text and shows its details; moving the selection or the cursor in the text selects the deepest entity at its start in the tree (unfolding its ancestors), or clears the tree selection when there is none. isSynchronizing prevents loops. Drift trap: selecting an entity in the tree selects its region in the text, and the text announces that selection back; an interval that is exactly a region of the entity selected in the tree is ignored, otherwise Engine (1-50) would be replaced by its attribute starting at the same character.

Layout: nested SpPanedLayouts, two movable dividers (about 0.27 / 0.47 / 0.26 of the width): tree column, text, uncovered zones and details. The left panel is 0.27 of the width (the titled frames take a few pixels of the tree) so that at initialExtent (1300@700) a label of 39 characters plus the icon and the scroll bar fits in the tree table.

Empty states: treeStatusPresenter (between the check box and the tree) shows treeStatusText: no Moose model, or no entity of the model anchored in the file (with the rootFolder). The Whole model check box is disabled without model. A relative path given to #forModel:file: is resolved against the rootFolder of the model.

Examples (pragma <example>): MMCCoveragePresenter example opens a fictive bank model; newExample answers it not opened. MMCCoveragePresenter multiFileExample opens a multi-file model (sources in sub folders, one file absent from the disk, partial and full coverage, a class and a package without anchor); newMultiFileExample answers it not opened. Its sources are written in a new folder mmc-multifile-example-<UUID> under FileLocator temp, used as rootFolder and NOT deleted.

Known limits
- Performance in a real window: about 1.4 s to open and 0.3 s to change the file for 60 000 characters / 600 regions; about 4 s and 1.3 s for 200 000 / 2 000; about 11 s and 7 s for 500 000 / 7 000 (removing the Rubric segments with removeAllTextSegmentDecorations is quadratic).
- The highlight colors are chosen when the window opens, from the background of the text widget. A change of Pharo theme while the window is open is not followed: use applyTheme:.
- A real mouse click was not automated: the cursor tracking and the synchronisation are verified by programmatic Rubric selection.
- Selecting in the tree an entity without region in this file does not move the text (the details say so).
Tree context menu ""Inspect"" (right click): opens the Pharo inspector on the selected entity (entity inspect); the action is injectable with inspectAction:.

File by file navigation (with inventory): #forModel: and #openOn: (and #openOn:file:, opened on that file, when the inventory holds it) build the presenter on a MMCModelFiles (modelFiles): files sorted by relative path, unreadable ones listed with the label ""<relative>  (warning sign) unreadable"". The coverage is computed on demand: opening computes only the current file (currentFile); the label of the other files is ""<relative>  ?"" until computed, then ""<relative>  P%"". API: showFile:, previousFile, nextFile (complete sorted order, filter ignored), nextUncoveredFile (skips unreadable files, computes on demand, loops, does nothing if the only candidate is the current file), computeAllFiles, visibleFiles (text filter on the relative name, ignoring case), fileLabelFor:, globalSummaryText (Files: N, computed K/N, covered P%), windowTitleText (Coverage - <relative> (i/N)), kept by the open window. Widgets: fileFilterPresenter, fileListPresenter, previousFileButton, nextFileButton, nextUncoveredFileButton, computeAllButton, filesSummaryPresenter.
Automatic switch: selecting in the tree an entity without region in the current file switches to the first file of filesOf: where it has a region and selects the region (nothing moves when it has no region anywhere). The tree selection is kept after a file change when its entity is still visible.
#on:, #on:model: and #forModel:file: build a presenter WITHOUT inventory: modelFiles and currentFile are nil, the file widgets are disabled, windowTitleText is Coverage and the file navigation messages do nothing.
Limits: the file list is rebuilt at each file change (labels are recomputed); an unreadable file counts as computed with 0 character in the global summary; the model is not observed (use modelFiles invalidate and rebuild after changing it).

Warning icon in the tree: the tree is a SpTreeTablePresenter (not a SpTreePresenter, which has no columns) with exactly two columns: the text (SpStringTableColumn: treeLabelFor: and treeColorFor:) then the image column (treeIconColumn, SpImageTableColumn) whose evaluation is warningIconFor:. The shared small warning icon (Smalltalk ui icons #smallWarning, 16x16) is drawn at the RIGHT of the name of every entity WITHOUT SourceAnchor (MMCModelNavigator>>hasSourceAnchor:), packages and namespaces included, because such an entity cannot be shown in the text; warningTextFor: gives the explanation ('No source anchor: this entity cannot be shown in the text'). The warning depends neither on the filter mode, nor on the current file. Limit: the icon only signals the ABSENCE of a SourceAnchor, not an invalid anchor nor an anchor to an unreadable or missing file. The file anchors of the model are not listed in the tree in the whole model mode.

Selection after a click that changes the file: the click on a row calls treeSelectionChangedTo:, which switches file and rebuilds the roots, then FastTable reapplies its OLD row index (another entity became selected, and Inspect received it). switchToFile:selecting: therefore also defers (application defer:, run in the next Morphic cycle, no delay) deferTreeRealignmentOn:, which selects the entity again and aligns the selected row of the widget on it (realignTreeSelectionOn:, alignTreeWidgetOn:), inside synchronizingDo: so that nothing echoes.

Panel titles: panelTitles answers #('Summary' 'Files' 'Model' 'Source text' 'Uncovered zones' 'Details'), the visible titles in display order. Each leaf widget (summary, file list, tree, text, uncovered zones, details) is wrapped by titled:around: in an SpFrameLayout whose label is drawn in a strip above the panel (SpMorphicFrameLayoutMorph); the outer SpPanedLayouts are unchanged. The Files frame is 172 px high (150 for the list plus the title strip), the summary 44 px. The Files title stays when there is no inventory (list disabled).

Tree context menu, second item ""Open source file in file manager"": sourceFileOf: answers the canonical FileReference of the source file of an entity (with inventory: currentFile when the entity has a file there, else modelFiles fileOf:; without inventory: its file anchor resolved against the rootFolder of the model; nil when absent from the disk, without model or for anything that is not an entity); the item is disabled when it is nil. openSourceFileOfTreeEntity evaluates openFileAction (injectable with openFileAction:) with that file; it does nothing without selection or file. Native opening (default, revealInFileManager:, never run by the tests): macOS LibC runCommand: 'open -R <path>' (the Finder shows the file selected), Windows 'explorer /select,<path>', other platforms openInOSFileBrowser on the parent folder. The command is built by the pure nativeRevealCommandFor:platform: with shellQuoted: (single quotes, apostrophes escaped) or windowsQuoted: (path refused, nothing opened, when it holds a double quote, a percent or a line break).
Limits of the native opening: not run in the tests (only the command construction is), non ASCII paths depend on how LibC passes the string to the shell, and an entity with several files opens its current file or else its first file.

Set root folder: the button setRootFolderButton (""Set root folder"", with an ellipsis) is at the top right of the line of the Whole model check box (a left to right SpBoxLayout: check box expand: true, button expand: false), in treeColumnLayout. It is enabled only with an inventory; its help is ""Root folder: <path>"" or ""Root folder: (none)"", recomputed at each change. A click does chooseRootFolder: the block rootFolderChooser (injectable with rootFolderChooser:, without argument, answering a FileReference or nil) is evaluated once; nil changes nothing. The default block is the dialog of the Set Root Folder action of the Moose Models Browser (MiSetRootFolderCommand): StOpenDirectoryPresenter modal titled ""Choose the root folder for the sources of <model name>"", nil when cancelled. The tests never evaluate it. setRootFolder: (FileReference, locator or path String of an existing folder; anything else, nil, or no inventory is ignored without error) does model rootFolder: <folder fullName> (a String, as Moose does), builds a new MMCModelFiles on the model, then loadFile: (the part of showFile: that skips the current file test, so that the current file is reloaded) on the current file when it is still in the new inventory, else on the first sorted file. File list, text, uncovered zones, tree (mode and selection kept when the entity stays visible), summaries, window title, navigation buttons and help are refreshed, the file filter is kept, only the current file is computed, no echo (isSynchronizing is false at the end). Performance: setRootFolder: takes less than 2 s on 2000 files (checked by a test). The model is shared: another presenter on the same model must be rebuilt to see the new inventory.
"
Class {
	#name : 'MMCCoveragePresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'fileCoverage',
		'plan',
		'palette',
		'theme',
		'uncoveredRegions',
		'decorators',
		'textPresenter',
		'uncoveredListPresenter',
		'detailsPresenter',
		'summaryPresenter',
		'themeIsForced',
		'model',
		'navigator',
		'treePresenter',
		'wholeModelTogglePresenter',
		'treeFilter',
		'isUpdatingToggle',
		'isSynchronizing',
		'treeStatusPresenter',
		'treeStatusText',
		'inspectAction',
		'modelFiles',
		'currentFile',
		'fileListPresenter',
		'fileFilterPresenter',
		'previousFileButton',
		'nextFileButton',
		'nextUncoveredFileButton',
		'computeAllButton',
		'filesSummaryPresenter',
		'isUpdatingFileList',
		'openFileAction',
		'setRootFolderButton',
		'rootFolderChooser',
		'emphasizedEntity',
		'fileNodes',
		'colorScheme',
		'isColorSchemeExplicit',
		'isApplyingColorScheme',
		'colorSchemeSubscription',
		'colorsButton',
		'colorSettingsOpener',
		'colorSettingsWindow',
		'summaryDisplayPresenter',
		'layersPresenter',
		'notebookPresenter',
		'layersKey',
		'openBrowserAction'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'examples - private' }
MMCCoveragePresenter class >> addExampleAnchorTo: anEntity file: aFileName interval: anInterval in: aModel [
	"Give anEntity an indexed file anchor on aFileName at anInterval, and add the anchor to aModel."

	| anchor |
	anchor := FamixJavaIndexedFileAnchor new.
	anchor fileName: aFileName.
	anchor startPos: anInterval first.
	anchor endPos: anInterval last.
	aModel add: anchor.
	anEntity sourceAnchor: anchor
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> addExampleClassNamed: aName in: aPackage to: aModel [
	"Answer a new class of aModel in aPackage, without anchor."

	| class |
	class := FamixJavaClass new.
	class name: aName.
	class parentPackage: aPackage.
	aModel add: class.
	^ class
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> addExampleMethodNamed: aName in: aClass to: aModel [
	"Answer a new method of aClass added to aModel, without anchor."

	| method |
	method := FamixJavaMethod new.
	method name: aName.
	method parentType: aClass.
	aModel add: method.
	^ method
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> addExampleMissingClassNamed: aName in: aPackage to: aModel [
	"Add a class anchored on src/b/Delta.java, a file referenced by an anchor but not written on the disk (unreadable file)."

	self
		addExampleAnchorTo:
		(self addExampleClassNamed: aName in: aPackage to: aModel)
		file: 'src/b/Delta.java'
		interval: (1 to: 120)
		in: aModel
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> alphaExampleText [
	"Fully covered by the anchor of the class Alpha."

	^ String streamContents: [ :s |
			  s
				  nextPutAll: 'public class Alpha {';
				  lf;
				  nextPutAll: '    private int value;';
				  lf;
				  lf;
				  nextPutAll: '    public int next() {';
				  lf;
				  nextPutAll: '        return value + 1;';
				  lf;
				  nextPutAll: '    }';
				  lf;
				  nextPutAll: '}';
				  lf ]
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> anchorExampleClass: aClass of: aFileAssociation classEnd: anEndMarker methods: someMethods in: aModel [
	"Anchor aClass on its file (key: relative name, value: text) from its declaration to anEndMarker (nil: end of the text), and create its methods (associations name -> first text of the method, ending at the first closing brace indented by four spaces)."

	| text |
	text := aFileAssociation value.
	self
		addExampleAnchorTo: aClass
		file: aFileAssociation key
		interval: (self
				 exampleIntervalIn: text
				 from: 'public class ' , aClass name
				 to: anEndMarker)
		in: aModel.
	someMethods do: [ :each |
			| method |
			method := self
				          addExampleMethodNamed: each key
				          in: aClass
				          to: aModel.
			self
				addExampleAnchorTo: method
				file: aFileAssociation key
				interval:
				(self exampleIntervalIn: text from: each value to: '    }')
				in: aModel ]
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> betaExampleText [
	"Partially covered: the package and import lines and the method unused() are outside every anchor."

	^ String streamContents: [ :s |
			  s
				  nextPutAll: 'package demo.a;';
				  lf;
				  lf;
				  nextPutAll: 'import java.util.List;';
				  lf;
				  lf;
				  nextPutAll: 'public class Beta {';
				  lf;
				  nextPutAll: '    public int used() {';
				  lf;
				  nextPutAll: '        return 1;';
				  lf;
				  nextPutAll: '    }';
				  lf;
				  lf;
				  nextPutAll: '    public int unused() {';
				  lf;
				  nextPutAll: '        return 2;';
				  lf;
				  nextPutAll: '    }';
				  lf;
				  nextPutAll: '}';
				  lf ]
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> emptyCoverage [
	"Answer the coverage shown when there is no file to show (unreadable)."

	^ MMCFileCoverage fromReadResult: (MMCAnchorReadResult
			   fileReference: nil
			   text: ''
			   regions: #(  )
			   ignoredAnchors: #(  )
			   otherFileAnchorCount: 0)
]

{ #category : 'examples' }
MMCCoveragePresenter class >> example [
	"Open the fictive example (see #newExample) and answer the presenter."

	<example>
	^ self newExample
		  open;
		  yourself
]

{ #category : 'examples' }
MMCCoveragePresenter class >> exampleEntitiesFor: aText [
	"Answer an association list entity -> interval for the Account example (package bank, class Account, three methods, two attributes); the entities are linked together but not added to a model."

	| package span entity entities |
	span := [ :startToken :endToken |
		        | start |
		        start := aText findString: startToken.
		        start to:
		        (aText findString: endToken startingAt: start)
		        + endToken size - 1 ].
	package := FamixJavaPackage new
		           name: 'bank';
		           yourself.
	entity := FamixJavaClass new
		          name: 'Account';
		          parentPackage: package;
		          yourself.
	entities := OrderedCollection new.
	entities add: entity -> ('// Demo file, not covered' size + 2 to:
		 (aText findString: 'run(Account)') - 2).
	#( #( 'balance' 'int balance;' 'balance;' )
	   #( 'owner' 'String owner;' 'owner;' ) ) do: [ :each |
			entities add: (FamixJavaAttribute new
					 name: each first;
					 parentType: entity;
					 yourself) -> (span value: (each at: 2) value: (each at: 3)) ].
	#( #( 'deposit' 'void deposit' '  }' )
	   #( 'withdraw' 'void withdraw' '  }' )
	   #( 'getBalance' 'int getBalance' '}' ) ) do: [ :each |
			entities add: (FamixJavaMethod new
					 name: each first;
					 parentType: entity;
					 yourself) -> (span value: (each at: 2) value: (each at: 3)) ].
	^ entities
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> exampleFiles [
	"Answer the sources written on the disk by the multi-file example: associations relative name -> text. src/b/Delta.java is referenced by an anchor but deliberately not written (unreadable file)."

	^ {
		  ('src/a/Alpha.java' -> self alphaExampleText).
		  ('src/a/Beta.java' -> self betaExampleText).
		  ('src/b/Gamma.java' -> self gammaExampleText) }
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> exampleIntervalIn: aText from: aStartMarker to: anEndMarker [
	"Answer the interval (1 based, inclusive) of aText from the first occurrence of aStartMarker to the end of the first occurrence of anEndMarker after it, or to the end of aText when anEndMarker is nil."

	| start end |
	start := aText indexOfSubCollection: aStartMarker.
	end := anEndMarker ifNil: [ aText size ] ifNotNil: [
			       (aText indexOfSubCollection: anEndMarker startingAt: start)
			       + anEndMarker size - 1 ].
	^ start to: end
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> exampleModelIn: aFolder [
	"Answer a FamixJavaModel whose rootFolder is aFolder: the package demo (without anchor) holding the anchored classes Alpha (fully covered), Beta (partially covered, its method unused has no anchor), Gamma, Delta (file absent from the disk) and Orphan, a class without anchor."

	| aModel package files beta |
	aModel := FamixJavaModel new.
	aModel rootFolder: aFolder asFileReference.
	package := FamixJavaPackage new.
	package name: 'demo'.
	aModel add: package.
	files := self exampleFiles.
	self
		anchorExampleClass:
		(self addExampleClassNamed: 'Alpha' in: package to: aModel)
		of: files first
		classEnd: nil
		methods: { ('next' -> 'public int next()') }
		in: aModel.
	beta := self addExampleClassNamed: 'Beta' in: package to: aModel.
	self
		anchorExampleClass: beta
		of: (files at: 2)
		classEnd: '    }'
		methods: { ('used' -> 'public int used()') }
		in: aModel.
	self addExampleMethodNamed: 'unused' in: beta to: aModel.
	self
		anchorExampleClass:
		(self addExampleClassNamed: 'Gamma' in: package to: aModel)
		of: files last
		classEnd: nil
		methods: { ('run' -> 'public void run()') }
		in: aModel.
	self addExampleMissingClassNamed: 'Delta' in: package to: aModel.
	self addExampleClassNamed: 'Orphan' in: package to: aModel.
	^ aModel
]

{ #category : 'examples' }
MMCCoveragePresenter class >> exampleText [
	"Answer the pseudo-Java text of the example: an uncovered first line, a class Account and an uncovered last line."

	^ String streamContents: [ :stream |
			  #( '// Demo file, not covered' 'class Account {'
			     '  int balance;' '  String owner;' '' '  void deposit(int n) {'
			     '    balance = balance + n;' '  }' '' '  void withdraw(int n) {'
			     '    balance = balance - n;' '  }' '' '  int getBalance() { return balance; }'
			     '}' 'run(Account); // not covered' )
				  do: [ :line | stream nextPutAll: line ]
				  separatedBy: [ stream nextPut: Character lf ] ]
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> forInventoryOn: aModel file: aFileReferenceOrString [
	"Answer a not opened presenter with the file selector of aModel, on aFileReferenceOrString. When aModel is nil or its inventory does not hold the file, answer the single file presenter of forModel:file:."

	| file files |
	aModel ifNil: [ ^ self forModel: aModel file: aFileReferenceOrString ].
	files := MMCModelFiles on: aModel.
	file := [
		        (self resolveFile: aFileReferenceOrString in: aModel)
			        asFileReference canonicalize ]
		        on: Error
		        do: [ :error | error return: nil ].
	^ (file notNil and: [ files files includes: file ])
		  ifTrue: [ self newOnInventory: files of: aModel startingAt: file ]
		  ifFalse: [ self forModel: aModel file: aFileReferenceOrString ]
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> forModel: aModel [
	"Answer a not opened presenter with the file selector on the inventory of the source files of aModel (MMCModelFiles). It shows the first file in sorted order; only this file is computed."

	^ self
		  newOnInventory: (MMCModelFiles on: aModel)
		  of: aModel
		  startingAt: nil
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> forModel: aModel file: aFileReferenceOrString [
	"Answer a not opened presenter on the coverage of the file aFileReferenceOrString read through the anchors of aModel. A relative path (String) is first resolved against the rootFolder of aModel. The presenter keeps aModel for the tree."

	| reader |
	reader := MMCAnchorReader
		          model: aModel
		          matcher: (MMCCanonicalPathMatcher forFile:
				           (self resolveFile: aFileReferenceOrString in: aModel)).
	^ self
		  on: (MMCFileCoverage fromReadResult: reader read)
		  model: aModel
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> gammaExampleText [
	"Covered by the anchor of the class Gamma, except the package line."

	^ String streamContents: [ :s |
			  s
				  nextPutAll: 'package demo.b;';
				  lf;
				  lf;
				  nextPutAll: 'public class Gamma {';
				  lf;
				  nextPutAll: '    public void run() {';
				  lf;
				  nextPutAll: '        System.out.println("Gamma");';
				  lf;
				  nextPutAll: '    }';
				  lf;
				  nextPutAll: '}';
				  lf ]
]

{ #category : 'examples' }
MMCCoveragePresenter class >> multiFileExample [
	"Open the presenter of #newMultiFileExample (file by file navigation on several sources, see its comment for the temporary folder) and answer it."

	<example>
	^ self newMultiFileExample
		  open;
		  yourself
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> newApplication: anApplication model: aCoverage [
	"Standard Spec2 construction: the coverage is set before the widgets are initialized."

	^ self newApplication: anApplication model: aCoverage theme: nil
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> newApplication: anApplication model: aCoverage theme: aSymbol [
	"Answer a presenter on aCoverage with the forced theme aSymbol (nil: default behavior)."

	^ self basicNew
		  application: anApplication;
		  setModelBeforeInitialization: aCoverage;
		  setInitialTheme: aSymbol;
		  initialize;
		  yourself
]

{ #category : 'examples' }
MMCCoveragePresenter class >> newExample [
	"Answer a not opened presenter on a fictive Java model (package bank, class Account, three methods, two attributes) and a pseudo-Java text with two uncovered zones. No file is read."

	| text entries aModel regions |
	text := self exampleText.
	entries := self exampleEntitiesFor: text.
	aModel := FamixJavaModel new.
	aModel add: entries first key parentPackage.
	entries do: [ :each | aModel add: each key ].
	regions := entries collect: [ :each |       
				 MMCEntityRegion
				           entity: each key
				           anchor: nil
				           interval: each value
				           text:
				           (text copyFrom: each value first to: each value last) ].
	^ self
		  on: (MMCFileCoverage fromReadResult: (MMCAnchorReadResult
					    fileReference: 'Account.java' asFileReference
					    text: text
					    regions: regions
					    ignoredAnchors: #(  )
					    otherFileAnchorCount: 0))
		  model: aModel
]

{ #category : 'examples' }
MMCCoveragePresenter class >> newMultiFileExample [
	"Answer a not opened presenter with the inventory of the files (modelFiles) of a fictive FamixJavaModel: four anchored files src/a/Alpha.java (fully covered), src/a/Beta.java (partially covered), src/b/Gamma.java and src/b/Delta.java (referenced by an anchor but absent from the disk: unreadable, warning sign), classes and methods with indexed file anchors, the class Orphan and the package demo without anchor (warning icon in the whole model mode). The sources are written in a NEW temporary folder under FileLocator temp, named mmc-multifile-example-<UUID> and used as rootFolder of the model. It is not deleted (the files must stay readable while the window is open): remove it by hand when needed. Each call builds an independent presenter, model, inventory and folder."

	| folder aModel |
	folder := (FileLocator temp
	           / ('mmc-multifile-example-' , UUID new asString))
		          asFileReference.
	folder ensureCreateDirectory.
	self exampleFiles do: [ :each |
		self writeExampleFile: each in: folder ].
	aModel := self exampleModelIn: folder.
	^ self forInventoryOn: aModel file: self exampleFiles first key
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> newOnInventory: files of: aModel startingAt: aFileOrNil [
	"Answer a not opened presenter on the inventory files of aModel, showing aFileOrNil (a file of the inventory) or the first sorted file when nil."

	| file |
	file := aFileOrNil ifNil: [
		        files files
			        ifEmpty: [ nil ]
			        ifNotEmpty: [ :all | all first ] ].
	^ self basicNew
		  application: self currentApplication;
		  setMooseModelBeforeInitialization: aModel;
		  setFilesBeforeInitialization: files current: file;
		  setModelBeforeInitialization: (file
				   ifNil: [ self emptyCoverage ]
				   ifNotNil: [ files coverageFor: file ]);
		  setInitialTheme: nil;
		  initialize;
		  yourself
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> on: aCoverage [
	"Answer a not opened presenter on aCoverage. The theme is #dark until the window is built, then the one of the text background."

	^ self on: aCoverage theme: nil
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> on: aCoverage model: aMooseModelOrNil [
	"Answer a not opened presenter on aCoverage with the tree of aMooseModelOrNil (nil: empty tree)."

	^ self on: aCoverage model: aMooseModelOrNil theme: nil
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> on: aCoverage model: aMooseModelOrNil theme: aSymbol [
	"Answer a not opened presenter on aCoverage and aMooseModelOrNil with the forced theme aSymbol (#dark, #light or nil)."

	^ self basicNew
		  application: self currentApplication;
		  setMooseModelBeforeInitialization: aMooseModelOrNil;
		  setModelBeforeInitialization: aCoverage;
		  setInitialTheme: aSymbol;
		  initialize;
		  yourself
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> on: aCoverage theme: aSymbol [
	"Answer a not opened presenter on aCoverage with the forced theme aSymbol (#dark or #light), or the default behavior when nil."

	^ self
		  newApplication: self currentApplication
		  model: aCoverage
		  theme: aSymbol
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> openOn: aModel [
	"Open and answer a presenter with the file selector on aModel, on its first file in sorted order."

	^ (self forModel: aModel)
		  open;
		  yourself
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> openOn: aModel file: aFileReferenceOrString [
	"Open and answer a presenter on aFileReferenceOrString in aModel. With a model whose inventory holds the file, the presenter has the file selector and opens on this file; otherwise it is a single file presenter (see forModel:file:)."

	^ (self forInventoryOn: aModel file: aFileReferenceOrString)
		  open;
		  yourself
]

{ #category : 'instance creation' }
MMCCoveragePresenter class >> resolveFile: aFileReferenceOrString in: aModel [
	"Answer the file under the rootFolder of aModel when aFileReferenceOrString is a relative path of an existing file there, otherwise aFileReferenceOrString unchanged."

	| rootFolder candidate |
	(aFileReferenceOrString isString and: [
		 aFileReferenceOrString asFileReference isRelative ]) ifFalse: [
		^ aFileReferenceOrString ].
	rootFolder := aModel ifNotNil: [ :each | each rootFolder ].
	rootFolder ifNil: [ ^ aFileReferenceOrString ].
	candidate := rootFolder asFileReference resolve:
		             aFileReferenceOrString.
	^ candidate isFile
		  ifTrue: [ candidate ]
		  ifFalse: [ aFileReferenceOrString ]
]

{ #category : 'examples - private' }
MMCCoveragePresenter class >> writeExampleFile: anAssociation in: aFolder [
	"Write the text (value) in the file of relative name (key) under aFolder, creating the sub folders."

	| ref |
	ref := aFolder resolve: anAssociation key.
	ref parent ensureCreateDirectory.
	ref ensureDelete.
	ref binaryWriteStreamDo: [ :stream |
		stream nextPutAll: anAssociation value utf8Encoded ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> alignFileTreeWidgetOn: aNode [
	"Make the row selected in the FastTable of the file tree the row of aNode (see #alignTreeWidgetOn:). Does nothing without widget or when aNode has no row."

	| table source row |
	aNode ifNil: [ ^ self ].
	fileListPresenter hasAdapter ifFalse: [ ^ self ].
	table := fileListPresenter adapter widget.
	source := table dataSource.
	row := (1 to: source numberOfRows)
		       detect: [ :each | (source elementAt: each) data == aNode ]
		       ifNone: [ ^ self ].
	table selectedIndex = row ifFalse: [ table selectIndex: row ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> alignTreeWidgetOn: anEntity [
	"Make the row selected in the FastTable widget the row of anEntity. After a file switch triggered by a real click, FastTable reapplies its OLD row index on the rebuilt tree, so the visible selection (and the Spec selection that follows it) is another entity. Does nothing without widget or when anEntity has no row."

	| table source row |
	anEntity ifNil: [ ^ self ].
	treePresenter hasAdapter ifFalse: [ ^ self ].
	table := treePresenter adapter widget.
	source := table dataSource.
	row := (1 to: source numberOfRows)
		       detect: [ :each | (source elementAt: each) data == anEntity ]
		       ifNone: [ ^ self ].
	table selectedIndex = row ifFalse: [ table selectIndex: row ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> anchorFileOf: anEntity [
	"Answer the canonical file of the file anchor of anEntity (resolved against the rootFolder of the model), nil when it has no file anchor or no file name."

	| anchor |
	anchor := anEntity sourceAnchor.
	(anchor notNil and: [ anchor isFileAnchor ]) ifFalse: [ ^ nil ].
	anchor fileName ifNil: [ ^ nil ].
	^ [ anchor fileReference canonicalize ]
		  on: Error
		  do: [ :e | e return: nil ]
]

{ #category : 'color scheme' }
MMCCoveragePresenter >> applyColorScheme: aColorScheme [
	"Apply the current scheme. When its hidden types differ from those of the file inventory, they are given to it and the current file is computed again (the other files are computed again when shown, their labels become '?'; the tree of the files keeps its scroll position); this also rebuilds the palette. Otherwise only the palette is rebuilt and the highlights refreshed. In both cases the layered view is invalidated (see #invalidateLayers): it is rebuilt at once when the Layers tab is shown (colors of the rectangles and of the legend, hidden types, tints, summary), else when the tab is selected. Safe without widgets (nothing to refresh), for a scheme which is not the current one, and when called again while applying."

	(isApplyingColorScheme == true or: [ aColorScheme ~~ colorScheme ])
		ifTrue: [ ^ self ].
	(fileCoverage isNil or: [ textPresenter isNil ]) ifTrue: [ ^ self ].
	isApplyingColorScheme := true.
	self invalidateLayers.
	[
		((modelFiles notNil and: [ currentFile notNil ]) and: [
			 aColorScheme hiddenTypeNames ~= modelFiles hiddenTypeNames ])
			ifTrue: [
					modelFiles hiddenTypeNames: aColorScheme hiddenTypeNames.
					self loadFile: currentFile keepingFileTree: true ]
			ifFalse: [
					self buildPalette.
					self refreshHighlights ] ] ensure: [
		isApplyingColorScheme := false ]
]

{ #category : 'updating' }
MMCCoveragePresenter >> applyDecorators [
	"Put the decorators on the text widget. Without a widget nothing is done: they are put when the widget is built (a deferred action would pile up on each refresh)."

	textPresenter hasAdapter ifFalse: [ ^ self ].
	decorators do: [ :each |
		textPresenter addTextSegmentDecoration: each ]
]

{ #category : 'updating' }
MMCCoveragePresenter >> applyTheme: aSymbol [
	"Use the theme aSymbol (#dark or #light): rebuild the palette and the decorations (and the layered view, see #invalidateLayers). Raise an Error mentioning the theme, and change nothing, when aSymbol is unknown."

	self validateTheme: aSymbol.
	themeIsForced := true.
	aSymbol = theme ifTrue: [ ^ self ].
	theme := aSymbol.
	self invalidateLayers.
	self buildPalette.
	self refreshHighlights
]

{ #category : 'colors' }
MMCCoveragePresenter >> buildColorsButton [
	"Create the Setting button (the action opens the window of the colors and of the visibility of the Famix types)."

	colorsButton := self newButton.
	colorsButton
		label: 'Setting';
		help:
			'Choose the color and the visibility of each Famix type that has source anchors';
		action: [ self openColorSettings ]
]

{ #category : 'updating' }
MMCCoveragePresenter >> buildDecorators [
	"One opaque decorator per segment of the plan. The plan interval is inclusive (1-based) but the end of a Rubric text segment is exclusive: the decorator interval is first to: last + 1 (a one-character segment would otherwise be empty). While an entity is selected in the tree, the segments not belonging to it get the translucent alpha dimmedAlpha (dimmed colors are memoized per color, by equality, for this build)."

	| dimmed |
	emphasizedEntity := self emphasizedEntityToApply.
	dimmed := Dictionary new.
	decorators := OrderedCollection new.
	plan segments do: [ :segment |
			| color |
			color := palette colorForSegment: segment.
			(emphasizedEntity notNil and: [
				 segment isUncovered or: [
					 segment region entity ~~ emphasizedEntity ] ]) ifTrue: [
					color := dimmed
						         at: color
						         ifAbsentPut: [ color alpha: self dimmedAlpha ] ].
			decorators add: (SpTextPresenterDecorator forHighlight
					 highlightColor: color;
					 interval: (segment interval first to: segment interval last + 1);
					 yourself) ]
]

{ #category : 'updating' }
MMCCoveragePresenter >> buildDerivedState [
	"Compute plan, palette, uncovered zones and decorators of the current coverage."

	plan := MMCHighlightPlan for: fileCoverage.
	uncoveredRegions := fileCoverage uncoveredRegions.
	self buildPalette.
	self buildDecorators
]

{ #category : 'initialization' }
MMCCoveragePresenter >> buildFileWidgets [
	"Create the file selector widgets (filter, file tree, buttons, global summary) and the root folder button. Without inventory they are disabled."

	isUpdatingFileList := false.
	fileFilterPresenter := self newTextInput.
	fileFilterPresenter placeholder: 'Filter files'.
	fileListPresenter := self instantiate: SpTreeTablePresenter.
	fileListPresenter
		addColumn: (SpStringTableColumn new
				 title: 'File';
				 evaluated: [ :each | self fileNodeLabelFor: each ];
				 yourself);
		children: [ :each | each children ].
	fileListPresenter hideColumnHeaders.
	previousFileButton := self newButton.
	previousFileButton
		label: 'Previous';
		help: 'Previous file';
		action: [ self previousFile ].
	nextFileButton := self newButton.
	nextFileButton
		label: 'Next';
		help: 'Next file';
		action: [ self nextFile ].
	nextUncoveredFileButton := self newButton.
	nextUncoveredFileButton
		label: 'Next uncovered';
		help: 'Next file with uncovered zones';
		action: [ self nextUncoveredFile ].
	computeAllButton := self newButton.
	computeAllButton
		label: 'Compute all';
		help: 'Compute the coverage of every file';
		action: [ self computeAllFiles ].
	filesSummaryPresenter := self newLabel.
	self buildRootFolderButton.
	self buildColorsButton.
	self refreshFileWidgets
]

{ #category : 'tree' }
MMCCoveragePresenter >> buildNavigator [
	"Build the navigator on the current model and coverage, with the hidden types of the file inventory (none without inventory) and the current filter."

	navigator := MMCModelNavigator on: model coverage: fileCoverage.
	navigator hiddenTypeNames:
		(modelFiles
			 ifNil: [ #(  ) ]
			 ifNotNil: [ modelFiles hiddenTypeNames ]).
	navigator filter: treeFilter
]

{ #category : 'layers' }
MMCCoveragePresenter >> buildNotebook [
	"The source panel is a notebook: the flat text (the same textPresenter) and the layers drawn on the source text (gutter of bars, depth tints and summary table). The pages are built when first selected."

	layersPresenter := self instantiate: MMCLayersPresenter.
	layersPresenter onSelect: [ :entity | self layerClicked: entity ].
	layersPresenter onOpenInBrowser: [ self openLayersInBrowser ].
	layersPresenter openEnabled: self canExportLayers.
	notebookPresenter := self newNotebook.
	notebookPresenter addPageTitle: 'Flat' provider: [ textPresenter ].
	notebookPresenter
		addPageTitle: 'Layers'
		provider: [ layersPresenter ].
	notebookPresenter selectPageIndex: 1
]

{ #category : 'updating' }
MMCCoveragePresenter >> buildPalette [
	"Build the palette on the types of the whole model (stable colors from a file to another) when an inventory exists, united with those of the current file for safety; else on the types of the current file. The color scheme is injected."

	| names |
	names := fileCoverage typeNames.
	modelFiles ifNotNil: [ names := modelFiles typeNames , names ].
	palette := MMCColorPalette forTypeNames: names theme: theme.
	palette colorScheme: self colorScheme
]

{ #category : 'root folder' }
MMCCoveragePresenter >> buildRootFolderButton [
	"Create the Set root folder button (the label ends with an ellipsis: the action opens a dialog)."

	setRootFolderButton := self newButton.
	setRootFolderButton
		label: 'Set root folder' , (String with: (Character value: 16r2026));
		action: [ self chooseRootFolder ]
]

{ #category : 'initialization' }
MMCCoveragePresenter >> buildTreePresenter [
	"Create the tree table of the Moose model (the roots are set by #refreshTree), its check box and its status label. Two columns: the text (label and color) then the warning icon, at the right of the name, of the entities without SourceAnchor. The context menu is a block: a fresh menu is built at each popup."

	treePresenter := self instantiate: SpTreeTablePresenter.
	treePresenter
		addColumn: (SpStringTableColumn new
				 title: 'Entity';
				 evaluated: [ :each | self treeLabelFor: each ];
				 displayColor: [ :each | self treeColorFor: each ];
				 yourself);
		addColumn: (SpImageTableColumn new
				 title: '';
				 evaluated: [ :each | self warningIconFor: each ];
				 width: 20;
				 yourself);
		children: [ :each | navigator childrenOf: each ];
		contextMenu: [ self treeContextMenu ].
	treePresenter hideColumnHeaders.
	wholeModelTogglePresenter := self newCheckBox.
	wholeModelTogglePresenter label: 'Whole model'.
	treeStatusPresenter := self newLabel.
	treeStatusText := ''
]

{ #category : 'layers' }
MMCCoveragePresenter >> canExportLayers [
	"Answer whether there is a readable file whose layered view can be exported."

	^ fileCoverage notNil and: [ fileCoverage isReadable ]
]

{ #category : 'root folder' }
MMCCoveragePresenter >> chooseRootFolder [
	"Ask the user (rootFolderChooser, evaluated once) for the root folder of the model and set it; do nothing when cancelled."

	self rootFolderChooser value ifNotNil: [ :folder |
		self setRootFolder: folder ]
]

{ #category : 'updating' }
MMCCoveragePresenter >> clearDecorators [
	"Remove the decorations from the text widget and forget the decorators. Must be done before changing the text (quadratic and very slow otherwise)."

	textPresenter hasAdapter ifTrue: [
		textPresenter removeAllTextSegmentDecorations ].
	decorators := OrderedCollection new
]

{ #category : 'color scheme' }
MMCCoveragePresenter >> colorScheme [
	"Answer the color scheme used by the palette: the one given with colorScheme:, else the scheme of the Moose model in MMCColorSchemeRegistry, else (without model) an empty scheme of the presenter. Created and subscribed on first use."

	colorScheme ifNil: [
			colorScheme := model
				               ifNil: [ MMCColorScheme new ]
				               ifNotNil: [ MMCColorSchemeRegistry for: model ].
			self subscribeToColorScheme ].
	^ colorScheme
]

{ #category : 'color scheme' }
MMCCoveragePresenter >> colorScheme: aColorScheme [
	"Use aColorScheme (nil to go back to the default scheme of the model), rebuild the palette and refresh the highlights when the widgets exist."

	self unsubscribeFromColorScheme.
	colorScheme := aColorScheme.
	isColorSchemeExplicit := aColorScheme notNil.
	colorScheme ifNotNil: [ self subscribeToColorScheme ].
	(fileCoverage notNil and: [ palette notNil ]) ifTrue: [
		self applyColorScheme: self colorScheme ]
]

{ #category : 'colors' }
MMCCoveragePresenter >> colorSettingsClosed: aWindow [
	"Forget the color settings window, which has just been closed (ignore a window that is not the current one)."

	colorSettingsWindow == aWindow ifTrue: [ colorSettingsWindow := nil ]
]

{ #category : 'colors' }
MMCCoveragePresenter >> colorSettingsOpener [
	"Answer the block, with the presenter as argument, that opens the color settings window and answers its SpWindowPresenter (or nil). The default opens an MMCColorSettingsPresenter, non modal. Replaced in tests: never open a real window from them."

	^ colorSettingsOpener ifNil: [
		  colorSettingsOpener := self defaultColorSettingsOpener ]
]

{ #category : 'colors' }
MMCCoveragePresenter >> colorSettingsOpener: aBlock [

	colorSettingsOpener := aBlock
]

{ #category : 'colors' }
MMCCoveragePresenter >> colorSettingsWindow [
	"Answer the open color settings window, nil when there is none."

	^ colorSettingsWindow
]

{ #category : 'colors' }
MMCCoveragePresenter >> colorsButton [

	^ colorsButton
]

{ #category : 'file list' }
MMCCoveragePresenter >> compactFolders [
	"Whether the chains of folders with a single folder child are merged in the file tree (compact folders, as in VSCode)."

	^ true
]

{ #category : 'files' }
MMCCoveragePresenter >> computeAllButton [

	^ computeAllButton
]

{ #category : 'files' }
MMCCoveragePresenter >> computeAllFiles [
	"Compute the coverage of every file of the inventory (those already computed are kept) and refresh the labels and the global summary. The current file does not change, nor the scroll position of the file tree."

	modelFiles ifNil: [ ^ self ].
	modelFiles computeAll.
	self refreshFileLabels
]

{ #category : 'initialization' }
MMCCoveragePresenter >> connectPresenters [
	"Wire the events: the decorations when the text widget is built, the cursor when the window is displayed, the tree selection (once), the table selection, the whole model check box, the file tree and the file filter."

	textPresenter whenBuiltDo: [ self textWidgetBuilt ].
	notebookPresenter whenSelectedPageChangedDo: [ :page | self refreshLayers ].
	self whenDisplayDo: [
		self subscribeToCursor.
		self expandFileTree ].
	treePresenter whenSelectionChangedDo: [ :selection |
		self treeSelectionChangedTo: selection selectedItem ].
	uncoveredListPresenter whenSelectionChangedDo: [ :selection |
		self selectUncoveredRegion: selection selectedItem ].
	wholeModelTogglePresenter whenChangedDo: [ :state |
		self toggleChanged: state ].
	fileListPresenter whenSelectionChangedDo: [ :selection |
			self fileListSelectionChangedTo:
				(selection selectedItem ifNotNil: [ :node | node file ]) ].
	fileFilterPresenter whenTextChangedDo: [ :text |
		self fileFilterChanged ]
]

{ #category : 'text menu' }
MMCCoveragePresenter >> copyTextSelection [
	"Copy the selection of the text widget to the clipboard; nothing without widget."

	textPresenter hasAdapter ifFalse: [ ^ self ].
	textPresenter adapter widget textArea editor copySelection
]

{ #category : 'files' }
MMCCoveragePresenter >> coverage: aCoverage hasRegionOf: anEntity [

	^ aCoverage regions anySatisfy: [ :each | each entity == anEntity ]
]

{ #category : 'files' }
MMCCoveragePresenter >> currentFile [
	"Answer the file shown (canonical FileReference of the inventory), nil without inventory."

	^ currentFile
]

{ #category : 'files' }
MMCCoveragePresenter >> currentFileIndex [
	"Answer the rank of the current file among all the files, 0 without inventory."

	^ modelFiles
		  ifNil: [ 0 ]
		  ifNotNil: [ modelFiles files indexOf: currentFile ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> currentLayersKey [
	"What the layered view shows is computed from: the coverage of the file and the palette (compared by identity: they are rebuilt, never modified), and the settings that change the regions or the colors: the hidden types and the color overrides of the scheme, the theme and the height of the fonts (lines of the text, so rectangles). An Array: the layered view is rebuilt when it differs from layersKey."

	^ {
		  fileCoverage.
		  palette.
		  self colorScheme hiddenTypeNames.
		  self colorScheme overrides copy.
		  theme.
		  MMCFontMetrics fontHeight }
]

{ #category : 'actions' }
MMCCoveragePresenter >> cursorPositionIn: aTextArea [
	"Answer the position of the cursor: the start of the selection (pointIndex is the caret, or the last selected index + 1), at most the size of the text."

	| editor |
	editor := aTextArea editor.
	^ ((editor markIndex min: editor pointIndex) min: fileCoverage size)
		  max: 1
]

{ #category : 'accessing' }
MMCCoveragePresenter >> decorators [
	"Answer a copy of the text decorators of the plan segments (one per segment, in order)."

	^ decorators copy
]

{ #category : 'colors' }
MMCCoveragePresenter >> defaultColorSettingsOpener [

	^ [ :aPresenter | MMCColorSettingsPresenter openOn: aPresenter ]
]

{ #category : 'initialization' }
MMCCoveragePresenter >> defaultLayout [
	"Summary on top (height computed from the real fonts, the title strip and the border of its frame, see summaryLineCount); below, three columns separated by two movable dividers (nested paned layouts, whose structure is unchanged): the left column (file selector above the tree of the model), the highlighted text, and the uncovered zones above the details. Each panel is wrapped in a discreet titled frame (see panelTitles). The sliders give about 0.27 / 0.47 / 0.26 of the width (at initialExtent the tree table is about 320 px wide: a label of 39 characters fits)."

	^ SpBoxLayout newTopToBottom
		  add: (self titled: 'Summary' around: summaryDisplayPresenter)
		  height:
			  (MMCFontMetrics frameHeightForLines: self summaryLineCount);
		  add: (SpPanedLayout newLeftToRight
				   positionOfSlider: 0.27;
				   first: self treeColumnLayout;
				   second: (SpPanedLayout newLeftToRight
						    positionOfSlider: 0.64;
						    first: (self titled: 'Source text' around: notebookPresenter);
						    second: (SpBoxLayout newTopToBottom
								     add:
									     (self
										      titled: 'Uncovered zones'
										      around: uncoveredListPresenter);
								     add: (self titled: 'Details' around: detailsPresenter);
								     yourself);
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'root folder' }
MMCCoveragePresenter >> defaultRootFolderChooser [
	"The dialog of MiSetRootFolderCommand: choose a directory, nil when cancelled."

	^ [
		  | dialog |
		  dialog := StOpenDirectoryPresenter new
			            title: 'Choose the root folder for the sources of '
				            ,
					            (model
						             ifNil: [ '' ]
						             ifNotNil: [ :aModel | aModel name asString ]);
			            openModal;
			            yourself.
		  dialog cancelled
			  ifTrue: [ nil ]
			  ifFalse: [ dialog selectedEntry ] ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> deferFileTreeRealignment [
	"The roots of the file tree are rebuilt during a click on it, and FastTable then reapplies its old row index. Realign the selection on the current file when the event is over (see #deferTreeRealignmentOn:)."

	fileListPresenter hasAdapter ifFalse: [ ^ self ].
	self application defer: [
		self isSynchronizing ifFalse: [ self realignFileTreeSelection ] ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> deferTreeRealignmentOn: anEntity [
	"A real click selects the row, our callback rebuilds the tree, and FastTable then reapplies its old row index. Realign the selection when the event is over, as a deferred UI message of the application (next Morphic cycle, no delay)."

	anEntity ifNil: [ ^ self ].
	treePresenter hasAdapter ifFalse: [ ^ self ].
	self application defer: [
		self isSynchronizing ifFalse: [
			self realignTreeSelectionOn: anEntity ] ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> detailsPresenter [

	^ detailsPresenter
]

{ #category : 'details' }
MMCCoveragePresenter >> detailsTextAt: aPosition [
	"Answer the details of the character at aPosition (1-based), or '' outside the text or without readable file. Lines: 'Position P (line L)', then one line per region containing the position, outermost first, '<indent><Type> <name>' with 2 spaces of indent per nesting depth (0-based) and the mooseName of the entity ('<unnamed>' when empty or absent). Without region: 'Uncovered zone A-B' in an uncovered zone, otherwise 'Not covered (blank)'."

	| regions |
	(fileCoverage isReadable and: [
			 aPosition isInteger and: [
				 aPosition between: 1 and: fileCoverage size ] ]) ifFalse: [ ^ '' ].
	regions := fileCoverage regionsAt: aPosition.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Position ';
				  print: aPosition;
				  nextPutAll: ' (line ';
				  print: (fileCoverage lineOf: aPosition);
				  nextPut: $).
			  regions
				  ifEmpty: [
						  stream cr.
						  self putUncoveredDetailsAt: aPosition on: stream ]
				  ifNotEmpty: [
						  regions do: [ :region |
								  stream cr.
								  self putLineOf: region on: stream ] ] ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> detailsTextFor: anEntityOrNil [
	"Answer the label of anEntityOrNil then one line per region in this file, or '' for nil."

	anEntityOrNil ifNil: [ ^ '' ].
	^ String streamContents: [ :stream |
			  | regions |
			  stream nextPutAll: (self treeLabelFor: anEntityOrNil).
			  regions := navigator regionsOf: anEntityOrNil.
			  regions ifEmpty: [
					  stream
						  cr;
						  nextPutAll: '  (no region in this file)' ].
			  regions do: [ :region |
					  stream cr.
					  self putRegionLineOf: region on: stream ] ]
]

{ #category : 'updating' }
MMCCoveragePresenter >> detectedThemeFor: aBackgroundColor [
	"Answer #dark or #light for aBackgroundColor (see MMCColorPalette class>>themeForBackground:). When it is nil or transparent (alpha = 0), use the background of the current Pharo theme; if that is not usable either, keep the current theme (#dark by default)."

	| color |
	color := aBackgroundColor.
	(color isNil or: [ color alpha = 0 ]) ifTrue: [
			color := [ Smalltalk ui theme backgroundColor ]
				         on: Error
				         do: [ nil ] ].
	(color isNil or: [ color alpha = 0 ]) ifTrue: [
		^ theme ifNil: [ #dark ] ].
	^ MMCColorPalette themeForBackground: color
]

{ #category : 'updating' }
MMCCoveragePresenter >> dimmedAlpha [
	"Alpha given to the highlights of the entities other than the selected one while an entity is selected (the selected one keeps the alpha of its color). Lower is more transparent. Change it here."

	^ 0.25
]

{ #category : 'updating' }
MMCCoveragePresenter >> emphasizedEntityToApply [
	"Answer the entity to put forward in the text: the selected one of the tree when it has at least one segment in the plan of the current file, else nil (nothing is dimmed)."

	| selected |
	treePresenter ifNil: [ ^ nil ].
	selected := self selectedEntityInTree.
	selected ifNil: [ ^ nil ].
	^ (plan segments anySatisfy: [ :segment |
		   segment isUncovered not and: [ segment region entity == selected ] ])
		  ifTrue: [ selected ]
		  ifFalse: [ nil ]
]

{ #category : 'text menu' }
MMCCoveragePresenter >> entityAtTextPosition: aPosition [
	"Answer the entity of the innermost region at aPosition (1-based; same rule as a left click in the text, see textSelectionChangedTo:), or nil outside the text, outside any region, without readable file or without navigator."

	(fileCoverage notNil and: [
			 navigator notNil and: [
					 fileCoverage isReadable and: [
							 aPosition isInteger and: [
								 aPosition between: 1 and: fileCoverage size ] ] ] ])
		ifFalse: [ ^ nil ].
	^ navigator deepestEntityAt: aPosition
]

{ #category : 'root folder' }
MMCCoveragePresenter >> existingFolderFrom: anObject [
	"Answer the FileReference of anObject (file reference, locator or path String) when it is an existing directory, else nil."

	| reference |
	(anObject isString and: [ anObject isEmpty ]) ifTrue: [ ^ nil ].
	(anObject isString or: [ anObject isKindOf: AbstractFileReference ])
		ifFalse: [ ^ nil ].
	reference := [ anObject asFileReference ]
		             on: Error
		             do: [ :e | ^ nil ].
	^ ([ reference isDirectory ]
		   on: Error
		   do: [ :e | false ])
		  ifTrue: [ reference ]
		  ifFalse: [ nil ]
]

{ #category : 'files' }
MMCCoveragePresenter >> expandFileTree [
	"Unfold every folder of the file tree once it is displayed (the expansion is ignored without widget) and keep the current file selected. The selection is cleared during the expansion: FastTable updates the selection at each expanded item, which is superlinear with a selected leaf."

	fileListPresenter hasAdapter ifFalse: [ ^ self ].
	self synchronizingDo: [
			isUpdatingFileList := true.
			[
				fileListPresenter unselectAll.
				fileListPresenter expandAll ] ensure: [
				isUpdatingFileList := false ] ].
	self realignFileTreeSelection
]

{ #category : 'layers' }
MMCCoveragePresenter >> exportLayersHtml [
	"Export the layered view of the current file as a self-contained HTML file (in the temporary folder, see MMCLayerHtmlExporter) with the current palette, the model name and the layered summary text, and answer the FileReference. The HTML is the equivalent of the Layers tab: same colors (the tints, the heat colors and the type colors of this presenter), same summary rows, same dimmed alpha. Answer nil without readable file."

	| exporter |
	self canExportLayers ifFalse: [ ^ nil ].
	exporter := MMCLayerHtmlExporter
		            for: fileCoverage
		            palette: palette
		            fileName: self layersExportFileName
		            modelName: self modelName
		            metricsText: self layeredSummaryText.
	exporter
		summaryRows: self layeredSummaryRows;
		heatColorBlock: [ :depth | self heatColorForDepth: depth ];
		tintColorBlock: [ :tint | self layerTintColorFor: tint ];
		underlineColorBlock: [ :tint | self layerUnderlineColorFor: tint ];
		dimmedAlpha: self dimmedAlpha.
	^ exporter exportTo: exporter defaultFileReference
]

{ #category : 'accessing' }
MMCCoveragePresenter >> fileCoverage [

	^ fileCoverage
]

{ #category : 'files' }
MMCCoveragePresenter >> fileCoverageInfoFor: aFile [
	"Answer the coverage information of aFile: '?' until computed, 'P%' once computed, 'unreadable' with a warning sign when it cannot be read."

	(modelFiles isReadable: aFile) ifFalse: [
		^ (String with: (Character value: 16r26A0)) , ' unreadable' ].
	^ self percentageLabelOf: (modelFiles summaryFor: aFile)
]

{ #category : 'files' }
MMCCoveragePresenter >> fileFilterChanged [
	"The filter text changed: refresh the list, the current file does not change."

	isUpdatingFileList == true ifTrue: [ ^ self ].
	self refreshFileList
]

{ #category : 'files' }
MMCCoveragePresenter >> fileFilterPresenter [

	^ fileFilterPresenter
]

{ #category : 'files' }
MMCCoveragePresenter >> fileLabelFor: aFile [
	"Answer the full label of aFile: '<relative>  ?' until computed, '<relative>  P%' once computed, '<relative>  (warning sign) unreadable' when it cannot be read."

	^ (modelFiles relativeNameOf: aFile) , '  '
	  , (self fileCoverageInfoFor: aFile)
]

{ #category : 'files' }
MMCCoveragePresenter >> fileListPresenter [

	^ fileListPresenter
]

{ #category : 'files' }
MMCCoveragePresenter >> fileListSelectionChangedTo: aFileOrNil [
	"The user selected a file in the list: show it. Ignored while the list is refreshed or when nothing is selected."

	(isUpdatingFileList == true or: [ aFileOrNil isNil ]) ifTrue: [
		^ self ].
	self showFile: aFileOrNil
]

{ #category : 'files' }
MMCCoveragePresenter >> fileNodeLabelFor: aNode [
	"Answer the label of a node of the file tree: the folder name, or the file name followed by its coverage information (see #fileCoverageInfoFor:)."

	aNode isFolder ifTrue: [ ^ aNode name ].
	^ aNode name , '  ' , (self fileCoverageInfoFor: aNode file)
]

{ #category : 'files' }
MMCCoveragePresenter >> fileNodeOf: aFile [
	"Answer the leaf of the file tree for aFile, nil when it is not visible with the current filter."

	^ fileNodes ifNotNil: [ :nodes | nodes at: aFile ifAbsent: [ nil ] ]
]

{ #category : 'initialization' }
MMCCoveragePresenter >> fileSelectorLayout [
	"Filter (height scaled by the font), titled file list (height: 150 for the list plus the title strip, scaled by the font), two compact rows of buttons and the global summary."

	^ SpBoxLayout newTopToBottom
		  add: fileFilterPresenter height: (MMCFontMetrics scaled: 24);
		  add: (self titled: 'Files' around: fileListPresenter)
		  height: (MMCFontMetrics scaled: 172);
		  add: (SpBoxLayout newLeftToRight
				   add: previousFileButton;
				   add: nextFileButton;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   add: nextUncoveredFileButton;
				   add: computeAllButton;
				   yourself)
		  expand: false;
		  add: filesSummaryPresenter expand: false;
		  yourself
]

{ #category : 'files' }
MMCCoveragePresenter >> fileToSwitchFor: anEntityOrNil [
	"Answer the file to switch to when anEntityOrNil is selected in the tree: nil when there is no inventory, no entity, or when the entity has a region in the current file; otherwise the first file of filesOf: (other than the current one) where it has a region, nil if there is none."

	(modelFiles isNil or: [ anEntityOrNil isNil ]) ifTrue: [ ^ nil ].
	(navigator regionsOf: anEntityOrNil) ifNotEmpty: [ ^ nil ].
	^ (modelFiles filesOf: anEntityOrNil)
		  detect: [ :each |
				  each ~= currentFile and: [
						  self
							  coverage: (modelFiles coverageFor: each)
							  hasRegionOf: anEntityOrNil ] ]
		  ifNone: [ nil ]
]

{ #category : 'file list' }
MMCCoveragePresenter >> fileTreeRootsOf: aCollectionOfFiles [
	"Answer the roots of the file tree of aCollectionOfFiles, with compact folders when #compactFolders."

	| roots |
	roots := MMCFileTreeNode
		         rootsOf: aCollectionOfFiles
		         naming: [ :each | modelFiles relativeNameOf: each ].
	^ self compactFolders
		  ifTrue: [ MMCFileTreeNode compactedRoots: roots ]
		  ifFalse: [ roots ]
]

{ #category : 'files' }
MMCCoveragePresenter >> filesSummaryPresenter [

	^ filesSummaryPresenter
]

{ #category : 'initialization' }
MMCCoveragePresenter >> fillWidgets [
	"Show the current coverage in the widgets (the decorations are not touched). The summary is kept in the one-line label (summaryPresenter) and shown, wrapped at spaces, in summaryDisplayPresenter."

	| summary |
	textPresenter text: fileCoverage text.
	textPresenter selectionInterval: (1 to: 0).
	uncoveredListPresenter items: uncoveredRegions.
	summary := self summaryText.
	summaryPresenter label: summary.
	summaryDisplayPresenter text: summary.
	detailsPresenter text: ''
]

{ #category : 'details' }
MMCCoveragePresenter >> formatPercentage: aNumber [
	"Answer aNumber with one decimal, for example '74.3'."

	^ aNumber printShowingDecimalPlaces: 1
]

{ #category : 'files' }
MMCCoveragePresenter >> globalSummaryText [
	"Answer 'Files: N (middle dot) computed K/N (middle dot) covered P%' (covered ? when no character is measured), empty without inventory. An unreadable file computed counts for K with no character."

	| summary separator |
	modelFiles ifNil: [ ^ '' ].
	summary := modelFiles globalSummary.
	separator := ' ' , (String with: (Character value: 16rB7)) , ' '.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Files: ';
				  print: modelFiles fileCount;
				  nextPutAll: separator;
				  nextPutAll: 'computed ';
				  print: summary fileCount;
				  nextPut: $/;
				  print: modelFiles fileCount;
				  nextPutAll: separator;
				  nextPutAll: 'covered ';
				  nextPutAll: (summary coveredPercentage
						   ifNil: [ '?' ]
						   ifNotNil: [ :percentage |
							   (self formatPercentage: percentage) , '%' ]) ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> heatColorForDepth: aDepth [
	"From yellow (depth 1) to red (depth 6 and more)."

	^ Color h: 60 - ((aDepth - 1 min: 5) * 12) s: 0.85 v: 0.95
]

{ #category : 'tree' }
MMCCoveragePresenter >> hiddenTypeCount [
	"Answer the number of hidden types applied to the coverages (0 without file inventory)."

	^ modelFiles
		  ifNil: [ 0 ]
		  ifNotNil: [ modelFiles hiddenTypeNames size ]
]

{ #category : 'files' }
MMCCoveragePresenter >> indexFileNodes: aCollectionOfRoots [
	"Remember the leaf of every file of the tree."

	| pending |
	fileNodes := Dictionary new.
	pending := OrderedCollection withAll: aCollectionOfRoots.
	[ pending isEmpty ] whileFalse: [
			| node |
			node := pending removeLast.
			node isFile
				ifTrue: [ fileNodes at: node file put: node ]
				ifFalse: [ pending addAll: node children ] ]
]

{ #category : 'initialization' }
MMCCoveragePresenter >> initialExtent [
	"The base size 1300 @ 760 (700 + 60 for the summary frame, which now holds its text entirely, on up to two lines) grows with the font height, within the screen."

	^ MMCFontMetrics scaledExtent: 1300 @ 760
]

{ #category : 'initialization' }
MMCCoveragePresenter >> initializePresenters [
	"Build the widgets once and fill them with the coverage."

	theme ifNil: [ theme := #dark ].
	treeFilter := #covered.
	isUpdatingToggle := false.
	textPresenter := self newText.
	textPresenter beNotEditable.
	textPresenter contextMenu: [
		self textContextMenuAt: self mouseTextPosition ].
	uncoveredListPresenter := self instantiate: SpListPresenter.
	uncoveredListPresenter display: [ :region |
		self labelForUncoveredRegion: region ].
	detailsPresenter := self newText.
	detailsPresenter beNotEditable.
	summaryPresenter := self newLabel.
	summaryDisplayPresenter := self newText.
	summaryDisplayPresenter beNotEditable.
	summaryDisplayPresenter beWrapWord.
	decorators := OrderedCollection new.
	self buildTreePresenter.
	self buildNavigator.
	self refreshTree.
	self buildDerivedState.
	self fillWidgets.
	self buildFileWidgets.
	self buildNotebook
]

{ #category : 'initialization' }
MMCCoveragePresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter initialExtent: self initialExtent.
	colorScheme ifNotNil: [ self subscribeToColorScheme ].
	aWindowPresenter whenClosedDo: [ self unsubscribeFromColorScheme ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> inspectAction [
	"Answer the one-argument block evaluated with the entity to inspect (default: open the Pharo inspector)."

	^ inspectAction ifNil: [
		  inspectAction := [ :entity | entity inspect ] ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> inspectAction: aBlock [
	"Set the one-argument block evaluated by the Inspect menu item with the selected entity."

	inspectAction := aBlock
]

{ #category : 'tree' }
MMCCoveragePresenter >> inspectTreeEntity [
	"Inspect the entity selected in the tree with the inspect action; do nothing without selection. Selections and synchronization state are untouched."

	| entity |
	entity := self selectedEntityInTree.
	entity ifNil: [ ^ self ].
	self inspectAction value: entity
]

{ #category : 'layers' }
MMCCoveragePresenter >> invalidateLayers [
	"The settings (color scheme, theme, fonts) changed: the layered view must be rebuilt, at once when its tab is shown (see #refreshLayers), else when the tab is selected."

	layersKey := nil
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> isEchoOfTreeSelection: anInterval [
	"Answer true when anInterval is the interval of a region of the entity selected in the tree."

	| selected |
	selected := self selectedEntityInTree.
	selected ifNil: [ ^ false ].
	^ (navigator regionsOf: selected) anySatisfy: [ :region |
		  region interval = anInterval ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> isLayersKeyCurrent [
	"True when the layered view was built from the current coverage, palette and settings (see #currentLayersKey)."

	| current |
	layersKey ifNil: [ ^ false ].
	current := self currentLayersKey.
	^ layersKey size = current size and: [
			  layersKey first == current first and: [
					  layersKey second == current second and: [
							  (3 to: current size) allSatisfy: [ :index |
								  (layersKey at: index) = (current at: index) ] ] ] ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> isLayersTabSelected [

	^ notebookPresenter notNil and: [
		  notebookPresenter selectedPageIndex = 2 ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> isSynchronizing [
	"Answer true while a programmatic synchronisation tree <-> text is running."

	^ isSynchronizing == true
]

{ #category : 'details' }
MMCCoveragePresenter >> labelForUncoveredRegion: aRegion [
	"Answer 'Line L - N chars - preview' or 'Lines A-B - N chars - preview'. The preview is the text of the region with line ends replaced by spaces, cut after 60 characters and ended with an ellipsis."

	| lines preview |
	lines := aRegion startLine = aRegion endLine
		         ifTrue: [ 'Line ' , aRegion startLine printString ]
		         ifFalse: [
				         'Lines ' , aRegion startLine printString , '-'
				         , aRegion endLine printString ].
	preview := (aRegion interval first to:
	            (aRegion interval last min: aRegion interval first + 60))
		           collect: [ :i | fileCoverage text at: i ].
	preview := String withAll: preview.
	preview := preview collect: [ :each |
			           (each = Character cr or: [ each = Character lf ])
				           ifTrue: [ Character space ]
				           ifFalse: [ each ] ].
	preview size > 60 ifTrue: [ preview := (preview first: 60) , '…' ].
	^ lines , ' - ' , aRegion size printString , ' chars - ' , preview
]

{ #category : 'layers' }
MMCCoveragePresenter >> layerClicked: anEntity [
	"A region of the layered view was clicked: select its entity in the tree like the other synchronisation paths, and apply its emphasis."

	self synchronizingDo: [
			self selectEntityInTree: anEntity.
			detailsPresenter text: (self detailsTextFor: anEntity) ].
	self refreshEmphasis
]

{ #category : 'layers' }
MMCCoveragePresenter >> layerEmphasisIntervalsOf: anEntity [
	"The inclusive character intervals of the regions of anEntity in the current layers, sorted."

	| geometry |
	geometry := layersPresenter geometry.
	(geometry isNil or: [ anEntity isNil ]) ifTrue: [ ^ #(  ) ].
	^ ((geometry rectanglesOf: anEntity) collect: [ :each |
		   each interval ]) asSortedCollection: [ :a :b |
		  a first <= b first ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> layerTintColorFor: aTint [
	"The translucent background color of a run of the source text in the Layers tab: the color of the palette of its depth (yellow to red), more saturated when a leaf region covers it; the uncovered color for the depth 0. The alpha keeps the text readable."

	aTint depth = 0 ifTrue: [ ^ palette uncoveredColor alpha: 0.35 ].
	^ (self heatColorForDepth: aTint depth) alpha: (aTint isFine
			   ifTrue: [ 0.6 ]
			   ifFalse: [ 0.35 ])
]

{ #category : 'layers' }
MMCCoveragePresenter >> layerTypeNameOf: anEntity [

	^ anEntity ifNotNil: [ MMCTypeName ofClass: anEntity class ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> layerUnderlineColorFor: aTint [
	"The solid underline of the characters covered by a leaf region: the text color of the palette."

	^ palette textColor alpha: 0.75
]

{ #category : 'layers' }
MMCCoveragePresenter >> layeredSummaryRows [
	"Answer the rows of the summary table of the Layers tab (see MMCLayerSummaryFormatter class>>rowFor:scope:files:): the one of the model ('Layered coverage', with the files computed on the total and complete|uncomplete; none without inventory) then the one of the current file ('Current file', when it is readable). The figures are the ones of layeredSummaryText. Nothing is computed here."

	| rows |
	rows := OrderedCollection new.
	modelFiles ifNotNil: [
			| summary |
			summary := modelFiles layerSummary.
			rows add: (MMCLayerSummaryFormatter
					 rowFor: summary
					 scope: 'Layered coverage'
					 files: (MMCLayerSummaryFormatter
							  filesTextFor: summary
							  fileTotal: modelFiles fileCount
							  isComplete: modelFiles isComplete)) ].
	(fileCoverage notNil and: [ fileCoverage isReadable ]) ifTrue: [
			rows add: (MMCLayerSummaryFormatter
					 rowFor: fileCoverage layerProfile
					 scope: 'Current file'
					 files: '') ].
	^ rows asArray
]

{ #category : 'details' }
MMCCoveragePresenter >> layeredSummaryText [
	"Answer the layered coverage text: the line of the model ('Layered coverage: ... (K/N files, complete|uncomplete)', only without inventory omitted) then, on a second line, the one of the current file ('Current file: ...') when it is readable. Aggregated over the files already computed (nothing is computed here). Empty when there is neither inventory nor readable file."

	| lines |
	lines := OrderedCollection new.
	modelFiles ifNotNil: [
			lines add: (MMCLayerSummaryFormatter
					 modelTextFor: modelFiles layerSummary
					 fileTotal: modelFiles fileCount
					 isComplete: modelFiles isComplete) ].
	(fileCoverage notNil and: [ fileCoverage isReadable ]) ifTrue: [
			lines add:
				(MMCLayerSummaryFormatter fileTextFor: fileCoverage layerProfile) ].
	^ String streamContents: [ :stream |
			  lines
				  do: [ :each | stream nextPutAll: each ]
				  separatedBy: [ stream lf ] ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> layersExportFileName [
	"Answer the name of the file shown (its path relative to the root folder when known), 'coverage' when no file is shown."

	currentFile ifNotNil: [ ^ currentFile basename ].
	^ (fileCoverage notNil and: [ fileCoverage fileReference notNil ])
		  ifTrue: [ fileCoverage fileReference basename ]
		  ifFalse: [ 'coverage' ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> layersPresenter [

	^ layersPresenter
]

{ #category : 'root folder' }
MMCCoveragePresenter >> loadFile: aFile [
	"Show the coverage of aFile, a file of the inventory, even when it is the current file (used after a change of the inventory, so the file tree is rebuilt). The tree selection is kept when its entity is still visible, and so is its emphasis."

	self loadFile: aFile keepingFileTree: false
]

{ #category : 'root folder' }
MMCCoveragePresenter >> loadFile: aFile keepingFileTree: aBoolean [
	"Show the coverage of aFile. The tree selection is kept when its entity is still visible, and so is its emphasis. With aBoolean true and aFile in the file tree, the tree is not rebuilt (only the labels are refreshed, see #refreshFileLabels) so that its scroll position is kept; otherwise it is rebuilt."

	| selected |
	selected := self selectedEntityInTree.
	currentFile := aFile.
	self updateFileCoverage: (modelFiles coverageFor: aFile).
	self synchronizingDo: [ self selectEntityInTree: selected ].
	self refreshEmphasis.
	(aBoolean and: [ (self fileNodeOf: aFile) notNil ])
		ifTrue: [ self refreshFileLabels ]
		ifFalse: [ self refreshFileWidgets ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> model [
	"Answer the Moose model shown in the tree, or nil."

	^ model
]

{ #category : 'files' }
MMCCoveragePresenter >> modelFiles [
	"Answer the inventory of the source files of the model (MMCModelFiles), nil for a presenter without file selector."

	^ modelFiles
]

{ #category : 'colors' }
MMCCoveragePresenter >> modelName [
	"Answer the name of the Moose model, nil without model."

	^ model ifNotNil: [ :aModel | aModel name asString ]
]

{ #category : 'text menu' }
MMCCoveragePresenter >> mouseTextPosition [
	"Answer the text position under the mouse (nil when none, see textPositionAtGlobalPoint:). Rubric builds the context menu on the mouse down of the right click, so the hand is still on the clicked point."

	textPresenter hasAdapter ifFalse: [ ^ nil ].
	^ self textPositionAtGlobalPoint:
		  textPresenter adapter widget textArea currentHand position
]

{ #category : 'details' }
MMCCoveragePresenter >> nameOfEntity: anEntity [
	"Answer the mooseName of anEntity as a String, '<unnamed>' when it is empty or when anEntity is not a Moose entity (Object answers a name for any object)."

	| name |
	anEntity isMooseEntity ifFalse: [ ^ '<unnamed>' ].
	name := anEntity mooseName asString.
	^ name ifEmpty: [ '<unnamed>' ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> nativeOpenCommandFor: aFileReference platform: aPlatformName [
	"Answer, WITHOUT running it, the shell command opening aFileReference with its default application: macOS open <path>, other platforms xdg-open <path>, Windows cmd /c start with an empty title then <path>. Answer nil when the path cannot be quoted safely. The path is always quoted by shellQuoted: or windowsQuoted:."

	| path quoted |
	path := aFileReference fullName.
	aPlatformName == #windows ifTrue: [
			quoted := self windowsQuoted: path.
			^ quoted ifNotNil: [ 'cmd /c start "" ' , quoted ] ].
	aPlatformName == #macOS ifTrue: [
		^ 'open ' , (self shellQuoted: path) ].
	^ 'xdg-open ' , (self shellQuoted: path)
]

{ #category : 'tree' }
MMCCoveragePresenter >> nativePlatformName [
	"Answer #macOS, #windows or #other according to OSPlatform current."

	| platform |
	platform := OSPlatform current.
	platform isMacOS ifTrue: [ ^ #macOS ].
	platform isWindows ifTrue: [ ^ #windows ].
	^ #other
]

{ #category : 'tree' }
MMCCoveragePresenter >> nativeRevealCommandFor: aFileReference platform: aPlatformName [
	"Answer, WITHOUT running it, the shell command that reveals aFileReference in the file manager: macOS open -R <path>, Windows explorer /select,<path>; nil for the other platforms (they use openInOSFileBrowser, no command) and when the path cannot be quoted safely. aPlatformName is #macOS, #windows or #other (see nativePlatformName). The path is always quoted by shellQuoted: or windowsQuoted:, never interpolated as is."

	| path quoted |
	path := aFileReference fullName.
	aPlatformName == #macOS ifTrue: [
		^ 'open -R ' , (self shellQuoted: path) ].
	aPlatformName == #windows ifTrue: [
			quoted := self windowsQuoted: path.
			^ quoted ifNotNil: [ 'explorer /select,' , quoted ] ].
	^ nil
]

{ #category : 'accessing' }
MMCCoveragePresenter >> navigator [
	"Answer the navigator on the model and the coverage (never nil)."

	^ navigator
]

{ #category : 'files' }
MMCCoveragePresenter >> nextFile [
	"Show the next file of the complete sorted list (the filter is ignored, unreadable files included). Do nothing on the last file."

	| index |
	index := self currentFileIndex.
	(index > 0 and: [ index < modelFiles fileCount ]) ifTrue: [
		self showFile: (modelFiles files at: index + 1) ]
]

{ #category : 'files' }
MMCCoveragePresenter >> nextFileButton [

	^ nextFileButton
]

{ #category : 'files' }
MMCCoveragePresenter >> nextUncoveredFile [
	"Show the next file, after the current one and looping, that has an uncovered zone. Unreadable files are skipped, the others are computed on demand. Do nothing when there is none other than the current file."

	| file |
	file := self nextUncoveredFileCandidate.
	file ifNil: [ ^ self refreshFileWidgets ].
	self showFile: file
]

{ #category : 'files' }
MMCCoveragePresenter >> nextUncoveredFileButton [

	^ nextUncoveredFileButton
]

{ #category : 'files' }
MMCCoveragePresenter >> nextUncoveredFileCandidate [
	"Answer the first file other than the current one, in loop order after it, that is readable and has an uncovered zone; nil if none. Stops at the first candidate."

	| index count |
	index := self currentFileIndex.
	index = 0 ifTrue: [ ^ nil ].
	count := modelFiles fileCount.
	1 to: count - 1 do: [ :offset |
			| file |
			file := modelFiles files at: index + offset - 1 \\ count + 1.
			((modelFiles isReadable: file) and: [
				 (modelFiles coverageFor: file) uncoveredRegions isNotEmpty ])
				ifTrue: [ ^ file ] ].
	^ nil
]

{ #category : 'layers' }
MMCCoveragePresenter >> notebookPresenter [

	^ notebookPresenter
]

{ #category : 'accessing' }
MMCCoveragePresenter >> openBrowserAction [
	"Answer the one-argument block evaluated with the FileReference of the exported HTML (Open in browser button). Default: openInWebBrowser:, which depends on WebBrowser. The tests inject a recorder with openBrowserAction: and never run this default."

	^ openBrowserAction ifNil: [
		  openBrowserAction := [ :aFile | self openInWebBrowser: aFile ] ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> openBrowserAction: aBlock [
	"Set the one-argument block evaluated by openLayersInBrowser with the FileReference of the exported HTML."

	openBrowserAction := aBlock
]

{ #category : 'colors' }
MMCCoveragePresenter >> openColorSettings [
	"Open the color settings window (colorSettingsOpener), once: when it is already open, bring it to the front instead of opening a second one."

	| opened |
	(colorSettingsWindow notNil and: [ colorSettingsWindow isOpen ])
		ifTrue: [ ^ self raiseColorSettingsWindow ].
	colorSettingsWindow := nil.
	opened := self colorSettingsOpener value: self.
	(opened isKindOf: SpWindowPresenter) ifTrue: [
		colorSettingsWindow := opened ].
	^ opened
]

{ #category : 'tree' }
MMCCoveragePresenter >> openFileAction [
	"Answer the one-argument block evaluated with the FileReference to show in the file manager (Open source file in file manager menu item). Default: the real native opening, revealInFileManager:, which depends on OSPlatform current: macOS runs open -R <path> (the Finder shows the file selected), Windows runs explorer /select,<path> (the file is selected in Explorer), other platforms use openInOSFileBrowser (the parent folder is opened). The path is quoted by nativeRevealCommandFor:platform: (single quotes on macOS, double quotes on Windows; a Windows path with a double quote, a percent or a line break is refused and nothing is opened). The tests inject a recorder with openFileAction: and never run this default."

	^ openFileAction ifNil: [
		  openFileAction := [ :aFile | self revealInFileManager: aFile ] ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> openFileAction: aBlock [
	"Set the one-argument block evaluated by the Open source file in file manager menu item with the FileReference of the source file."

	openFileAction := aBlock
]

{ #category : 'layers' }
MMCCoveragePresenter >> openInWebBrowser: aFileReference [
	"Real opening (never run by the tests): runs nativeOpenCommandFor:platform: with LibC (same mechanism as revealInFileManager:). Answer whether the command exited with 0. On failure the user is informed, with the path of the exported file to open by hand."

	| command exitCode |
	command := self
		           nativeOpenCommandFor: aFileReference
		           platform: self nativePlatformName.
	exitCode := command ifNil: [ nil ] ifNotNil: [
			            [ LibC runCommand: command ]
				            on: Error
				            do: [ :error | nil ] ].
	exitCode = 0 ifTrue: [ ^ true ].
	UIManager default inform:
		'Could not open the browser. The exported file is: '
		, aFileReference fullName.
	^ false
]

{ #category : 'layers' }
MMCCoveragePresenter >> openLayersInBrowser [
	"Export the layered view (see exportLayersHtml), show its path in the button tooltip and give the FileReference to the openBrowserAction. Answer the FileReference, nil without readable file (nothing is opened)."

	| file |
	file := self exportLayersHtml.
	file ifNil: [ ^ nil ].
	layersPresenter ifNotNil: [
			layersPresenter openButton help:
				'Open in browser. Exported file: ' , file fullName ].
	self openBrowserAction value: file.
	^ file
]

{ #category : 'tree' }
MMCCoveragePresenter >> openSourceFileOfTreeEntity [
	"Show the source file of the entity selected in the tree in the file manager (with openFileAction); do nothing without selection or without file. Selections and synchronization state are untouched."

	| file |
	file := self sourceFileOf: self selectedEntityInTree.
	file ifNil: [ ^ self ].
	self openFileAction value: file
]

{ #category : 'accessing' }
MMCCoveragePresenter >> palette [

	^ palette
]

{ #category : 'initialization' }
MMCCoveragePresenter >> panelTitles [
	"Answer the visible titles of the panels, in display order: Summary, Files (file selector), Model (tree), Source text, Uncovered zones and Details."

	^ #( 'Summary' 'Files' 'Model' 'Source text' 'Uncovered zones'
	     'Details' ) collect: [ :each | each copy ]
]

{ #category : 'files' }
MMCCoveragePresenter >> percentageLabelOf: aCoverageOrNil [
	"Answer '?' for a coverage not computed (nil) or without character, else the percentage with one decimal and %."

	| percentage |
	percentage := aCoverageOrNil ifNotNil: [ :each |
		              each coveredPercentage ].
	^ percentage
		  ifNil: [ '?' ]
		  ifNotNil: [ (self formatPercentage: percentage) , '%' ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> plan [

	^ plan
]

{ #category : 'files' }
MMCCoveragePresenter >> previousFile [
	"Show the previous file of the complete sorted list (the filter is ignored, unreadable files included). Do nothing on the first file."

	| index |
	index := self currentFileIndex.
	index > 1 ifTrue: [ self showFile: (modelFiles files at: index - 1) ]
]

{ #category : 'files' }
MMCCoveragePresenter >> previousFileButton [

	^ previousFileButton
]

{ #category : 'details' }
MMCCoveragePresenter >> putLineOf: aRegion on: aStream [

	aStream
		nextPutAll: (String
				 new: 2 * (fileCoverage depthOf: aRegion)
				 withAll: Character space);
		nextPutAll: aRegion typeName;
		nextPut: Character space;
		nextPutAll: (self nameOfEntity: aRegion entity)
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> putRegionLineOf: aRegion on: aStream [
	"Write '  Region <a>-<b> (line <l1>-<l2>)' (one line number when the region is on one line)."

	| first last firstLine lastLine |
	first := aRegion interval first.
	last := aRegion interval last.
	firstLine := fileCoverage lineOf: first.
	lastLine := fileCoverage lineOf: last.
	aStream
		nextPutAll: '  Region ';
		print: first;
		nextPut: $-;
		print: last;
		nextPutAll: ' (line ';
		print: firstLine.
	lastLine = firstLine ifFalse: [
			aStream
				nextPut: $-;
				print: lastLine ].
	aStream nextPut: $)
]

{ #category : 'details' }
MMCCoveragePresenter >> putUncoveredDetailsAt: aPosition on: aStream [

	| zone |
	zone := uncoveredRegions
		        detect: [ :each | each interval includes: aPosition ]
		        ifNone: [ nil ].
	zone
		ifNil: [ aStream nextPutAll: 'Not covered (blank)' ]
		ifNotNil: [
				aStream
					nextPutAll: 'Uncovered zone ';
					print: zone interval first;
					nextPut: $-;
					print: zone interval last ]
]

{ #category : 'colors' }
MMCCoveragePresenter >> raiseColorSettingsWindow [
	"Bring the open color settings window to the front."

	| widget |
	widget := colorSettingsWindow hasAdapter ifTrue: [
		          colorSettingsWindow adapter widget ].
	(widget respondsTo: #comeToFront) ifTrue: [ widget comeToFront ].
	^ colorSettingsWindow
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> realignFileTreeSelection [
	"Select the leaf of the current file again in the file tree and align the FastTable row on it, without echo."

	| node |
	node := self fileNodeOf: currentFile.
	node ifNil: [ ^ self ].
	self synchronizingDo: [
			isUpdatingFileList := true.
			[
				fileListPresenter selectPathByItems: node pathFromRoot.
				self alignFileTreeWidgetOn: node ] ensure: [
				isUpdatingFileList := false ] ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> realignTreeSelectionOn: anEntity [
	"Select anEntity again in the tree and align the FastTable row on it, without echo, then put it forward (the selection was not yet right when the file switched). Used once the click event is over (see deferTreeRealignmentOn:)."

	self synchronizingDo: [
			self selectPathOf: anEntity.
			self alignTreeWidgetOn: anEntity ].
	self refreshEmphasis
]

{ #category : 'layers' }
MMCCoveragePresenter >> rebuildLayers [
	"Compute the geometry (bars of the gutter) and the tints of the current file and give them, with the text and the legend, to the layers presenter."

	| geometry colors |
	fileCoverage isReadable ifFalse: [
			layersPresenter showGeometry: nil.
			layersPresenter
				showSource: nil
				tints: nil
				colors: nil
				underlines: nil.
			^ self ].
	geometry := MMCLayerGeometry
		            for: fileCoverage
		            lineHeight: MMCFontMetrics lineHeight
		            bandWidth: (MMCFontMetrics scaled: 28).
	geometry
		fitHeight: layersPresenter viewportHeight;
		colorBlock: [ :region :row |
				palette
					colorForType: (self layerTypeNameOf: region entity)
					depth: row - 1 ];
		heatColorBlock: [ :depth | self heatColorForDepth: depth ].
	layersPresenter typeNameBlock: [ :entity |
		self layerTypeNameOf: entity ].
	layersPresenter showGeometry: geometry.
	colors := Dictionary new.
	layersPresenter
		showSource: fileCoverage text
		tints: (MMCLayerTintPlan for: geometry profile)
		colors: [ :tint |
				colors
					at: tint depth * 2 + (tint isFine
							 ifTrue: [ 1 ]
							 ifFalse: [ 0 ])
					ifAbsentPut: [ self layerTintColorFor: tint ] ]
		underlines: [ :tint | self layerUnderlineColorFor: tint ].
	self updateLayersLegendFor: geometry
]

{ #category : 'colors' }
MMCCoveragePresenter >> refreshColorsButton [
	"Enable the button with an inventory (the types come from it) and explain it in its help."

	colorsButton enabled: modelFiles notNil.
	colorsButton help: (modelFiles notNil
			 ifTrue: [
				 'Choose the color and the visibility of each Famix type that has source anchors' ]
			 ifFalse: [
			 'No inventory of source files: no Famix type to color or to hide' ])
]

{ #category : 'updating' }
MMCCoveragePresenter >> refreshEmphasis [
	"The selection may have changed: when the entity to put forward is no longer the applied one, re-apply the colors (no coverage recomputation)."

	plan ifNil: [ ^ self ].
	self emphasizedEntityToApply == emphasizedEntity ifTrue: [ ^ self ].
	self refreshHighlights
]

{ #category : 'files' }
MMCCoveragePresenter >> refreshFileButtons [
	"Enable the file widgets when there is an inventory, the navigation buttons according to the rank of the current file."

	| index hasFiles |
	hasFiles := modelFiles notNil.
	index := self currentFileIndex.
	fileFilterPresenter enabled: hasFiles.
	fileListPresenter enabled: hasFiles.
	nextUncoveredFileButton enabled: hasFiles.
	computeAllButton enabled: hasFiles.
	previousFileButton enabled: index > 1.
	nextFileButton enabled:
		(hasFiles and: [ index < modelFiles fileCount ])
]

{ #category : 'file navigation' }
MMCCoveragePresenter >> refreshFileLabels [
	"Bring the file selector up to date after a change that leaves the structure of the tree as it is (a coverage computed): the labels are evaluated again and the selection follows the current file, but the roots are not rebuilt, so the scroll position of the tree is kept. The summary is shown again (its total coverage may have changed). When the selection has to move (navigation), the tree is scrolled only if the current file is not fully visible."

	| node |
	fileListPresenter hasAdapter ifTrue: [
		fileListPresenter adapter widget refresh ].
	node := self fileNodeOf: currentFile.
	(node notNil and: [ fileListPresenter selection selectedItem ~~ node ])
		ifTrue: [
				self realignFileTreeSelection.
				fileListPresenter hasAdapter ifTrue: [
					fileListPresenter adapter widget ensureVisibleFirstSelection ] ].
	self refreshFilesSummary.
	self refreshSummary.
	self refreshFileButtons.
	self refreshRootFolderButton.
	self refreshColorsButton.
	self refreshWindowTitle
]

{ #category : 'file list' }
MMCCoveragePresenter >> refreshFileList [
	"Rebuild the file tree from the visible files (folders unfolded and compacted, leaves labelled with their coverage) and select the current file when it is visible, without reacting to the selection."

	| roots node |
	roots := self fileTreeRootsOf: self visibleFiles.
	self indexFileNodes: roots.
	isUpdatingFileList := true.
	[
		fileListPresenter roots: roots.
		fileListPresenter hasAdapter ifTrue: [ fileListPresenter expandAll ].
		node := self fileNodeOf: currentFile.
		(modelFiles notNil and: [ node notNil ])
			ifTrue: [ fileListPresenter selectPathByItems: node pathFromRoot ]
			ifFalse: [ fileListPresenter unselectAll ] ] ensure: [
		isUpdatingFileList := false ].
	self deferFileTreeRealignment
]

{ #category : 'file navigation' }
MMCCoveragePresenter >> refreshFileWidgets [
	"Bring the file selector (list, summary, buttons), the root folder button and the window title up to date."

	self refreshFileList.
	self refreshFilesSummary.
	self refreshFileButtons.
	self refreshRootFolderButton.
	self refreshColorsButton.
	self refreshWindowTitle
]

{ #category : 'files' }
MMCCoveragePresenter >> refreshFilesSummary [

	filesSummaryPresenter label: self globalSummaryText
]

{ #category : 'updating' }
MMCCoveragePresenter >> refreshHighlights [
	"Rebuild the decorators from the plan and the palette and put them on the text. Idempotent."

	self clearDecorators.
	self buildDecorators.
	self applyDecorators.
	self refreshLayers
]

{ #category : 'layers' }
MMCCoveragePresenter >> refreshLayers [
	"Update the layered view (Layers tab), only when it is selected (nothing is computed otherwise, the next selection of the tab does it). The geometry and the tints are rebuilt only when the file, the palette or a setting that changes them (see #currentLayersKey) changed since the last time; the emphasis, the summary table and the Open in browser button are always refreshed (cheap)."

	layersPresenter ifNotNil: [
		layersPresenter openEnabled: self canExportLayers ].
	(self isLayersTabSelected and: [
		 fileCoverage notNil and: [ plan notNil ] ]) ifFalse: [ ^ self ].
	self isLayersKeyCurrent ifFalse: [
			self rebuildLayers.
			layersKey := self currentLayersKey ].
	layersPresenter dimmedAlpha: self dimmedAlpha.
	self refreshLayersEmphasis.
	layersPresenter showSummaryRows: self layeredSummaryRows
]

{ #category : 'layers' }
MMCCoveragePresenter >> refreshLayersEmphasis [
	"Put the emphasized entity (the selected one of the tree, when it has a region in the file) forward in the bars and in the text; when it changed, scroll the text to its first region."

	| entity intervals |
	entity := self emphasizedEntityToApply.
	intervals := self layerEmphasisIntervalsOf: entity.
	(layersPresenter
		 emphasizedEntity: entity
		 intervals: intervals
		 color: palette textColor) ifFalse: [ ^ self ].
	(entity notNil and: [ intervals notEmpty ]) ifTrue: [
		layersPresenter scrollToPosition: intervals first first ]
]

{ #category : 'root folder' }
MMCCoveragePresenter >> refreshRootFolderButton [
	"Enable the button with an inventory and show the root folder of the model in its help."

	setRootFolderButton enabled: modelFiles notNil.
	setRootFolderButton help:
		'Root folder: ' , ((model notNil and: [ model rootFolder notNil ])
			 ifTrue: [ self rootFolderText ]
			 ifFalse: [ '(none)' ])
]

{ #category : 'details' }
MMCCoveragePresenter >> refreshSummary [
	"Show the summary again in the label and in the display (a coverage was computed for another file, the total changed)."

	| summary |
	fileCoverage ifNil: [ ^ self ].
	summary := self summaryText.
	summaryPresenter ifNotNil: [ summaryPresenter label: summary ].
	summaryDisplayPresenter ifNotNil: [
		summaryDisplayPresenter text: summary ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> refreshTree [
	"Recompute the roots of the tree from the navigator, clear its selection and update the status message and the check box."

	treePresenter roots: navigator roots asArray.
	treePresenter unselectAll.
	self updateTreeStatus
]

{ #category : 'files' }
MMCCoveragePresenter >> refreshWindowTitle [
	"Make the open window follow the title of the current file."

	self window ifNotNil: [ :aWindow | aWindow title: self windowTitle ]
]

{ #category : 'color scheme' }
MMCCoveragePresenter >> releaseDefaultColorScheme [
	"Forget the scheme of the model, taken again on next use, unless a scheme was given with colorScheme:."

	isColorSchemeExplicit == true ifTrue: [ ^ self ].
	self unsubscribeFromColorScheme.
	colorScheme := nil
]

{ #category : 'tree' }
MMCCoveragePresenter >> revealInFileManager: aFileReference [
	"Real native opening (never run by the tests): macOS and Windows run nativeRevealCommandFor:platform: with LibC runCommand: (the file is selected in the Finder or Explorer), other platforms open the PARENT folder with openInOSFileBrowser (opening the file itself would start its application). Nothing is done when the command cannot be built safely."

	| platformName command |
	platformName := self nativePlatformName.
	platformName == #other ifTrue: [
		^ aFileReference parent openInOSFileBrowser ].
	command := self
		           nativeRevealCommandFor: aFileReference
		           platform: platformName.
	command ifNil: [ ^ self ].
	LibC runCommand: command
]

{ #category : 'layout' }
MMCCoveragePresenter >> rootAndColorButtonsLayout [
	"The Set root folder button above the Colors button, in one column (not wider than the root folder button; the row height follows the font)."

	^ SpBoxLayout newTopToBottom
		  add: setRootFolderButton height: (MMCFontMetrics scaled: 28);
		  add: colorsButton height: (MMCFontMetrics scaled: 28);
		  yourself
]

{ #category : 'root folder' }
MMCCoveragePresenter >> rootFolderChooser [
	"Answer the block, without argument, that asks the user for the root folder: it answers a FileReference, or nil when cancelled. The default opens the modal directory dialog, as the Set Root Folder command of the Moose Models Browser."

	^ rootFolderChooser ifNil: [
		  rootFolderChooser := self defaultRootFolderChooser ]
]

{ #category : 'root folder' }
MMCCoveragePresenter >> rootFolderChooser: aBlock [

	rootFolderChooser := aBlock
]

{ #category : 'tree' }
MMCCoveragePresenter >> rootFolderText [
	"Answer the root folder of the model as a string, whatever its type (FileReference, String or nil)."

	| rootFolder |
	rootFolder := model ifNotNil: [ :aModel | aModel rootFolder ].
	rootFolder ifNil: [ ^ 'not set' ].
	^ rootFolder isString
		  ifTrue: [ rootFolder ]
		  ifFalse: [ rootFolder pathString ]
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> selectEntityInTree: anEntity [
	"Select anEntity in the tree (and unfold its ancestors when the tree is displayed). Clear the selection when anEntity is nil or not visible with the current filter. When the selection triggered a file switch, the tree was rebuilt and the path used is stale: the selection is done again with the new path."

	self selectPathOf: anEntity.
	(anEntity notNil and: [ self selectedEntityInTree ~~ anEntity ])
		ifTrue: [ self selectPathOf: anEntity ]
]

{ #category : 'layers' }
MMCCoveragePresenter >> selectFlatTab [

	notebookPresenter selectPageIndex: 1
]

{ #category : 'layers' }
MMCCoveragePresenter >> selectLayersTab [

	notebookPresenter selectPageIndex: 2
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> selectPathOf: anEntity [
	"Select the path of anEntity in the current tree, clear the selection when it is nil or not visible."

	| path |
	path := anEntity ifNotNil: [ navigator pathTo: anEntity ].
	path ifNil: [ ^ treePresenter unselectAll ].
	treePresenter hasAdapter ifTrue: [
			1 to: path size - 1 do: [ :each |
			treePresenter expandPath: (path first: each) ] ].
	treePresenter selectPath: path
]

{ #category : 'actions' }
MMCCoveragePresenter >> selectUncoveredRegion: aRegion [
	"Select the interval of aRegion in the text (the text scrolls to it). Do nothing for nil."

	aRegion ifNil: [ ^ self ].
	textPresenter selectionInterval: aRegion interval
]

{ #category : 'tree' }
MMCCoveragePresenter >> selectedEntityInTree [
	"Answer the entity selected in the tree, or nil. The selection may be stale while the tree roots are rebuilt (its path no longer exists): nil then."

	^ [ treePresenter selection selectedItem ]
		  on: SubscriptOutOfBounds
		  do: [ :error | nil ]
]

{ #category : 'cursor' }
MMCCoveragePresenter >> selectionIntervalIn: aTextArea [
	"Answer the selected interval of the editor: from the first selected index to the last one (an empty interval n to: n - 1 for a caret)."

	| editor |
	editor := aTextArea editor.
	^ (editor markIndex min: editor pointIndex) to:
	  (editor markIndex max: editor pointIndex) - 1
]

{ #category : 'files' }
MMCCoveragePresenter >> setFilesBeforeInitialization: aModelFiles current: aFile [
	"Set the inventory and the current file before the widgets are initialized."

	modelFiles := aModelFiles.
	currentFile := aFile
]

{ #category : 'initialization' }
MMCCoveragePresenter >> setInitialTheme: aSymbol [
	"Force the theme (nil keeps the default one, detected when the window is built). Raise an Error on an unknown theme."

	aSymbol ifNotNil: [ self validateTheme: aSymbol ].
	theme := aSymbol.
	themeIsForced := aSymbol notNil
]

{ #category : 'initialization' }
MMCCoveragePresenter >> setModelBeforeInitialization: aCoverage [

	fileCoverage := aCoverage
]

{ #category : 'accessing' }
MMCCoveragePresenter >> setMooseModelBeforeInitialization: aMooseModelOrNil [
	"Set the Moose model before the widgets are initialized."

	model := aMooseModelOrNil
]

{ #category : 'root folder' }
MMCCoveragePresenter >> setRootFolder: aFolder [
	"Make aFolder (FileReference or path String of an existing folder) the root folder of the model, as the Set Root Folder action of the Moose Models Browser: model rootFolder: <full name>. Then build a new inventory and show again the current file when it is still in it (else the first file), refreshing every widget. Do nothing for anything else, or without inventory."

	| folder newFiles target |
	(modelFiles isNil or: [ model isNil ]) ifTrue: [ ^ self ].
	folder := self existingFolderFrom: aFolder.
	folder ifNil: [ ^ self ].
	modelFiles files isEmpty ifTrue: [ ^ self ].
	model rootFolder: folder fullName.
	newFiles := MMCModelFiles on: model.
	target := (newFiles files includes: currentFile)
		          ifTrue: [ currentFile ]
		          ifFalse: [ newFiles files first ].
	modelFiles := newFiles.
	self loadFile: target
]

{ #category : 'root folder' }
MMCCoveragePresenter >> setRootFolderButton [

	^ setRootFolderButton
]

{ #category : 'tree' }
MMCCoveragePresenter >> shellQuoted: aString [
	"Answer aString as ONE word of a POSIX shell: between single quotes, each single quote written '\''. Nothing inside single quotes is interpreted by the shell (spaces, double quotes, backslash, dollar, back quote, line breaks)."

	^ String streamContents: [ :stream |
			  stream nextPut: $'.
			  aString do: [ :each |
					  each = $'
						  ifTrue: [ stream nextPutAll: '''\''''' ]
						  ifFalse: [ stream nextPut: each ] ].
			  stream nextPut: $' ]
]

{ #category : 'details' }
MMCCoveragePresenter >> showDetailsAt: aPosition [
	"Show the details of aPosition in the details widget."

	detailsPresenter text: (self detailsTextAt: aPosition)
]

{ #category : 'file navigation' }
MMCCoveragePresenter >> showFile: aFile [
	"Show the coverage of aFile, a file of the inventory (computed on demand, cached). Do nothing without inventory, for an unknown file or for the current file. The tree selection is kept when its entity is still visible. The file tree is not rebuilt, so it keeps its scroll position."

	modelFiles ifNil: [ ^ self ].
	(aFile notNil and: [ modelFiles files includes: aFile ]) ifFalse: [
		^ self ].
	aFile = currentFile ifTrue: [ ^ self ].
	self loadFile: aFile keepingFileTree: true
]

{ #category : 'tree' }
MMCCoveragePresenter >> sourceFileOf: anEntity [
	"Answer the canonical FileReference of the source file of anEntity, nil when it has none or when the file is missing from the disk (or when anEntity is not an entity). With an inventory: the current file when anEntity has a file anchor there, otherwise the first file of the inventory (modelFiles fileOf:). Without inventory: the file anchor of anEntity resolved against the rootFolder of the model; nil without model."

	| file |
	(anEntity notNil and: [ anEntity respondsTo: #sourceAnchor ])
		ifFalse: [ ^ nil ].
	model ifNil: [ ^ nil ].
	file := modelFiles
		        ifNil: [ self anchorFileOf: anEntity ]
		        ifNotNil: [ :files |
				        | all |
				        all := files filesOf: anEntity.
				        (currentFile notNil and: [ all includes: currentFile ])
					        ifTrue: [ currentFile ]
					        ifFalse: [ files fileOf: anEntity ] ].
	^ (file notNil and: [ file isFile ])
		  ifTrue: [ file ]
		  ifFalse: [ nil ]
]

{ #category : 'color scheme' }
MMCCoveragePresenter >> subscribeToColorScheme [
	"Refresh when the current scheme changes. The block only holds the presenter weakly, so a scheme kept by the registry does not retain presenters that were never closed."

	| reference scheme |
	self unsubscribeFromColorScheme.
	scheme := colorScheme.
	scheme ifNil: [ ^ self ].
	reference := WeakArray with: self.
	colorSchemeSubscription := [
		                           reference first ifNotNil: [ :presenter |
			                           presenter applyColorScheme: scheme ] ].
	scheme whenChangedDo: colorSchemeSubscription
]

{ #category : 'cursor' }
MMCCoveragePresenter >> subscribeToCursor [
	"Called when the window is displayed: follow the selection of the text area (Rubric announces RubSelectionChanged; the Spec selection hook does not see a mere cursor move) and synchronise the tree and the details with it."

	| textArea |
	textPresenter hasAdapter ifFalse: [ ^ self ].
	textArea := textPresenter adapter widget textArea.
	textArea announcer unsubscribe: self.
	textArea announcer
		when: RubSelectionChanged
		do: [
		self textSelectionChangedTo: (self selectionIntervalIn: textArea) ]
		for: self
]

{ #category : 'accessing' }
MMCCoveragePresenter >> summaryDisplayPresenter [
	"The read-only wrapped text showing the summary (summaryPresenter keeps the same text as a one-line label)."

	^ summaryDisplayPresenter
]

{ #category : 'accessing' }
MMCCoveragePresenter >> summaryLineCount [
	"Number of lines needed to show the summary (with room for the hidden types suffix) wrapped at spaces in the width of the window."

	| width |
	width := self initialExtent x - (2 * MMCFontMetrics frameBorderWidth)
	         - MMCFontMetrics fontHeight.
	^ MMCFontMetrics
		  linesFor: self summaryText , ' | 99 type(s) hidden'
		  inWidth: width
]

{ #category : 'accessing' }
MMCCoveragePresenter >> summaryPresenter [

	^ summaryPresenter
]

{ #category : 'details' }
MMCCoveragePresenter >> summaryText [
	"Answer the summary. Unreadable file: 'Unreadable file: ...'. Otherwise
	'Total coverage P % (K/N files) (uncomplete or complete) | Covered C/N characters (P %) | significant S/T (Q %) | U uncovered zone(s) | I ignored anchor(s) | O anchor(s) in other files'
	with percentages on one decimal, and 'n/a' instead of 'Q %' when there is no significant character. The total coverage (see totalCoverageText) is omitted without inventory. ' | H type(s) hidden' is added only when some types are hidden."

	| significant total |
	fileCoverage isReadable ifFalse: [ ^ self unreadableSummaryText ].
	significant := fileCoverage significantPercentage
		               ifNil: [ 'n/a' ]
		               ifNotNil: [ :percentage |
		               (self formatPercentage: percentage) , ' %' ].
	total := self totalCoverageText.
	^ String streamContents: [ :stream |
			  total isEmpty ifFalse: [
					  stream
						  nextPutAll: total;
						  nextPutAll: ' | ' ].
			  stream
				  nextPutAll: 'Covered ';
				  print: fileCoverage coveredSet size;
				  nextPut: $/;
				  print: fileCoverage size;
				  nextPutAll: ' characters (';
				  nextPutAll:
					  (self formatPercentage: fileCoverage coveredPercentage);
				  nextPutAll: ' %) | significant ';
				  print: fileCoverage coveredSignificantSet size;
				  nextPut: $/;
				  print: fileCoverage significantSet size;
				  nextPutAll: ' (';
				  nextPutAll: significant;
				  nextPutAll: ') | ';
				  print: uncoveredRegions size;
				  nextPutAll: ' uncovered zone(s) | ';
				  print: fileCoverage ignoredAnchors size;
				  nextPutAll: ' ignored anchor(s) | ';
				  print: fileCoverage otherFileAnchorCount;
				  nextPutAll: ' anchor(s) in other files'.
			  self hiddenTypeCount > 0 ifTrue: [
					  stream
						  nextPutAll: ' | ';
						  print: self hiddenTypeCount;
						  nextPutAll: ' type(s) hidden' ] ]
]

{ #category : 'files' }
MMCCoveragePresenter >> switchToFile: aFile selecting: anEntity [
	"Show aFile, then select the first region of anEntity in the text and the entity in the tree, without echo, and put the entity forward (see refreshEmphasis). The row of the FastTable is realigned once the click event is over (see deferTreeRealignmentOn:)."

	self synchronizingDo: [
			self showFile: aFile.
			self selectEntityInTree: anEntity.
			(navigator firstRegionOf: anEntity) ifNotNil: [ :region |
				textPresenter selectionInterval: region interval ].
			detailsPresenter text: (self detailsTextFor: anEntity) ].
	self refreshEmphasis.
	self deferTreeRealignmentOn: anEntity
]

{ #category : 'tree' }
MMCCoveragePresenter >> syncToggleWithFilter [
	"Put the check box in the state of the filter, without reacting to its own event."

	isUpdatingToggle == true ifTrue: [ ^ self ].
	isUpdatingToggle := true.
	[ wholeModelTogglePresenter state: treeFilter = #all ] ensure: [
		isUpdatingToggle := false ]
]

{ #category : 'files' }
MMCCoveragePresenter >> synchronizingDo: aBlock [
	"Evaluate aBlock with isSynchronizing true (no echo of the tree or text events), restoring the previous state."

	| previous |
	previous := self isSynchronizing.
	isSynchronizing := true.
	aBlock ensure: [ isSynchronizing := previous ]
]

{ #category : 'text menu' }
MMCCoveragePresenter >> textContextMenuAt: aPosition [
	"Answer a new menu for a right click at aPosition (1-based, nil when the mouse is over no character): Inspect (first; enabled when an entity of the model is at aPosition, see entityAtTextPosition:; it inspects that entity with inspectAction, without moving the selection) then Copy (enabled when text is selected)."

	| menu entity |
	entity := self entityAtTextPosition: aPosition.
	menu := SpMenuPresenter new.
	menu addGroup: [ :group |
			group
				addItem: [ :item |
						item
							name: 'Inspect';
							enabled: entity notNil;
							action: [
								entity ifNotNil: [ self inspectAction value: entity ] ] ];
				addItem: [ :item |
						item
							name: 'Copy';
							enabled: self textHasSelection;
							action: [ self copyTextSelection ] ] ].
	^ menu
]

{ #category : 'text menu' }
MMCCoveragePresenter >> textHasSelection [
	"Answer true when the text widget (built) has a non-empty selection."

	textPresenter hasAdapter ifFalse: [ ^ false ].
	^ [ textPresenter adapter widget textArea editor hasSelection ]
		  on: Error
		  do: [ :error | false ]
]

{ #category : 'text menu' }
MMCCoveragePresenter >> textPositionAtGlobalPoint: aPoint [
	"Answer the 1-based position of the character under aPoint (world coordinates) in the text widget, or nil without widget, outside the visible text widget, on the blank right of a line, below the last line or on a line break. The area lives in a scrolled transform: globalPointToLocal: gives the paragraph coordinates. characterBlockAtPoint: answers the nearest caret position (the next character when the point is in the right half of a character): it is corrected to the character actually under the point. Never fails."

	textPresenter hasAdapter ifFalse: [ ^ nil ].
	^ [
		  | widget area local paragraph block index next |
		  widget := textPresenter adapter widget.
		  area := widget textArea.
		  (widget bounds containsPoint: aPoint) ifFalse: [ ^ nil ].
		  local := area globalPointToLocal: aPoint.
		  paragraph := area paragraph.
		  block := paragraph characterBlockAtPoint: local.
		  index := block stringIndex.
		  (local x < block left and: [ index > 1 ]) ifTrue: [
				  (paragraph characterBlockForIndex: index - 1) top = block top
					  ifTrue: [ index := index - 1 ] ].
		  (index between: 1 and: area text size) ifFalse: [ ^ nil ].
		  (#( 10 13 ) includes: (area text at: index) asInteger) ifTrue: [
			  ^ nil ].
		  block := paragraph characterBlockForIndex: index.
		  (local y between: block top and: block bottom) ifFalse: [ ^ nil ].
		  next := paragraph characterBlockForIndex: index + 1.
		  (next top = block top and: [ local x >= next left ]) ifTrue: [
			  ^ nil ].
		  index ]
		  on: Error
		  do: [ :error | nil ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> textPresenter [

	^ textPresenter
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> textSelectionChangedTo: anInterval [
	"The text selection changed: select in the tree the deepest entity at the start of anInterval and show its details; when there is none, clear the tree selection and show the details of the position. The emphasis of the selected entity is then re-applied (nothing selected: default alphas). A nil interval is ignored. An interval that is exactly a region of the selected entity is the echo of the tree selection: ignored (Engine and its attribute share the same first character)."

	| position entity |
	anInterval ifNil: [ ^ self ].
	self isSynchronizing ifTrue: [ ^ self ].
	fileCoverage isReadable ifFalse: [ ^ self ].
	(self isEchoOfTreeSelection: anInterval) ifTrue: [ ^ self ].
	position := (anInterval first max: 1) min: fileCoverage size.
	isSynchronizing := true.
	[
		entity := navigator deepestEntityAt: position.
		entity
			ifNil: [
					treePresenter unselectAll.
					detailsPresenter text: (self detailsTextAt: position) ]
			ifNotNil: [
					self selectEntityInTree: entity.
					detailsPresenter text: (self detailsTextFor: entity) ] ] ensure: [
		isSynchronizing := false ].
	self refreshEmphasis
]

{ #category : 'updating' }
MMCCoveragePresenter >> textWidgetBuilt [
	"The text widget exists (window opening): if the theme is not forced, take the one of the text widget background, then put the decorations."

	themeIsForced == true ifFalse: [
			| detected |
			detected := self detectedThemeFor: self widgetBackgroundColor.
			detected = theme ifFalse: [
					theme := detected.
					self buildPalette.
					self buildDecorators ] ].
	self applyDecorators
]

{ #category : 'accessing' }
MMCCoveragePresenter >> theme [
	"Answer #dark or #light."

	^ theme
]

{ #category : 'initialization' }
MMCCoveragePresenter >> titled: aTitle around: aPresenter [
	"Answer a frame showing aPresenter under the label aTitle (drawn in a strip above the panel by SpFrameLayout)."

	^ SpFrameLayout new
		  label: aTitle;
		  child: aPresenter;
		  yourself
]

{ #category : 'tree' }
MMCCoveragePresenter >> toggleChanged: aBoolean [
	"The user (or a click) changed the check box."

	isUpdatingToggle == true ifTrue: [ ^ self ].
	self treeFilter: (aBoolean
			 ifTrue: [ #all ]
			 ifFalse: [ #covered ])
]

{ #category : 'details' }
MMCCoveragePresenter >> totalCoverageText [
	"Answer 'Total coverage P % (K/N files) (complete)' or '... (uncomplete)', aggregated in characters over the files already computed (the cache is only read, no computation is triggered). P is '?' when no character is measured. Empty without inventory."

	| summary |
	modelFiles ifNil: [ ^ '' ].
	summary := modelFiles globalSummary.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Total coverage ';
				  nextPutAll: (summary coveredPercentage
						   ifNil: [ '?' ]
						   ifNotNil: [ :percentage |
							   (self formatPercentage: percentage) , ' %' ]);
				  nextPutAll: ' (';
				  print: summary fileCount;
				  nextPut: $/;
				  print: modelFiles fileCount;
				  nextPutAll: ' files) ';
				  nextPutAll: (modelFiles isComplete
						   ifTrue: [ '(complete)' ]
						   ifFalse: [ '(uncomplete)' ]) ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> treeColorFor: anEntity [
	"Answer nil (default color) for an entity with a region of its own, a neutral grey otherwise."

	^ (navigator isCovered: anEntity)
		  ifTrue: [ nil ]
		  ifFalse: [ self uncoveredTreeColor ]
]

{ #category : 'layout' }
MMCCoveragePresenter >> treeColumnLayout [
	"Left column: the file selector (filter, titled list, buttons, global summary) above the line of the check box (left) and of the Set root folder button (right), the status and the titled tree."

	^ SpBoxLayout newTopToBottom
		  add: self fileSelectorLayout expand: false;
		  add: self wholeModelLineLayout expand: false;
		  add: treeStatusPresenter expand: false;
		  add: (self titled: 'Model' around: treePresenter);
		  yourself
]

{ #category : 'tree' }
MMCCoveragePresenter >> treeContextMenu [
	"Answer a new menu with the items Inspect, enabled when an entity is selected in the tree, and Open source file in file manager (see openFileAction), enabled when the selected entity has an existing source file (a right click selects the row first)."

	| menu |
	menu := SpMenuPresenter new.
	menu addGroup: [ :group |
			group
				addItem: [ :item |
						item
							name: 'Inspect';
							enabled: self selectedEntityInTree notNil;
							action: [ self inspectTreeEntity ] ];
				addItem: [ :item |
						item
							name: 'Open source file in file manager';
							enabled: (self sourceFileOf: self selectedEntityInTree) notNil;
							action: [ self openSourceFileOfTreeEntity ] ] ].
	^ menu
]

{ #category : 'accessing' }
MMCCoveragePresenter >> treeFilter [
	"Answer #covered (entities of the coverage and their ancestors) or #all (whole model)."

	^ treeFilter
]

{ #category : 'tree' }
MMCCoveragePresenter >> treeFilter: aSymbol [
	"Show only the covered entities (#covered) or the whole model (#all). Updates the navigator, the roots and the check box."

	(#( #covered #all ) includes: aSymbol) ifFalse: [
			^ self error: 'Invalid tree filter (expected #covered or #all): '
				  , aSymbol printString ].
	aSymbol = treeFilter ifTrue: [ ^ self ].
	treeFilter := aSymbol.
	navigator filter: aSymbol.
	self refreshTree.
	self syncToggleWithFilter
]

{ #category : 'tree' }
MMCCoveragePresenter >> treeIconColumn [
	"Answer the image column of the tree (the second and last one): the warning icon at the right of the name."

	^ treePresenter columns last
]

{ #category : 'tree' }
MMCCoveragePresenter >> treeLabelFor: anEntity [
	"Answer '<type> <label>' for anEntity."

	^ (navigator typeNameOf: anEntity) , ' '
	  , (navigator labelOf: anEntity)
]

{ #category : 'accessing' }
MMCCoveragePresenter >> treePresenter [

	^ treePresenter
]

{ #category : 'synchronisation' }
MMCCoveragePresenter >> treeSelectionChangedTo: anEntityOrNil [
	"The tree selection changed by the user: re-apply the emphasis of the selected entity (see refreshEmphasis), except when a file switch follows, which rebuilds the highlights itself. Then, when the entity has no region in the current file but has some in another file, switch to the first such file and select its first region (see switchToFile:selecting:). Otherwise select the first region of the entity in the text (unchanged when it has none) and show its details. Selections made by the synchronisation (click in the text, file switch) are ignored here: they refresh the emphasis themselves."

	| file |
	self isSynchronizing ifTrue: [ ^ self ].
	file := self fileToSwitchFor: anEntityOrNil.
	file ifNotNil: [ ^ self switchToFile: file selecting: anEntityOrNil ].
	self refreshEmphasis.
	self synchronizingDo: [
			anEntityOrNil ifNotNil: [
					(navigator firstRegionOf: anEntityOrNil) ifNotNil: [ :region |
						textPresenter selectionInterval: region interval ] ].
			detailsPresenter text: (self detailsTextFor: anEntityOrNil) ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> treeStatusPresenter [
	"Answer the label shown between the check box and the tree (empty states)."

	^ treeStatusPresenter
]

{ #category : 'accessing' }
MMCCoveragePresenter >> treeStatusText [
	"Answer the message of the empty states of the tree, or an empty string."

	^ treeStatusText ifNil: [ '' ]
]

{ #category : 'accessing' }
MMCCoveragePresenter >> uncoveredListPresenter [

	^ uncoveredListPresenter
]

{ #category : 'tree' }
MMCCoveragePresenter >> uncoveredTreeColor [
	"Opaque grey, readable on dark and light backgrounds."

	^ Color gray: 0.55
]

{ #category : 'summary' }
MMCCoveragePresenter >> unreadableSummaryText [
	"Answer the summary of an unreadable file; with a Moose model, remind where the relative anchors are resolved."

	| base |
	base := 'Unreadable file: no anchor of the model designates it, or its text is empty'.
	^ model
		  ifNil: [ base ]
		  ifNotNil: [ base , ' (rootFolder: ' , self rootFolderText , ')' ]
]

{ #category : 'color scheme' }
MMCCoveragePresenter >> unsubscribeFromColorScheme [

	(colorScheme notNil and: [ colorSchemeSubscription notNil ]) ifTrue: [
		colorScheme removeSubscriber: colorSchemeSubscription ].
	colorSchemeSubscription := nil
]

{ #category : 'updating' }
MMCCoveragePresenter >> updateFileCoverage: aCoverage [
	"Replace the coverage and everything derived from it (plan, palette, text, uncovered zones, summary, details, decorations, navigator and tree roots). The theme, the Moose model and the tree filter are kept. Order matters: decorations are removed before the text changes, and put back last."

	self clearDecorators.
	fileCoverage := aCoverage.
	plan := MMCHighlightPlan for: fileCoverage.
	uncoveredRegions := fileCoverage uncoveredRegions.
	self buildPalette.
	self fillWidgets.
	self buildNavigator.
	self refreshTree.
	self buildDecorators.
	self applyDecorators.
	self refreshLayers
]

{ #category : 'updating' }
MMCCoveragePresenter >> updateFileCoverage: aCoverage model: aMooseModelOrNil [
	"Replace the Moose model and the coverage; the theme and the tree filter are kept, and so is an explicit color scheme (else the scheme of the new model is used)."

	model ~~ aMooseModelOrNil ifTrue: [ self releaseDefaultColorScheme ].
	model := aMooseModelOrNil.
	self updateFileCoverage: aCoverage
]

{ #category : 'layers' }
MMCCoveragePresenter >> updateLayersLegendFor: aGeometry [

	| names depths |
	names := OrderedCollection new.
	aGeometry rectangles do: [ :each |
			(self layerTypeNameOf: each entity) ifNotNil: [ :name |
				(names includes: name) ifFalse: [ names add: name ] ] ].
	depths := (1 to: (aGeometry profile maxDepth min: 6)) collect: [
		          :depth | depth -> (self heatColorForDepth: depth) ].
	layersPresenter
		showLegendTypes: (names sorted collect: [ :name |
				 name -> (palette colorForType: name depth: 0) ])
		depths: depths
]

{ #category : 'tree' }
MMCCoveragePresenter >> updateTreeStatus [
	"Show the message of the empty states: no Moose model, no entity of the model anchored in the file, or no visible entity because some types are hidden."

	treeStatusText := model
		                  ifNil: [
		                  'No Moose model: open with MMCCoveragePresenter openOn:file:' ]
		                  ifNotNil: [
				                  navigator roots isEmpty
					                  ifTrue: [
							                  self hiddenTypeCount > 0
								                  ifTrue: [
								                  'No visible entity: some types are hidden (see Setting)' ]
								                  ifFalse: [
										                  'No entity of the model is anchored in this file (rootFolder: '
										                  , self rootFolderText , ')' ] ]
					                  ifFalse: [ '' ] ].
	treeStatusPresenter label: treeStatusText.
	wholeModelTogglePresenter enabled: model notNil
]

{ #category : 'initialization' }
MMCCoveragePresenter >> validateTheme: aSymbol [

	(#( dark light ) includes: aSymbol) ifFalse: [
			self error:
				'Unknown theme ' , aSymbol printString
				, ' (expected #dark or #light)' ]
]

{ #category : 'files' }
MMCCoveragePresenter >> visibleFiles [
	"Answer the files whose relative name contains the filter text (ignoring case); all the files when the filter is empty, none without inventory. The absolute path is not looked at."

	| pattern |
	modelFiles ifNil: [ ^ #(  ) ].
	pattern := fileFilterPresenter text asString asLowercase.
	pattern ifEmpty: [ ^ modelFiles files asArray ].
	^ modelFiles files select: [ :each |
			  (modelFiles relativeNameOf: each) asLowercase includesSubstring:
				  pattern ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> warningIconFor: anEntity [
	"Answer the shared small warning icon when anEntity has no SourceAnchor (it cannot be shown in the text), nil otherwise."

	^ (navigator hasSourceAnchor: anEntity)
		  ifTrue: [ nil ]
		  ifFalse: [ Smalltalk ui icons iconNamed: #smallWarning ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> warningTextFor: anEntity [
	"Answer the tooltip text of the warning icon of anEntity, nil when it has a SourceAnchor."

	^ (navigator hasSourceAnchor: anEntity)
		  ifTrue: [ nil ]
		  ifFalse: [
		  'No source anchor: this entity cannot be shown in the text' ]
]

{ #category : 'colors' }
MMCCoveragePresenter >> wholeModelLineLayout [
	"The Whole model check box (left, takes the room) and, at its right, the Set root folder button above the Colors button."

	^ SpBoxLayout newLeftToRight
		  add: wholeModelTogglePresenter expand: true;
		  add: self rootAndColorButtonsLayout expand: false;
		  yourself
]

{ #category : 'accessing' }
MMCCoveragePresenter >> wholeModelTogglePresenter [

	^ wholeModelTogglePresenter
]

{ #category : 'updating' }
MMCCoveragePresenter >> widgetBackgroundColor [
	"Answer the background color of the text widget itself (opaque, unlike textArea backgroundColor), or nil when the adapter or widget is not available."

	^ [ textPresenter adapter widget color ]
		  on: Error
		  do: [ nil ]
]

{ #category : 'initialization' }
MMCCoveragePresenter >> windowTitle [
	"Answer windowTitleText with an inventory; otherwise 'Coverage - <file name>', or 'Coverage - unreadable file' when there is no file."

	modelFiles ifNotNil: [ ^ self windowTitleText ].
	^ 'Coverage - ' , (fileCoverage fileReference
		   ifNil: [ 'unreadable file' ]
		   ifNotNil: [ :file | file basename ])
]

{ #category : 'files' }
MMCCoveragePresenter >> windowTitleText [
	"Answer 'Coverage - <relative name> (i/N)' (i: rank of the current file among all the files, N: number of files whatever the filter), or 'Coverage' without inventory."

	(modelFiles isNil or: [ currentFile isNil ]) ifTrue: [ ^ 'Coverage' ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'Coverage - ';
				  nextPutAll: (modelFiles relativeNameOf: currentFile);
				  nextPutAll: ' (';
				  print: (modelFiles files indexOf: currentFile);
				  nextPut: $/;
				  print: modelFiles fileCount;
				  nextPut: $) ]
]

{ #category : 'tree' }
MMCCoveragePresenter >> windowsQuoted: aString [
	"Answer aString between double quotes for cmd.exe, or nil when it holds a character that cannot be quoted safely there: double quote, percent (variable expansion), line break or NUL."

	(aString anySatisfy: [ :each |
			 each = $" or: [
					 each = $% or: [
							 each = Character cr or: [
								 each = Character lf or: [ each = Character null ] ] ] ] ])
		ifTrue: [ ^ nil ].
	^ '"' , aString , '"'
]
