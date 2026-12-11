"
The flame ruler of model A of the comparison text (put on the left, mirrored). Only differs from MMCFlameRuler by its key: Rubric ignores a second ruler with the same key, and the text of the comparison carries two flame rulers (A on the left, B on the right).
"
Class {
	#name : 'MMCComparisonFlameRulerA',
	#superclass : 'MMCFlameRuler',
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'accessing' }
MMCComparisonFlameRulerA class >> key [
	"Distinct from the key of MMCFlameRuler (#flameDiagram), used by the ruler of model B."

	^ #comparisonFlameDiagramA
]
