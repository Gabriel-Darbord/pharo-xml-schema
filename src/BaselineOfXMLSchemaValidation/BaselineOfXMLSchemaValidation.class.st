"
I load the validation of XML documents against W3C XML Schemas.

Groups:
- Core: the validator, for a program.
- Tools: Core, and the pages of the inspector.
- Tests: Tools, and the SUnit tests.
- Suite: Core, and the program that runs the test suite of the W3C.
- default: Tools and Tests.
"
Class {
	#name : 'BaselineOfXMLSchemaValidation',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfXMLSchemaValidation',
	#package : 'BaselineOfXMLSchemaValidation'
}

{ #category : 'baselines' }
BaselineOfXMLSchemaValidation >> baseline: spec [

	<baseline>
	spec for: #common do: [
			self xmlParser: spec.
			spec
				package: 'XML-Schema' with: [ spec requires: #( 'XMLParser' ) ];
				package: 'XML-Schema-Tools' with: [ spec requires: #( 'XML-Schema' ) ];
				package: 'XML-Schema-Suite' with: [ spec requires: #( 'XML-Schema' ) ];
				package: 'XML-Schema-Tests' with: [ spec requires: #( 'XML-Schema-Tools' ) ];
				group: 'Core' with: #( 'XML-Schema' );
				group: 'Tools' with: #( 'Core' 'XML-Schema-Tools' );
				group: 'Suite' with: #( 'Core' 'XML-Schema-Suite' );
				group: 'Tests' with: #( 'Tools' 'XML-Schema-Tests' );
				group: 'default' with: #( 'Tests' ) ]
]

{ #category : 'baselines' }
BaselineOfXMLSchemaValidation >> xmlParser: spec [

	spec baseline: 'XMLParser' with: [
			spec
				repository: 'github://pharo-contributions/XML-XMLParser:v3.6.3/src';
				loads: #( 'Core' ) ]
]
