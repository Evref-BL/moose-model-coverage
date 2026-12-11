"
Test helper (UI-only tests): a MMCFlameRuler with another key, so that two flame rulers can live in the same text morph (Rubric ignores a second ruler with the same key).
"
Class {
	#name : 'MMCFlameRulerMirroredTestSecondRuler',
	#superclass : 'MMCFlameRuler',
	#category : 'MooseModelCoverage-V2-Tests',
	#package : 'MooseModelCoverage-V2-Tests'
}

{ #category : 'accessing' }
MMCFlameRulerMirroredTestSecondRuler class >> key [

	^ #flameDiagramSecondForTests
]
