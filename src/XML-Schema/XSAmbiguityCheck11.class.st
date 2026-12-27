"
I look for ambiguity in a content model by the rule of version 1.1. An element and a wildcard may allow the same name, because the element comes first.

	(XSAmbiguityCheck11 on: type particle) problem.
"
Class {
	#name : 'XSAmbiguityCheck11',
	#superclass : 'XSAmbiguityCheck',
	#category : 'XML-Schema-Checking',
	#package : 'XML-Schema',
	#tag : 'Checking'
}

{ #category : 'private' }
XSAmbiguityCheck11 >> problemAmong: aCollection [
	"Answer a problem when two element declarations or two wildcards allow the same element."

	| names wildcards |
	names := Set new.
	wildcards := OrderedCollection new.
	aCollection do: [ :leaf |
			| term |
			term := leaf symbol term.
			term kind = 'any'
				ifTrue: [
						(wildcards anySatisfy: [ :each | each constraint overlaps: term constraint ]) ifTrue: [
							^ XSProblem rule: 'cos-nonambig' reason: 'Two wildcards allow the same element at one place' ].
						wildcards add: term ]
				ifFalse: [
						term names do: [ :name |
								(names includes: name) ifTrue: [ ^ self problemWith: name ].
								names add: name ] ] ].
	^ nil
]
