"
Shared setup of the flame rulers on a Rubric text widget (used by the Layers tab of the coverage window and by the comparison window): hides the own vertical scroll bar of the text, adds the flame ruler(s) and the scroll bar ruler, and makes the flames follow the text cursor. Rubric ignores a ruler whose class-side key is already installed on the widget: the left (mirrored) flame must be of a class with a key distinct from the right one (see MMCComparisonFlameRulerA).
"
Class {
	#name : 'MMCFlameRulerInstaller',
	#superclass : 'Object',
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'installing' }
MMCFlameRulerInstaller class >> installOn: aTextWidget left: aLeftRuler right: aRightRuler scrollbar: aScrollbarRuler [
	"Set up aTextWidget (a Rubric text widget): its own vertical scroll bar is never shown (the one of aScrollbarRuler drives the same pane), aLeftRuler (a flame ruler, nil for none) is put at the left of the text and mirrored, aRightRuler (nil for none) at its right, then aScrollbarRuler (nil for none) at the far right. Each flame ruler follows the text cursor. The mirrored flag is set BEFORE the ruler is added (it is read when laid out). Rubric ignores a second ruler with the same class-side key: the two flame rulers must be of classes with distinct keys."

	| flames |
	(aLeftRuler notNil and: [
			 aRightRuler notNil and: [
				 aLeftRuler class key = aRightRuler class key ] ]) ifTrue: [
			self error:
				'The two flame rulers need distinct keys (Rubric ignores the second one)' ].
	aTextWidget ifNil: [ ^ self ].
	flames := {
		          aLeftRuler.
		          aRightRuler } reject: #isNil.
	aLeftRuler ifNotNil: [ aLeftRuler mirrored: true ].
	aTextWidget vScrollbarShowNever.
	flames do: [ :each | aTextWidget withRuler: each ].
	aScrollbarRuler ifNotNil: [ aTextWidget withRuler: aScrollbarRuler ].
	flames do: [ :each |
			aTextWidget textArea announcer unsubscribe: each.
			aTextWidget textArea announcer
				when: RubSelectionChanged
				send: #textSelectionChanged
				to: each ]
]

{ #category : 'installing' }
MMCFlameRulerInstaller class >> refreshLayoutOf: aTextWidget [
	"Lay aTextWidget out again after its text geometry changed (font, wrapping): redraw every ruler, put the scroll bar of the scrollbar ruler (if any) as the pane's, then redraw the widget. Nothing for a nil widget."

	aTextWidget ifNil: [ ^ self ].
	aTextWidget manageLayout.
	aTextWidget rulers do: [ :each | each changed ].
	(aTextWidget rulers
		 detect: [ :each | each isKindOf: MMCScrollbarRuler ]
		 ifNone: [ nil ]) ifNotNil: [ :each | each syncScrollbar ].
	aTextWidget changed
]
