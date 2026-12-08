"
Logic tests of MMCLayerRect (no Morph, no window, no World).
"
Class {
	#name : 'MMCLayerRectTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCLayerRectTest >> testAccessorsAnswerWhatWasSet [

	| rect entity |
	entity := Object new.
	rect := MMCLayerRect new
		        entity: entity;
		        color: Color red;
		        isLeaf: true;
		        row: 2;
		        depth: 3;
		        interval: (1 to: 4);
		        yourself.
	self assert: rect entity identicalTo: entity.
	self assert: rect color equals: Color red.
	self assert: rect isLeaf.
	self assert: rect row equals: 2.
	self assert: rect depth equals: 3.
	self assert: rect interval equals: (1 to: 4)
]

{ #category : 'tests' }
MMCLayerRectTest >> testCharacterCountIsTheSizeOfTheInterval [

	self
		assert: (MMCLayerRect new interval: (3 to: 7)) characterCount
		equals: 5
]

{ #category : 'tests' }
MMCLayerRectTest >> testCharacterCountWithoutIntervalIsZero [

	self assert: MMCLayerRect new characterCount equals: 0
]

{ #category : 'tests' }
MMCLayerRectTest >> testContainsPointIncludesTheOriginAndExcludesTheCorner [

	| rect |
	rect := MMCLayerRect new bounds: (10 @ 20 extent: 8 @ 30).
	self assert: (rect containsPoint: 10 @ 20).
	self assert: (rect containsPoint: 17 @ 49).
	self deny: (rect containsPoint: 18 @ 20).
	self deny: (rect containsPoint: 10 @ 50).
	self deny: (rect containsPoint: 9 @ 25)
]

{ #category : 'tests' }
MMCLayerRectTest >> testRectWithRegionIsNotHeat [

	self deny: (MMCLayerRect new region: Object new) isHeat
]

{ #category : 'tests' }
MMCLayerRectTest >> testRectWithoutRegionIsHeat [

	self assert: MMCLayerRect new isHeat
]
