"
I say from which namespaces a wildcard takes names. I am a set of namespaces, or all namespaces outside a set. The empty string stands for names without a namespace.

	XSNamespaceConstraint any.
	(XSNamespaceConstraint other: 'urn:mine') allows: 'urn:yours'. ""true""

The standard knows three forms: any, not and one value, and a set. The form ""not"" never allows a name without a namespace. So ""not urn:mine"" is all namespaces outside of {urn:mine, no namespace}, and the algebra of sets gives union and intersection.
"
Class {
	#name : 'XSNamespaceConstraint',
	#superclass : 'Object',
	#instVars : [
		'namespaces',
		'isComplement'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSNamespaceConstraint class >> allBut: aCollection [
	"Answer the constraint that allows every namespace but those of aCollection."

	^ self new setNamespaces: aCollection isComplement: true
]

{ #category : 'instance creation' }
XSNamespaceConstraint class >> any [
	"Answer the constraint that allows every namespace."

	^ self new setNamespaces: #(  ) isComplement: true
]

{ #category : 'instance creation' }
XSNamespaceConstraint class >> of: aCollection [
	"Answer the constraint that allows the namespaces of aCollection."

	^ self new setNamespaces: aCollection isComplement: false
]

{ #category : 'instance creation' }
XSNamespaceConstraint class >> other: aString [
	"Answer the constraint ##other of a schema with the target namespace aString: every namespace but this one, and no name without a namespace."

	^ self new
		  setNamespaces: {
				  aString.
				  '' }
		  isComplement: true
]

{ #category : 'comparing' }
XSNamespaceConstraint >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class == anObject class and: [ isComplement = anObject isComplement and: [ namespaces = anObject namespaces ] ]
]

{ #category : 'testing' }
XSNamespaceConstraint >> allows: aString [
	"Answer whether names of the namespace aString are allowed. The empty string stands for no namespace."

	^ (namespaces includes: aString) ~= isComplement
]

{ #category : 'testing' }
XSNamespaceConstraint >> allowsName: anXSName [

	^ self allows: anXSName namespace
]

{ #category : 'accessing' }
XSNamespaceConstraint >> disallowedNames [
	"The names that I refuse although I allow their namespace."

	^ #(  )
]

{ #category : 'comparing' }
XSNamespaceConstraint >> hash [

	^ namespaces hash bitXor: isComplement hash
]

{ #category : 'operations' }
XSNamespaceConstraint >> intersectionWith: aConstraint [

	isComplement ifFalse: [ ^ self class of: (namespaces select: [ :each | aConstraint allows: each ]) ].
	aConstraint isComplement ifFalse: [ ^ aConstraint intersectionWith: self ].
	^ self class new setNamespaces: (namespaces union: aConstraint namespaces) isComplement: true
]

{ #category : 'testing' }
XSNamespaceConstraint >> isAny [

	^ isComplement and: [ namespaces isEmpty ]
]

{ #category : 'testing' }
XSNamespaceConstraint >> isComplement [

	^ isComplement
]

{ #category : 'testing' }
XSNamespaceConstraint >> isExpressible [
	"Answer whether I have one of the three forms of the standard. A union or an intersection can have none of them."

	^ isComplement not or: [ namespaces isEmpty or: [ namespaces size <= 2 and: [ namespaces includes: '' ] ] ]
]

{ #category : 'testing' }
XSNamespaceConstraint >> isSubsetOf: aConstraint [
	"Follow the rule cos-ns-subset. A constraint of the form not is a subset of the same constraint only."

	aConstraint isAny ifTrue: [ ^ true ].
	isComplement ifTrue: [ ^ self = aConstraint ].
	^ namespaces allSatisfy: [ :each | aConstraint allows: each ]
]

{ #category : 'testing' }
XSNamespaceConstraint >> isWithoutDefined [
	"Answer whether I refuse all names that the schema declares."

	^ false
]

{ #category : 'testing' }
XSNamespaceConstraint >> isWithoutSiblings [
	"Answer whether I refuse the names of the elements in my content model."

	^ false
]

{ #category : 'accessing' }
XSNamespaceConstraint >> label [
	"Say in words what I allow."

	| names |
	self isAny ifTrue: [ ^ 'any namespace' ].
	names := (namespaces collect: [ :each | each ifEmpty: [ 'no namespace' ] ] as: OrderedCollection) sort joinUsing: ', '.
	^ isComplement
		  ifTrue: [ 'any namespace but ' , names ]
		  ifFalse: [ names ifEmpty: [ 'nothing' ] ]
]

{ #category : 'accessing' }
XSNamespaceConstraint >> namespaces [
	"The namespaces that I allow, or those that I forbid when I am a complement."

	^ namespaces
]

{ #category : 'testing' }
XSNamespaceConstraint >> overlaps: aConstraint [
	"Answer whether there is a namespace that both of us allow."

	| both |
	both := self intersectionWith: aConstraint.
	^ both isComplement or: [ both namespaces isNotEmpty ]
]

{ #category : 'printing' }
XSNamespaceConstraint >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self label;
		nextPut: $)
]

{ #category : 'initialization' }
XSNamespaceConstraint >> setNamespaces: aCollection isComplement: aBoolean [

	namespaces := aCollection asSet.
	isComplement := aBoolean
]

{ #category : 'operations' }
XSNamespaceConstraint >> unionWith: aConstraint [

	isComplement ifFalse: [
			^ aConstraint isComplement
				  ifTrue: [ aConstraint unionWith: self ]
				  ifFalse: [ self class of: (namespaces union: aConstraint namespaces) ] ].
	^ self class new
		  setNamespaces: (aConstraint isComplement
				   ifTrue: [ namespaces intersection: aConstraint namespaces ]
				   ifFalse: [ namespaces difference: aConstraint namespaces ])
		  isComplement: true
]
