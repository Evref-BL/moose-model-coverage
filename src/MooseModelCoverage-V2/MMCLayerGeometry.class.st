"
Pure geometry (no Morph, Spec or World) of the layered view of a file: one vertical band (column) per nesting row of an MMCLayerProfile, plus a heat band on the right showing the depth per line. The Y axis is aligned on the lines of the flat text: y = (first line - 1) * pixelsPerLine. Colors come from injected blocks (colorBlock: region row -> color; heatColorBlock: depth -> color).
"
Class {
	#name : 'MMCLayerGeometry',
	#superclass : 'Object',
	#instVars : [
		'profile',
		'lineOf',
		'lineCount',
		'lineHeight',
		'pixelsPerLine',
		'bandWidth',
		'colorBlock',
		'heatColorBlock',
		'rectangles',
		'heatRectangles',
		'bandCount'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}
