"
Titled panels shared by the coverage presenters: a presenter framed under a label strip.
"
Trait {
	#name : 'MMCTTitledPanels',
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'initialization' }
MMCTTitledPanels >> titled: aTitle around: aPresenter [
	"Answer a frame showing aPresenter under the label aTitle (drawn in a strip above the panel by SpFrameLayout)."

	^ SpFrameLayout new
		  label: aTitle;
		  child: aPresenter;
		  yourself
]
