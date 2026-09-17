Class {
	#name : #PostgreSQLParserTest,
	#superclass : #TestCase,
	#category : #'PostgreSQL-Facade-Tests'
}

{ #category : #tests }
PostgreSQLParserTest >> testSQLBodyRetainsOffsetsAndStringSemicolon [
	| source body |
	source := 'SELECT '';''; SELECT 2;'.
	body := PostgreSQLParser parseSQLFunctionBody: source.
	self assert: body statements size equals: 2.
	self assert: body sourceCode equals: source.
	self assert: body statements second parent identicalTo: body.
	self assert: (source copyFrom: body statements second startPosition to: body statements second endPosition) equals: 'SELECT 2'
]

{ #category : #tests }
PostgreSQLParserTest >> testSQLStandardReturn [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'RETURN $1 + 1;'.
	self assert: body statements size equals: 1.
	self assert: body statements first class equals: PSQLPlpgSQLASTReturnStatement
]

{ #category : #tests }
PostgreSQLParserTest >> testRejectsUnparsedSuffix [
	self should: [ PostgreSQLParser parseSQLFunctionBody: 'SELECT 1; this is not SQL' ] raise: PSQLParseError
]

{ #category : #tests }
PostgreSQLParserTest >> testSQLBodyWithoutTerminator [
	self assert: (PostgreSQLParser parseSQLFunctionBody: 'SELECT 1') statements size equals: 1
]

{ #category : #tests }
PostgreSQLParserTest >> testQualifiedFunctionCall [
	| body |
	body := PostgreSQLParser parseSQLFunctionBody: 'SELECT app.f($1);'.
	self assert: body statements size equals: 1.
	self assert: body statements first children isNotEmpty
]

{ #category : #tests }
PostgreSQLParserTest >> testDefaultAndNotNullDeclaration [
	| declaration |
	declaration := (PostgreSQLParser parseStoredProcedureBody:
		'DECLARE x text NOT NULL DEFAULT ''s''; BEGIN RETURN x; END;') declarations first.
	self assert: declaration type identifier identifier equals: 'text'.
	self assert: declaration isNotNull.
	self assert: declaration defaultExpression isNotNil
]

{ #category : #tests }
PostgreSQLParserTest >> testDynamicExecuteAndCursorArguments [
	| statements cursor |
	statements := (PostgreSQLParser parseStoredProcedureBody:
		'DECLARE c refcursor; BEGIN EXECUTE ''SELECT 1''; OPEN c FOR EXECUTE ''SELECT $1'' USING 42; RETURN c; END;') statements.
	self assert: statements first class equals: PSQLPlpgSQLASTExecuteStatement.
	self assert: statements first usingExpressions isEmpty.
	cursor := statements second.
	self assert: cursor executeStatement isPSQLASTNode.
	self assert: cursor usingExpressions size equals: 1.
	self assert: cursor usingExpressions first parent identicalTo: cursor
]
