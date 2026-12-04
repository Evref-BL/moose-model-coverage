"
Pure computation of the background tints of the Layers tab: from the segments of a MMCLayerProfile (depth >= 1) and the gaps between them (depth 0), the consecutive runs with the same depth, fineness and entity, in increasing order, covering the characters 1 to size exactly once.
"
Class {
	#name : 'MMCLayerTintPlan',
	#superclass : 'Object',
	#instVars : [
		'tints',
		'size'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'instance creation' }
MMCLayerTintPlan class >> for: aProfile [

	^ self new setProfile: aProfile
]

{ #category : 'accessing' }
MMCLayerTintPlan >> add: first to: last depth: aDepth isFine: aBoolean entity: anEntity in: aCollection [

	| previous |
	previous := aCollection
		            ifNotEmpty: [ aCollection last ]
		            ifEmpty: [ nil ].
	(previous notNil and: [
			 previous depth = aDepth and: [
					 previous isFine = aBoolean and: [
						 previous entity == anEntity and: [
							 previous interval last + 1 = first ] ] ] ])
		ifTrue: [
				aCollection removeLast.
				aCollection add: (MMCLayerTint
						 interval: (previous interval first to: last)
						 depth: aDepth
						 isFine: aBoolean
						 entity: anEntity) ]
		ifFalse: [
				aCollection add: (MMCLayerTint
						 interval: (first to: last)
						 depth: aDepth
						 isFine: aBoolean
						 entity: anEntity) ]
]

{ #category : 'accessing' }
MMCLayerTintPlan >> computeTintsFor: aProfile [
	"Walk the segments in increasing order: the gaps are tints of depth 0; consecutive runs with the same depth, fineness and entity are merged."

	| result next |
	result := OrderedCollection new.
	next := 1.
	aProfile segments do: [ :segment |
			segment interval first > next ifTrue: [
					self
						add: next
						to: segment interval first - 1
						depth: 0
						isFine: false
						entity: nil
						in: result ].
			self
				add: segment interval first
				to: segment interval last
				depth: segment depth
				isFine: segment isFine
				entity: segment finestRegion entity
				in: result.
			next := segment interval last + 1 ].
	next <= size ifTrue: [
			self
				add: next
				to: size
				depth: 0
				isFine: false
				entity: nil
				in: result ].
	^ result asArray
]

{ #category : 'accessing' }
MMCLayerTintPlan >> setProfile: aProfile [

	size := aProfile size.
	tints := self computeTintsFor: aProfile
]

{ #category : 'accessing' }
MMCLayerTintPlan >> size [

	^ size
]

{ #category : 'accessing' }
MMCLayerTintPlan >> tintAt: aPosition [
	"Answer the tint holding aPosition (binary search), or nil outside 1 to: size."

	| low high middle |
	(aPosition between: 1 and: size) ifFalse: [ ^ nil ].
	low := 1.
	high := tints size.
	[ low < high ] whileTrue: [
			middle := low + high + 1 // 2.
			(tints at: middle) interval first <= aPosition
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ tints at: low
]

{ #category : 'accessing' }
MMCLayerTintPlan >> tints [

	^ tints
]

{ #category : 'accessing' }
MMCLayerTintPlan >> tintsOf: anEntity [
	"Answer the tints whose finest region belongs to anEntity."

	^ tints select: [ :each | each entity == anEntity ]
]
