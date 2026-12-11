"
I present the layer summary (depths of nested regions) of a comparison as label/value rows. Empty when no layer summary is available.
"
Class {
	#name : 'MMCComparisonLayerRows',
	#superclass : 'Object',
	#instVars : [
		'summary'
	],
	#category : 'MooseModelCoverage-Compare-UI',
	#package : 'MooseModelCoverage-Compare-UI'
}

{ #category : 'instance creation' }
MMCComparisonLayerRows class >> from: aCoverageComparison [
	"Answer the rows of the layer summary of aCoverageComparison (files already computed)."

	aCoverageComparison isComparable ifFalse: [
		^ self new setSummary: nil ].
	^ self new setSummary: aCoverageComparison layerSummary
]

{ #category : 'accessing' }
MMCComparisonLayerRows >> rows [
	"Answer label -> value text associations; empty when no layer summary is available."

	(summary isNil or: [ summary fileCount = 0 ]) ifTrue: [ ^ #(  ) ].
	^ {
		  ('Surface A' -> summary surfaceA printString).
		  ('Surface B' -> summary surfaceB printString).
		  ('Max depth A' -> summary maxDepthA printString).
		  ('Max depth B' -> summary maxDepthB printString).
		  ('Fine only A' -> summary significantFineOnlyASize printString).
		  ('Fine only B' -> summary significantFineOnlyBSize printString).
		  ('Fine both' -> summary significantFineBothSize printString).
		  ('Fine Jaccard'
		   -> (MMCComparisonFileRow percentTextOf: summary fineJaccard)) }
]

{ #category : 'initialization' }
MMCComparisonLayerRows >> setSummary: aLayerSummaryOrNil [

	summary := aLayerSummaryOrNil
]
