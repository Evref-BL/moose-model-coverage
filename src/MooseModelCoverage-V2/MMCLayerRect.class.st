"
A rectangle of the layered view: a region of one nesting row (band) with its geometry, color, and leaf flag, or a heat rectangle (no region) standing for lines of constant depth. Pure data, no Morph dependency.
"
Class {
	#name : 'MMCLayerRect',
	#superclass : 'Object',
	#instVars : [
		'bounds',
		'region',
		'entity',
		'color',
		'isLeaf',
		'row',
		'interval',
		'depth'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}
