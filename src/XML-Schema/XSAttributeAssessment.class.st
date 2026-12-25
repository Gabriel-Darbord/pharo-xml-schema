"
I am what a validation found out about an attribute, also about one that the document does not have and that got its default value.
"
Class {
	#name : 'XSAttributeAssessment',
	#superclass : 'XSAssessment',
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSAttributeAssessment >> type [
	"Answer nil when a wildcard let me in without a declaration."

	^ declaration ifNotNil: [ declaration type ]
]
