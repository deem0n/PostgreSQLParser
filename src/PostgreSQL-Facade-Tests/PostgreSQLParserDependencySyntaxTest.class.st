"
Regression tests for source constructs that must retain their dependent expressions and queries.
"
Class {
	#name : #PostgreSQLParserDependencySyntaxTest,
	#superclass : #TestCase,
	#category : #'PostgreSQL-Facade-Tests'
}

{ #category : #helpers }
PostgreSQLParserDependencySyntaxTest >> nodesIn: aNode ofClass: aClass [
	| nodes visit |
	nodes := OrderedCollection new.
	visit := [ :node |
		(node isKindOf: aClass) ifTrue: [ nodes add: node ].
		node children do: visit ].
	visit value: aNode.
	^ nodes
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testArrayElementsAndSubqueryRemainChildren [
	| body arrays |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT ARRAY[app.lookup(1), 2]::integer[], ARRAY(SELECT id FROM app.items);'.
	arrays := self nodesIn: body ofClass: PSQLASTArrayConstructor.
	self assert: arrays size equals: 2.
	self assert: arrays first items first class equals: PSQLASTFunctionCall.
	self assert: arrays second items first class equals: PSQLASTSelectQuery.
	self assert: (self nodesIn: body ofClass: PSQLASTBinaryOperator) first right identifier equals: 'integer[]'
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testCommentRemovalPreservesQuotedTextAndPositions [
	| source result |
	source := 'SELECT ''--inside'', $q$/*inside*/$q$, "--column" /* comment */ FROM app.items;'.
	result := PostgreSQLParser removeCommentsFrom: source.
	self assert: result size equals: source size.
	self assert: (result includesSubstring: '''--inside''').
	self assert: (result includesSubstring: '$q$/*inside*/$q$').
	self assert: (result includesSubstring: '"--column"').
	self deny: (result includesSubstring: '/* comment */')
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testDataModifyingCTEReturningPreservesExpressions [
	| body query returning |
	body := PostgreSQLParser parseSQLFunctionBody: 'WITH changed AS (DELETE FROM app.items RETURNING app.audit(id) AS audited) SELECT * FROM changed;'.
	query := body statements first withClause queries first.
	self assert: query class equals: PSQLASTDeleteQuery.
	self assert: query alias identifier identifier equals: 'changed'.
	returning := (self nodesIn: body ofClass: PSQLASTReturningClause) first.
	self assert: returning returnedList first class equals: PSQLASTAliasDefinition.
	self assert: (self nodesIn: returning ofClass: PSQLASTFunctionCall) size equals: 1
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testDollarQuotedLiteralPreservesOtherDelimitersAndComments [
	| body literal |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT app.build($query$SELECT * FROM %I WHERE note = $inner$x$inner$ -- text$query$);'.
	literal := (self nodesIn: body ofClass: PSQLASTStringConstant) first.
	self assert: literal content equals: 'SELECT * FROM %I WHERE note = $inner$x$inner$ -- text'.
	self assert: literal sourceCode equals: body sourceCode
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testDynamicSQLBindParameterAndConcatenation [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT app.lookup($1), ''SELECT * FROM app.'' || ''items'';'.
	self assert: (self nodesIn: body ofClass: PSQLPlpgSQLASTPositionalParameter) first index equals: 1.
	self assert: (self nodesIn: body ofClass: PSQLASTBinaryOperator) first operator equals: '||'
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testEmptyDollarQuotedString [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT $$$$;'.
	self assert: (self nodesIn: body ofClass: PSQLASTStringConstant) first content isEmpty
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testHavingAndOffsetFunctionCalls [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT id FROM orders GROUP BY id HAVING id > threshold() OFFSET threshold();'.
	self assert: (self nodesIn: body ofClass: PSQLASTFunctionCall) size equals: 2.
	self assert: body statements first offsetClause offset class equals: PSQLASTFunctionCall
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testMaterializedAndRecursiveCTEs [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'WITH RECURSIVE seed(id) AS NOT MATERIALIZED (SELECT id FROM app.items), q AS MATERIALIZED (SELECT id FROM seed) SELECT * FROM q;'.
	self assert: body statements first withClause isRecursive.
	self assert: body statements first withClause queries size equals: 2.
	self assert: body statements first withClause queries first alias columnAliases first identifier equals: 'id'
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testNamedArgumentArrowPreservesCall [
	| call |
	call := PSQLExpressionASTBuilder parse: 'app.lookup(key => app.current_key())'.
	self assert: call class equals: PSQLASTFunctionCall.
	self assert: call argumentsDictionary size equals: 1.
	self assert: call argumentsDictionary values first class equals: PSQLASTFunctionCall
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testNestedAndEmptyArrayConstructors [
	| body arrays |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT ARRAY[[1,2],[3,4]], ARRAY[]::pg_catalog.int4[];'.
	arrays := self nodesIn: body ofClass: PSQLASTArrayConstructor.
	self assert: arrays size equals: 4.
	self assert: arrays first items size equals: 2.
	self assert: arrays last items isEmpty
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testSearchedCaseWithoutElse [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT CASE WHEN app.allowed() THEN app.value() END;'.
	self assert: (self nodesIn: body ofClass: PSQLASTConditionalExpression) first elseExpression isNil.
	self assert: (self nodesIn: body ofClass: PSQLASTFunctionCall) size equals: 2
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testSimpleCasePreservesOperandAndOptionalElse [
	| body expression |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT case app.kind() when 1 then app.first_value() else app.other_value() end;'.
	expression := (self nodesIn: body ofClass: PSQLASTCaseExpression) first.
	self assert: expression expression class equals: PSQLASTFunctionCall.
	self assert: (self nodesIn: expression ofClass: PSQLASTFunctionCall) size equals: 3.
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT CASE app.kind() WHEN 1 THEN app.first_value() END;'.
	self assert: (self nodesIn: body ofClass: PSQLASTCaseExpression) first elseExpression isNil
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testUnmatchedDollarDelimiterFails [
	self should: [ PostgreSQLParser parseSQLFunctionBody: 'SELECT $left$text$right$;' ] raise: PSQLParseError
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testEscapeStringCharacterForms [
	| literal |
	literal := PSQLTokenASTBuilder new stringConstant end parse: 'E''\x41\101\u0042\U00000043\n\t\\'''''''.
	self assert: literal class equals: PSQLASTStringConstant.
	self assert: literal content equals: 'AABC' , Character lf asString , Character tab asString , '\'''
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testEscapeStringContentForDynamicSQL [
	| body literal |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT E''SELECT * FROM app.items WHERE note = \''quoted\'' -- literal'';'.
	literal := (self nodesIn: body ofClass: PSQLASTStringConstant) first.
	self assert: literal content equals: 'SELECT * FROM app.items WHERE note = ''quoted'' -- literal'
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testRawDollarDelimiterTakesPrecedenceOverLegacyMarker [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT $q$contains $ q$ text$q$;'.
	self assert: (self nodesIn: body ofClass: PSQLASTStringConstant) first content equals: 'contains $ q$ text'
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testBooleanAndBetweenOperatorText [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT enabled IS NOT FALSE, id NOT BETWEEN 1 AND 5 FROM app.items;'.
	self assert: (self nodesIn: body ofClass: PSQLASTPostfixOperator) first operator equals: 'IS NOT FALSE'.
	self assert: (((self nodesIn: body ofClass: PSQLASTBinaryOperator) collect: #operator) includes: 'NOT BETWEEN')
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testConflictTargetAndPredicateRemainTraversable [
	| body conflict |
	body := PostgreSQLParser parseSQLFunctionBody: 'INSERT INTO app.items(id, kind) VALUES (1, 2) ON CONFLICT (id, kind) WHERE app.allowed(id) DO UPDATE SET kind = app.next_kind() RETURNING id;'.
	conflict := body statements first onConflictClause.
	self assert: conflict target size equals: 3.
	self assert: (self nodesIn: conflict ofClass: PSQLASTFunctionCall) size equals: 2.
	body := PostgreSQLParser parseSQLFunctionBody: 'INSERT INTO app.items(id) VALUES (1) ON CONFLICT ON CONSTRAINT items_pk DO NOTHING;'.
	self assert: body statements first onConflictClause target identifier equals: 'items_pk'
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testDistinctComparisonOperatorHasTraversableChildren [
	| body operators |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT id IS NOT DISTINCT FROM app.lookup(), id IS DISTINCT FROM 1 FROM app.items;'.
	operators := self nodesIn: body ofClass: PSQLASTBinaryOperator.
	self assert: operators first operator equals: 'IS NOT DISTINCT FROM'.
	self assert: operators second operator equals: 'IS DISTINCT FROM'.
	self assert: (self nodesIn: body ofClass: PSQLASTFunctionCall) size equals: 1
]

{ #category : #tests }
PostgreSQLParserDependencySyntaxTest >> testKeywordAliasesAndQualifiedFields [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT app.lookup() AS replace, t.query FROM app.items t;'.
	self assert: body statements first columnsAndAliasesSelected first alias identifier equals: 'replace'.
	self assert: body statements first columnsAndAliasesSelected second attributeIdentifier identifier equals: 'query'
]
