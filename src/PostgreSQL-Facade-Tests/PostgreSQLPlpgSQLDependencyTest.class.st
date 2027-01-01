"
Synthetic regression coverage for dependency-bearing PL/pgSQL statements.
"
Class {
	#name : #PostgreSQLPlpgSQLDependencyTest,
	#superclass : #TestCase,
	#category : #'PostgreSQL-Facade-Tests'
}

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testCallRetainsProcedureAndNestedArguments [
	| ast call |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN CALL app.refresh_cache(app.current_key()); END;'.
	call := ast statements first.
	self assert: call class equals: PSQLPlpgSQLASTCall.
	self assert: call functionCall isFunctionCall.
	self assert: (call depthFirstIterator select: #isFunctionCall) size equals: 2.
	self assert: call functionCall parent identicalTo: call.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testCaseOperandAndBranchesRemainTraversable [
	| source ast statement calls |
	source := 'BEGIN CASE app.status() WHEN app.expected() THEN PERFORM app.run(); ELSE PERFORM app.fallback(); END CASE; END;'.
	ast := PostgreSQLParser parseStoredProcedureBody: source.
	statement := ast statements first.
	self assert: statement class equals: PSQLPlpgSQLASTSearchedCase.
	self assert: statement searchedExpression isFunctionCall.
	calls := statement depthFirstIterator select: #isFunctionCall.
	self assert: calls size equals: 4.
	calls do: [ :call | self assert: call sourceCode equals: source ]
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testCursorExecuteRetainsCommandAndUsingExpressions [
	| ast statement |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN OPEN c FOR EXECUTE format(''SELECT * FROM %I'', ''tasks'') USING app.argument(); END;'.
	statement := ast statements first.
	self assert: statement class equals: PSQLPlpgSQLASTCursorOpenForExecute.
	self assert: statement executeStatement isAggregateFunctionCall.
	self assert: statement usingExpressions size equals: 1.
	self assert: (statement depthFirstIterator select: [ :each | each isFunctionCall or: [ each isAggregateFunctionCall ] ]) size equals: 2.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testExecuteRetainsConcatenationAndFormatArguments [
	| ast statement |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN EXECUTE ''SELECT * FROM '' || format(''%I.%I'', ''app'', ''tasks'') USING app.argument(); END;'.
	statement := ast statements first.
	self assert: statement commandExpression isBinaryOperator.
	self assert: statement commandExpression operator equals: '||'.
	self assert: statement commandExpression right isAggregateFunctionCall.
	self assert: (statement depthFirstIterator select: [ :each | each isFunctionCall or: [ each isAggregateFunctionCall ] ]) size equals: 2.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testIntoTargetDoesNotLoseKeywordPrefix [
	#('table_name' 'temporary_name' 'temp_name' 'unlogged_name') do: [ :name |
		| ast target source |
		source := String streamContents: [ :stream | stream nextPutAll: 'BEGIN SELECT id INTO '; nextPutAll: name; nextPutAll: ' FROM app.tasks; END;' ].
		ast := PostgreSQLParser parseStoredProcedureBody: source.
		target := ast statements first intoClause newTable.
		self assert: target accessed identifier equals: name ]
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testNestedDeclarationBlockRetainsInitializerAndStatements [
	| ast block |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN DECLARE x integer := app.initial_value(); BEGIN PERFORM app.consume(x); END; PERFORM app.finish(); END;'.
	block := ast statements first.
	self assert: block class equals: PSQLPlpgSQLASTBlock.
	self assert: block declarations size equals: 1.
	self assert: ast statements size equals: 2.
	self assert: (ast depthFirstIterator select: #isFunctionCall) size equals: 3.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testNullStatementDoesNotBreakBlockTraversal [
	| ast |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN NULL; PERFORM app.work(); BEGIN NULL; END; EXCEPTION WHEN others THEN NULL; END;'.
	self assert: ast class equals: PSQLASTExceptionHandler.
	self assert: (ast depthFirstIterator select: #isFunctionCall) size equals: 1
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testParenthesizedForQueryRetainsQueryAndBody [
	| ast loop |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN FOR r IN (SELECT app.key(id) FROM app.tasks) LOOP PERFORM app.consume(r.id); END LOOP; END;'.
	loop := ast statements first.
	self assert: loop query class equals: PSQLASTSelectQuery.
	self assert: loop query fromClause items size equals: 1.
	self assert: (loop depthFirstIterator select: #isFunctionCall) size equals: 2.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testPerformPreservesQuotedSemicolonsAndOffsets [
	| source ast perform call |
	source := 'BEGIN PERFORM app.record_event(''a;b''); END;'.
	ast := PostgreSQLParser parseStoredProcedureBody: source.
	perform := ast statements first.
	call := (perform depthFirstIterator select: #isFunctionCall) first.
	self assert: perform code equals: 'app.record_event(''a;b'')'.
	self assert: (source copyFrom: call startPosition to: call endPosition) equals: 'app.record_event(''a;b'')'.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testPerformTraversesCallsAndTables [
	| ast perform calls |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN PERFORM app.refresh_cache(t.id) FROM app.tasks t WHERE app.is_ready(t.id); END;'.
	perform := ast statements first.
	self assert: perform class equals: PSQLPlpgSQLASTPerform.
	self assert: perform query class equals: PSQLASTSelectQuery.
	self assert: perform query fromClause items size equals: 1.
	calls := perform depthFirstIterator select: #isFunctionCall.
	self assert: calls size equals: 2.
	self assert: perform query parent identicalTo: perform.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testReturnNextWithoutExpression [
	| ast statement |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN RETURN NEXT; END;'.
	statement := ast statements first.
	self assert: statement isReturnNext.
	self assert: statement expression isNil.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testReturnQueryExecuteRetainsConcatenation [
	| ast statement |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN RETURN QUERY EXECUTE ''SELECT * FROM app.tasks WHERE id = '' || app.current_id(); END;'.
	statement := ast statements first.
	self assert: statement queryExecute isBinaryOperator.
	self assert: statement queryExecute operator equals: '||'.
	self assert: (statement depthFirstIterator select: #isFunctionCall) size equals: 1.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testReturnQueryExecuteRetainsRuntimeExpression [
	| ast statement |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN RETURN QUERY EXECUTE app.build_query() USING app.argument(); END;'.
	statement := ast statements first.
	self assert: statement isReturnQueryExecute.
	self assert: statement queryExecute isFunctionCall.
	self assert: statement usingExpressions size equals: 1.
	self assert: (statement depthFirstIterator select: #isFunctionCall) size equals: 2.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testTopLevelExceptionRetainsHandlerCalls [
	| ast |
	ast := PostgreSQLParser parseStoredProcedureBody: 'BEGIN PERFORM app.primary_task(); EXCEPTION WHEN unique_violation THEN PERFORM app.recover(); END;'.
	self assert: ast class equals: PSQLASTExceptionHandler.
	self assert: ast exceptionCases size equals: 1.
	self assert: (ast depthFirstIterator select: #isFunctionCall) size equals: 2.
]

{ #category : #tests }
PostgreSQLPlpgSQLDependencyTest >> testUnsupportedStatementDoesNotSilentlyDisappear [
	self should: [ PostgreSQLParser parseStoredProcedureBody: 'BEGIN frobnicate app.tasks; END;' ] raise: PSQLParseError.
]
