"
I build AST nodes from some of the PostgreSQL tokens.
"
Class {
	#name : #PSQLTokenASTBuilder,
	#superclass : #PSQLTokenizer,
	#category : #'PostgreSQL-AST-Builder'
}

{ #category : #accessing }
PSQLTokenASTBuilder >> asterik [
	^ super asterik psqlASTBuild: [ :tokens |
		PSQLASTWildCard new ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> escapeStringConstant [
	^ super escapeStringConstant psqlASTBuild: [ :tokens |
		PSQLASTStringConstant new
			content: (self decodeEscapeString: (String newFrom: tokens third flattened));
			yourself ]
]

{ #category : #helpers }
PSQLTokenASTBuilder >> identifier [
	^ super identifier psqlASTBuild: [ :tokens | 
		PSQLASTIdentifier new
			identifier: tokens second;
			yourself ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> identifierOrKeyword [
	^ super identifierOrKeyword psqlASTBuild: [ :tokens | String newFrom: tokens flattened ]
]

{ #category : #helpers }
PSQLTokenASTBuilder >> identifierWithOptionalFieldAccess [
	^ super identifierWithOptionalFieldAccess psqlASTBuild: [ :tokens |
		tokens second
			ifNil: [ tokens first ]
			ifNotNil: [ 
				PSQLASTAttributeAccess new
					accessed: tokens first;
					attributeIdentifier: tokens second second;
					yourself ] ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> numericConstant [
	^ super numericConstant psqlASTBuild: [ :tokens |
		PSQLASTNumericConstant new
			content: (String newFrom: (tokens flattened reject: #isNil));
			yourself ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> operator [
	^ super operator ==> [ :tokens |
		String newFrom: tokens ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> positionalParameter [
	^ super positionalParameter psqlASTBuild: [ :tokens | 
		PSQLPlpgSQLASTPositionalParameter new
			index: (String newFrom: tokens second) asNumber;
			yourself ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> simpleStringConstant [
	^ super simpleStringConstant psqlASTBuild: [ :tokens |
		PSQLASTStringConstant new
			content: (String newFrom: tokens flattened allButFirst allButLast);
			yourself ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> stringConstantBackslashSimpleQuote [
	^ super stringConstantBackslashSimpleQuote ==> [ :tokens | $' ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> stringConstantTwoSimpleQuotes [
	^ super stringConstantTwoSimpleQuotes
			==> [ :tokens | $' ]
]

{ #category : #accessing }
PSQLTokenASTBuilder >> dollarQuotedStringConstant [
	^ super dollarQuotedStringConstant psqlASTBuild: [ :tokens |
		PSQLASTStringConstant new content: tokens second; yourself ]
]

{ #category : #private }
PSQLTokenASTBuilder >> decodeEscapeString: aString [
	| input |
	input := aString readStream.
	^ String streamContents: [ :output |
		[ input atEnd ] whileFalse: [ | character |
			character := input next.
			character = $\
				ifTrue: [ output nextPut: (self readEscapedCharacterFrom: input) ]
				ifFalse: [
					(character = $' and: [ input peek = $' ]) ifTrue: [ input next ].
					output nextPut: character ] ] ]
]

{ #category : #private }
PSQLTokenASTBuilder >> readEscapedCharacterFrom: input [
	| character digits limit radix |
	character := input next.
	character = $n ifTrue: [ ^ Character lf ].
	character = $r ifTrue: [ ^ Character cr ].
	character = $t ifTrue: [ ^ Character tab ].
	character = $b ifTrue: [ ^ Character backspace ].
	character = $f ifTrue: [ ^ Character newPage ].
	('01234567' includes: character)
		ifTrue: [ radix := 8. limit := 2. digits := character asString ]
		ifFalse: [
			('xuU' includes: character) ifFalse: [ ^ character ].
			radix := 16.
			limit := character = $x ifTrue: [ 2 ] ifFalse: [ character = $u ifTrue: [ 4 ] ifFalse: [ 8 ] ].
			digits := '' ].
	limit timesRepeat: [
		(input atEnd not and: [ input peek digitValue between: 0 and: radix - 1 ])
			ifTrue: [ digits := digits , input next asString ] ].
	digits ifEmpty: [ ^ character ].
	^ (Integer readFrom: digits readStream base: radix) asCharacter
]

{ #category : #helpers }
PSQLTokenASTBuilder >> fieldIdentifier [
	^ super fieldIdentifier psqlASTBuild: [ :token |
		PSQLASTIdentifier identifier: token ]
]
