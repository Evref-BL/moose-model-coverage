Class {
	#name : 'MMCComparisonZoneRowTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-Compare-UI-Tests',
	#package : 'MooseModelCoverage-Compare-UI-Tests'
}

{ #category : 'tests' }
MMCComparisonZoneRowTest >> testCreationKeepsZoneLabelAndIndex [

	| zone row |
	zone := Object new.
	row := MMCComparisonZoneRow
		       zone: zone
		       label: 'onlyA lines 1-2 [Foo]'
		       index: 3.
	self assert: row zone identicalTo: zone.
	self assert: row label equals: 'onlyA lines 1-2 [Foo]'.
	self assert: row index equals: 3
]

{ #category : 'tests' }
MMCComparisonZoneRowTest >> testPrintOnPrintsTheLabel [

	| row |
	row := MMCComparisonZoneRow
		       zone: nil
		       label: 'onlyB lines 4-5'
		       index: 1.
	self assert: row printString equals: 'onlyB lines 4-5'.
	self
		assert: (String streamContents: [ :s | s print: row ])
		equals: 'onlyB lines 4-5'
]

{ #category : 'tests' }
MMCComparisonZoneRowTest >> testRowsAreDistinctInstances [

	| a b |
	a := MMCComparisonZoneRow zone: nil label: 'x' index: 1.
	b := MMCComparisonZoneRow zone: nil label: 'y' index: 2.
	self assert: a label equals: 'x'.
	self assert: b index equals: 2.
	self deny: a identicalTo: b
]
