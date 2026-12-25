"
I am the model group whose particles come in any order, each of them once at most.
"
Class {
	#name : 'XSAll',
	#superclass : 'XSModelGroup',
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSAll >> kind [

	^ 'all'
]

{ #category : 'converting' }
XSAll >> termFor: aParticle withSmallCounts: aBoolean [
	"A term with all orders of my particles would be huge. XSAllModel checks me without a term."

	self shouldNotImplement
]
