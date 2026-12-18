"
Pure tests of the class-side helpers of MMCFlameRuler shared by the flame rulers, the HTML export and the layers tab: heat color by depth, type name block, geometry configuration; and of the agreement of MMCLayerHtmlExporter with them. No Morph, no Spec.
"
Class {
	#name : 'MMCFlameRulerHelpersTest',
	#superclass : 'TestCase',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> geometryOfAnInteger [
	"One region of the entity 3 (a SmallInteger) on 100 characters, 10 lines of 10 characters, line height 10, band width 8."

	^ MMCLayerGeometry
		  profile: (MMCLayerProfile
				   forRegions: { (MMCEntityRegion
						    entity: 3
						    anchor: nil
						    interval: (1 to: 90)
						    text: '') }
				   size: 100
				   text: nil)
		  lineCount: 10
		  lineOf: [ :position | position - 1 // 10 + 1 ]
		  lineHeight: 10
		  bandWidth: 8
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testConfigureGeometryAcceptsNil [

	self
		assert:
		(MMCFlameRuler configureGeometry: nil fitHeight: 50 palette: nil)
		equals: nil
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testConfigureGeometryAnswersTheGeometryAndFitsIt [

	| geometry |
	geometry := self geometryOfAnInteger.
	self
		assert: (MMCFlameRuler
				 configureGeometry: geometry
				 fitHeight: 50
				 palette:
				 (MMCColorPalette forTypeNames: #( #SmallInteger ) theme: #light))
		identicalTo: geometry.
	"50 pixels for 10 lines"
	self assert: geometry pixelsPerLine equals: 5
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testConfigureGeometryColorsRegionsByTypeAndDepthInThePalette [

	| geometry palette |
	geometry := self geometryOfAnInteger.
	palette := MMCColorPalette
		           forTypeNames: #( #SmallInteger )
		           theme: #light.
	MMCFlameRuler
		configureGeometry: geometry
		fitHeight: 50
		palette: palette.
	"the only region is at row 1, so depth 0"
	self
		assert: geometry rectangles first color
		equals: (palette colorForType: #SmallInteger depth: 0)
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testConfigureGeometryUsesTheSharedHeatColors [

	| geometry |
	geometry := self geometryOfAnInteger.
	MMCFlameRuler
		configureGeometry: geometry
		fitHeight: 50
		palette:
		(MMCColorPalette forTypeNames: #( #SmallInteger ) theme: #light).
	self
		assert: ((geometry instVarNamed: 'heatColorBlock') value: 3)
		equals: (MMCFlameRuler heatColorForDepth: 3)
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testExporterHeatColorBlockHasPriority [

	| exporter |
	exporter := MMCLayerHtmlExporter new.
	exporter heatColorBlock: [ :depth | Color blue ].
	self assert: (exporter heatColorForDepth: 3) equals: Color blue
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testExporterHeatColorEqualsTheFlameRulerOne [

	0 to: 10 do: [ :depth |
			self
				assert: (MMCLayerHtmlExporter new heatColorForDepth: depth)
				equals: (MMCFlameRuler heatColorForDepth: depth) ]
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testExporterTypeNameDefaultsToTheFlameRulerBlock [

	| exporter |
	exporter := MMCLayerHtmlExporter new.
	{
		3.
		Object new.
		'abc'.
		#sym } do: [ :entity |
			self
				assert: (exporter typeNameOf: entity)
				equals: (MMCFlameRuler typeNameBlock value: entity) asString ].
	self assert: (exporter typeNameOf: nil) isNil
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testHeatColorHuesGoFromYellowToRed [
	"Hue = 60 - 12 * (depth - 1), capped at depth 6 (hue 0, red); the RGB round trip loses about 0.03 degree."

	#( 60 48 36 24 12 0 ) withIndexDo: [ :hue :depth |
		self assert: ((MMCFlameRuler heatColorForDepth: depth) hue - hue) abs < 0.1 ]
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testHeatColorIsCappedFromDepthSix [

	#( 6 7 8 10 100 ) do: [ :depth |
			self
				assert: (MMCFlameRuler heatColorForDepth: depth)
				equals: (MMCFlameRuler heatColorForDepth: 6) ]
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testHeatColorOfDepthZeroIsHotterThanNothing [
	"Depth 0 is below the scale: its hue is one step before yellow (72)."

	self assert: ((MMCFlameRuler heatColorForDepth: 0) hue - 72) abs < 0.1
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testHeatColorSaturationAndValueAreConstant [
	0 to: 10 do: [ :depth |
		| color |
		color := MMCFlameRuler heatColorForDepth: depth.
		self assert: (color saturation - 0.85) abs < 0.01.
		self assert: (color brightness - 0.95) abs < 0.01 ]
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testTypeNameBlockAnswersNilForNil [

	self assert: (MMCFlameRuler typeNameBlock value: nil) isNil
]

{ #category : 'tests' }
MMCFlameRulerHelpersTest >> testTypeNameBlockOnAFakeEntity [

	| entity |
	entity := Object new.
	self
		assert: (MMCFlameRuler typeNameBlock value: entity)
		equals: (MMCTypeName ofClass: Object).
	self
		assert: (MMCFlameRuler typeNameBlock value: 3)
		equals: (MMCTypeName ofClass: SmallInteger)
]
