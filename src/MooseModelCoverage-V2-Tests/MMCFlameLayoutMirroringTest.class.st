"
Pure tests (no World, no Morph, no font) of the mirroring helpers of MMCFlameLayout: the position of the columns and the share of the widget given to the ruler, in normal and in mirrored mode.
"
Class {
	#name : 'MMCFlameLayoutMirroringTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnAtXFractional [

	| normal mirrored |
	normal := [ :x |
		          MMCFlameLayout
			          columnAtX: x
			          width: 20
			          padding: 5
			          from: 100
			          right: 400
			          mirrored: false ].
	mirrored := [ :x |
		            MMCFlameLayout
			            columnAtX: x
			            width: 20
			            padding: 5
			            from: 100
			            right: 400
			            mirrored: true ].
	self assert: (normal value: 249 / 2) equals: 1.
	self assert: (normal value: 125.5) equals: 2.
	self assert: (normal value: 104.5) equals: 0.
	self assert: (mirrored value: 374.5) equals: 2.
	self assert: (mirrored value: 375.5) equals: 1.
	self assert: (mirrored value: 394.5) equals: 1.
	self assert: (mirrored value: 395.5) equals: 0
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnAtXHalfOpenEdges [
	"The left edge belongs to the column, the right edge to the next column on that side (toward the outside in normal mode, toward the text in mirrored mode)."

	| normal mirrored |
	normal := [ :x |
		          MMCFlameLayout
			          columnAtX: x
			          width: 20
			          padding: 5
			          from: 100
			          right: 400
			          mirrored: false ].
	mirrored := [ :x |
		            MMCFlameLayout
			            columnAtX: x
			            width: 20
			            padding: 5
			            from: 100
			            right: 400
			            mirrored: true ].
	self assert: (normal value: 125) equals: 2.
	self assert: (normal value: 124) equals: 1.
	self assert: (normal value: 104) equals: 0.
	self assert: (mirrored value: 395) equals: 0.
	self assert: (mirrored value: 394) equals: 1.
	self assert: (mirrored value: 375) equals: 1.
	self assert: (mirrored value: 374) equals: 2
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnAtXMirroredHandComputed [
	"Box of column c: [375 - (c - 1) * 20, 395 - (c - 1) * 20), half open."

	| w |
	w := [ :x |
		     MMCFlameLayout
			     columnAtX: x
			     width: 20
			     padding: 5
			     from: 100
			     right: 400
			     mirrored: true ].
	self assert: (w value: 375) equals: 1.
	self assert: (w value: 385) equals: 1.
	self assert: (w value: 394) equals: 1.
	self assert: (w value: 355) equals: 2.
	self assert: (w value: 374) equals: 2.
	self assert: (w value: 335) equals: 3.
	self assert: (w value: 354) equals: 3
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnAtXNormalHandComputed [
	"Box of column c: [105 + (c - 1) * 20, 125 + (c - 1) * 20), half open."

	| w |
	w := [ :x |
		     MMCFlameLayout
			     columnAtX: x
			     width: 20
			     padding: 5
			     from: 100
			     right: 400
			     mirrored: false ].
	self assert: (w value: 105) equals: 1.
	self assert: (w value: 114) equals: 1.
	self assert: (w value: 124) equals: 1.
	self assert: (w value: 125) equals: 2.
	self assert: (w value: 144) equals: 2.
	self assert: (w value: 145) equals: 3.
	self assert: (w value: 164) equals: 3
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnAtXOutsideTheColumnsIsOutOfRange [
	"Unbounded: 0 or less on the text side, beyond the last column on the other side (the caller bounds it)."

	self
		assert: (MMCFlameLayout
				 columnAtX: 99
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: false)
		equals: 0.
	self
		assert: (MMCFlameLayout
				 columnAtX: 84
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: false)
		equals: -1.
	self
		assert: (MMCFlameLayout
				 columnAtX: 165
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: false)
		equals: 4.
	self
		assert: (MMCFlameLayout
				 columnAtX: 400
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: true)
		equals: 0.
	self
		assert: (MMCFlameLayout
				 columnAtX: 420
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: true)
		equals: -1.
	self
		assert: (MMCFlameLayout
				 columnAtX: 334
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: true)
		equals: 4
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnOneIsTheNearestTheText [
	"Normal: the text is on the left, column 1 is the leftmost. Mirrored: the text is on the right, column 1 is the rightmost, its right edge one padding away from the right edge."

	| normal mirrored |
	normal := (1 to: 5) collect: [ :c |
			          MMCFlameLayout
				          leftOfColumn: c
				          width: 20
				          padding: 5
				          from: 100
				          right: 400
				          mirrored: false ].
	mirrored := (1 to: 5) collect: [ :c |
			            MMCFlameLayout
				            leftOfColumn: c
				            width: 20
				            padding: 5
				            from: 100
				            right: 400
				            mirrored: true ].
	self assert: normal first equals: 100 + 5.
	self
		assert: normal
		equals: (normal asSortedCollection: [ :a :b | a <= b ]) asArray.
	self assert: mirrored first + 20 equals: 400 - 5.
	self
		assert: mirrored
		equals: (mirrored asSortedCollection: [ :a :b | a >= b ]) asArray
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testColumnsAreAdjacentAndDoNotOverlap [

	| width |
	width := 17.
	1 to: 7 do: [ :c |
			self
				assert: (MMCFlameLayout
						 leftOfColumn: c
						 width: width
						 padding: 3
						 from: 10
						 right: 500
						 mirrored: false) + width
				equals: (MMCFlameLayout
						 leftOfColumn: c + 1
						 width: width
						 padding: 3
						 from: 10
						 right: 500
						 mirrored: false).
			self
				assert: (MMCFlameLayout
						 leftOfColumn: c
						 width: width
						 padding: 3
						 from: 10
						 right: 500
						 mirrored: true)
				equals: (MMCFlameLayout
						 leftOfColumn: c + 1
						 width: width
						 padding: 3
						 from: 10
						 right: 500
						 mirrored: true) + width ]
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testHandleFractionMirroredClampsToTheMinimumAndMaximumFractions [

	| f |
	f := [ :x |
		     MMCFlameLayout
			     handleFractionForX: x
			     widgetLeft: 0
			     widgetRight: 1000
			     textMinimum: 150
			     mirrored: true ].
	self assert: (f value: 10) closeTo: MMCFlameLayout minimumFraction.
	self assert: (f value: 0) closeTo: MMCFlameLayout minimumFraction.
	self assert: (f value: -50) closeTo: MMCFlameLayout minimumFraction.
	self assert: (f value: 990) closeTo: MMCFlameLayout maximumFraction.
	self assert: (f value: 1000) closeTo: MMCFlameLayout maximumFraction.
	self assert: (f value: 1200) closeTo: MMCFlameLayout maximumFraction
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testHandleFractionMirroredHandComputed [
	"Widget 0 to 1000: the ruler is on the left of x, fraction (x - left) / width."

	| f |
	f := [ :x |
		     MMCFlameLayout
			     handleFractionForX: x
			     widgetLeft: 0
			     widgetRight: 1000
			     textMinimum: 150
			     mirrored: true ].
	self assert: (f value: 400) closeTo: 0.4.
	self assert: (f value: 700) closeTo: 0.7.
	self assert: (f value: 85 * 10) closeTo: 0.85.
	"Widget 100 to 600: (350 - 100) / 500"
	self
		assert: (MMCFlameLayout
				 handleFractionForX: 350
				 widgetLeft: 100
				 widgetRight: 600
				 textMinimum: 150
				 mirrored: true)
		closeTo: 0.5
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testHandleFractionMirroredKeepsTheMinimumForTheText [
	"Widget of 500 px: the text keeps 150, so the fraction is at most 350 / 500 = 0.7 (under the 0.85 maximum). Widget of 1000 with a minimum of 400: 0.6."

	self
		assert: (MMCFlameLayout
				 handleFractionForX: 400
				 widgetLeft: 0
				 widgetRight: 500
				 textMinimum: 150
				 mirrored: true)
		closeTo: 0.7.
	self
		assert: (MMCFlameLayout
				 handleFractionForX: 350
				 widgetLeft: 0
				 widgetRight: 500
				 textMinimum: 150
				 mirrored: true)
		closeTo: 0.7.
	self
		assert: (MMCFlameLayout
				 handleFractionForX: 300
				 widgetLeft: 0
				 widgetRight: 500
				 textMinimum: 150
				 mirrored: true)
		closeTo: 0.6.
	self
		assert: (MMCFlameLayout
				 handleFractionForX: 900
				 widgetLeft: 0
				 widgetRight: 1000
				 textMinimum: 400
				 mirrored: true)
		closeTo: 0.6
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testHandleFractionMirroredOfAnEmptyWidgetIsTheDefault [

	self
		assert: (MMCFlameLayout
				 handleFractionForX: 5
				 widgetLeft: 7
				 widgetRight: 7
				 textMinimum: 150
				 mirrored: true)
		equals: MMCFlameLayout defaultFraction
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testHandleFractionNormalIsTheOldFraction [

	#( 0 100 400 600 900 990 1000 ) do: [ :x |
			self
				assert: (MMCFlameLayout
						 handleFractionForX: x
						 widgetLeft: 0
						 widgetRight: 1000
						 textMinimum: 150
						 mirrored: false)
				equals: (MMCFlameLayout
						 fractionForHandleX: x
						 widgetLeft: 0
						 widgetRight: 1000
						 textMinimum: 150) ].
	self
		assert: (MMCFlameLayout
				 handleFractionForX: 350
				 widgetLeft: 100
				 widgetRight: 600
				 textMinimum: 150
				 mirrored: false)
		equals: (MMCFlameLayout
				 fractionForHandleX: 350
				 widgetLeft: 100
				 widgetRight: 600
				 textMinimum: 150).
	self
		assert: (MMCFlameLayout
				 handleFractionForX: 5
				 widgetLeft: 7
				 widgetRight: 7
				 textMinimum: 150
				 mirrored: false)
		equals: MMCFlameLayout defaultFraction
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testLeftOfColumnMirroredHandComputed [
	"Mirrored: right - padding - column * width."

	self
		assert: (MMCFlameLayout
				 leftOfColumn: 1
				 width: 13
				 padding: 8
				 from: 1268
				 right: 1304
				 mirrored: true)
		equals: 1283.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 2
				 width: 13
				 padding: 8
				 from: 1268
				 right: 1304
				 mirrored: true)
		equals: 1270.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 1
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: true)
		equals: 375.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 2
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: true)
		equals: 355.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 3
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: true)
		equals: 335.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 1
				 width: 7
				 padding: 0
				 from: 0
				 right: 100
				 mirrored: true)
		equals: 93.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 3
				 width: 7
				 padding: 0
				 from: 0
				 right: 100
				 mirrored: true)
		equals: 79
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testLeftOfColumnNormalHandComputed [
	"Normal: left + padding + (column - 1) * width."

	self
		assert: (MMCFlameLayout
				 leftOfColumn: 1
				 width: 13
				 padding: 8
				 from: 1722
				 right: 1758
				 mirrored: false)
		equals: 1730.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 2
				 width: 13
				 padding: 8
				 from: 1722
				 right: 1758
				 mirrored: false)
		equals: 1743.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 1
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: false)
		equals: 105.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 2
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: false)
		equals: 125.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 3
				 width: 20
				 padding: 5
				 from: 100
				 right: 400
				 mirrored: false)
		equals: 145.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 1
				 width: 7
				 padding: 0
				 from: 0
				 right: 100
				 mirrored: false)
		equals: 0.
	self
		assert: (MMCFlameLayout
				 leftOfColumn: 3
				 width: 7
				 padding: 0
				 from: 0
				 right: 100
				 mirrored: false)
		equals: 14
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testMirroredIsTheReflectionOfNormal [
	"Mirrored left of column c in a box [L, R] is R - (normalLeft - L) - width."

	#( #( 13 8 1268 1304 ) #( 20 5 100 400 ) #( 7 0 0 100 )
	   #( 30 12 -200 300 ) ) do: [ :each |
			| w p l r |
			w := each first.
			p := each second.
			l := each third.
			r := each fourth.
			1 to: 8 do: [ :c |
					| normalLeft |
					normalLeft := MMCFlameLayout
						              leftOfColumn: c
						              width: w
						              padding: p
						              from: l
						              right: r
						              mirrored: false.
					self
						assert: (MMCFlameLayout
								 leftOfColumn: c
								 width: w
								 padding: p
								 from: l
								 right: r
								 mirrored: true)
						equals: r - (normalLeft - l) - w ] ]
]

{ #category : 'tests' }
MMCFlameLayoutMirroringTest >> testRoundTripColumnAtXOfLeftOfColumn [
	"For every column 1 to 8 and every x in its box (integers and halves), columnAtX: answers the column, in both modes and for several widths and paddings."

	#( #( 13 8 1268 1304 ) #( 20 5 100 400 ) #( 7 0 0 100 )
	   #( 1 0 0 50 ) #( 30 12 -200 300 ) ) do: [ :each |
			| w p l r |
			w := each first.
			p := each second.
			l := each third.
			r := each fourth.
			#( true false ) do: [ :mirrored |
					1 to: 8 do: [ :c |
							| left |
							left := MMCFlameLayout
								        leftOfColumn: c
								        width: w
								        padding: p
								        from: l
								        right: r
								        mirrored: mirrored.
							0 to: w - 1 do: [ :dx |
									self
										assert: (MMCFlameLayout
												 columnAtX: left + dx
												 width: w
												 padding: p
												 from: l
												 right: r
												 mirrored: mirrored)
										equals: c.
									self
										assert: (MMCFlameLayout
												 columnAtX: left + dx + (1 / 2)
												 width: w
												 padding: p
												 from: l
												 right: r
												 mirrored: mirrored)
										equals: c ] ] ] ]
]
