# In the inspector

The group `Tools` adds pages to the inspector of Pharo. The default group has them too.

## A report

Inspect the answer of `validate:`, `validateFile:` or `validateTree:`. The page **Errors** has all errors in a table. Below it is the text around the selected error, with the places of the errors in colour.

![A report with six errors, and the text of the document below them](report.png)

For a large document the page shows only the part around the selected error. A report of a tree has no text, because a tree does not know its lines.

An `XSInvalidSchema` has the same page, for the errors of a schema.

## A schema

The page **Elements** shows the elements of a schema as a tree: attributes, groups and elements in them, how often each one can occur, its type and its default or fixed value. A type that contains itself is no problem, since the tree opens step by step. The page **Types** shows the named types with their base types and facets. In version 1.1 the pages also show type alternatives, assertions and open content.

![The element order of a schema, with its attributes and its content](schema.png)
