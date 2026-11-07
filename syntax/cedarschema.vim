" Cedar human-readable schema — declaration-aware Vim syntax.
" Based on:
"   https://docs.cedarpolicy.com/schema/human-readable-schema-grammar.html
"   cedar-policy/vscode-cedar syntaxes/cedarschema.tmLanguage.json
"
" Goal: declared names and type references use Type (yellow in OneDark),
" keywords purple, attributes/properties distinct, strings green.

if exists('b:current_syntax')
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

syntax case match
syntax sync fromstart
syntax spell notoplevel

" ---------------------------------------------------------------------------
" Lexical
" ---------------------------------------------------------------------------
syntax match cedarSchemaComment "//.*$" contains=@Spell

syntax match cedarSchemaAnnotation /@[_a-zA-Z][_a-zA-Z0-9]*/
      \ nextgroup=cedarSchemaAnnotationArgs skipwhite
syntax region cedarSchemaAnnotationArgs start=/(/ end=/)/ contained
      \ contains=cedarSchemaString keepend

syntax region cedarSchemaString start=/"/ skip=/\\\\\|\\"/ end=/"/
      \ contains=cedarSchemaEscape,cedarSchemaBadEscape
syntax match cedarSchemaEscape /\\\(["\\nrt0]\|x[0-9A-Fa-f]\{2}\|u{[0-9A-Fa-f]\{1,6}}\)/ contained
syntax match cedarSchemaBadEscape /\\./ contained

" ---------------------------------------------------------------------------
" Built-in / extension types
" ---------------------------------------------------------------------------
syntax keyword cedarSchemaBuiltinType Bool Boolean Long String Record Entity Extension Set
      \ ipaddr decimal datetime duration

" ---------------------------------------------------------------------------
" namespace N::M { ... }
" ---------------------------------------------------------------------------
syntax match cedarSchemaNamespaceKw /\<namespace\>/
      \ nextgroup=cedarSchemaNamespaceName skipwhite skipempty
syntax match cedarSchemaNamespaceName
      \ /\<[_a-zA-Z][_a-zA-Z0-9]*\(::[_a-zA-Z][_a-zA-Z0-9]*\)*\>/
      \ contained

" ---------------------------------------------------------------------------
" entity / action / type / external entity declarations
" Declared Idents are Type (yellow):  entity User;  action view appliesTo ...
" ---------------------------------------------------------------------------
syntax match cedarSchemaExternalKw /\<external\>/
      \ nextgroup=cedarSchemaEntityKw skipwhite skipempty

syntax match cedarSchemaEntityKw /\<entity\>/
      \ nextgroup=cedarSchemaDeclName skipwhite skipempty

syntax match cedarSchemaActionKw /\<action\>/
      \ nextgroup=cedarSchemaDeclName skipwhite skipempty

syntax match cedarSchemaTypeKw /\<type\>/
      \ nextgroup=cedarSchemaDeclName skipwhite skipempty

" First / subsequent declared name in Idents list
syntax match cedarSchemaDeclName /\<[_a-zA-Z][_a-zA-Z0-9]*\>/ contained
      \ nextgroup=cedarSchemaNameComma,cedarSchemaAfterDecl skipwhite skipempty

syntax match cedarSchemaNameComma /,/ contained
      \ nextgroup=cedarSchemaDeclName skipwhite skipempty

" What may follow a finished name-list
syntax cluster cedarSchemaAfterDecl contains=
      \ cedarSchemaInKw,cedarSchemaEnumKw,cedarSchemaAppliesKw,
      \ cedarSchemaTagsKw,cedarSchemaAssign,cedarSchemaRecStart,cedarSchemaSemi

syntax match cedarSchemaAfterDecl // contained transparent
      \ nextgroup=@cedarSchemaAfterDecl skipwhite skipempty

" ---------------------------------------------------------------------------
" in EntOrTyps   |   in Type   |   in [A, B::C]
" ---------------------------------------------------------------------------
syntax match cedarSchemaInKw /\<in\>/
      \ nextgroup=cedarSchemaTypeRef,cedarSchemaTypeList skipwhite skipempty

syntax match cedarSchemaEnumKw /\<enum\>/
      \ nextgroup=cedarSchemaEnumList skipwhite skipempty

syntax match cedarSchemaAppliesKw /\<appliesTo\>/
      \ nextgroup=cedarSchemaAppliesBlock skipwhite skipempty

syntax match cedarSchemaTagsKw /\<tags\>/
      \ nextgroup=cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaBuiltinType skipwhite skipempty

syntax match cedarSchemaAssign /=/
      \ nextgroup=cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaRecStart,cedarSchemaBuiltinType
      \ skipwhite skipempty

" ---------------------------------------------------------------------------
" Type references (User, Photo, Role, A::B) — always Type/yellow
" ---------------------------------------------------------------------------
syntax match cedarSchemaTypeRef
      \ /\<[_a-zA-Z][_a-zA-Z0-9]*\(::[_a-zA-Z][_a-zA-Z0-9]*\)*\>/
      \ contained
      \ nextgroup=cedarSchemaTypeParam,cedarSchemaSemi,cedarSchemaComma,cedarSchemaInKw,cedarSchemaTagsKw,cedarSchemaAppliesKw
      \ skipwhite

" Set < Type >  /  generic-looking params
syntax region cedarSchemaTypeParam matchgroup=cedarSchemaDelimiter
      \ start=/</ end=/>/ contained
      \ contains=cedarSchemaBuiltinType,cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaComma

syntax region cedarSchemaTypeList matchgroup=cedarSchemaDelimiter
      \ start=/\[/ end=/\]/
      \ contains=cedarSchemaBuiltinType,cedarSchemaTypeRef,cedarSchemaString,cedarSchemaComma,cedarSchemaComment
      \ nextgroup=cedarSchemaAppliesKw,cedarSchemaTagsKw,cedarSchemaRecStart,cedarSchemaAssign,cedarSchemaSemi,cedarSchemaInKw
      \ skipwhite skipempty

syntax region cedarSchemaEnumList matchgroup=cedarSchemaDelimiter
      \ start=/\[/ end=/\]/ contained
      \ contains=cedarSchemaString,cedarSchemaComma,cedarSchemaComment
      \ nextgroup=cedarSchemaSemi skipwhite

" Record / appliesTo bodies
syntax region cedarSchemaRecStart matchgroup=cedarSchemaDelimiter
      \ start=/{/ end=/}/
      \ contains=
      \   cedarSchemaComment,cedarSchemaAnnotation,
      \   cedarSchemaAttrName,cedarSchemaQuotedAttr,
      \   cedarSchemaColon,cedarSchemaOptional,
      \   cedarSchemaBuiltinType,cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaTypeParam,
      \   cedarSchemaAppliesField,cedarSchemaString,
      \   cedarSchemaComma,cedarSchemaSemi,cedarSchemaRecStart
      \ nextgroup=cedarSchemaTagsKw,cedarSchemaSemi,cedarSchemaAppliesKw
      \ skipwhite skipempty

syntax region cedarSchemaAppliesBlock matchgroup=cedarSchemaDelimiter
      \ start=/{/ end=/}/ contained
      \ contains=
      \   cedarSchemaComment,cedarSchemaAnnotation,
      \   cedarSchemaAppliesField,cedarSchemaColon,cedarSchemaOptional,
      \   cedarSchemaBuiltinType,cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaTypeParam,
      \   cedarSchemaString,cedarSchemaComma,cedarSchemaSemi,cedarSchemaRecStart
      \ nextgroup=cedarSchemaSemi skipwhite

" appliesTo fields
syntax keyword cedarSchemaAppliesField principal resource context contained
      \ nextgroup=cedarSchemaOptional,cedarSchemaColon skipwhite

" Attribute name before : or ?:
syntax match cedarSchemaAttrName
      \ /\<[_a-zA-Z][_a-zA-Z0-9]*\>\ze\s*?\?:/
      \ nextgroup=cedarSchemaOptional,cedarSchemaColon skipwhite
syntax match cedarSchemaQuotedAttr
      \ /"\%([^"\\]\|\\.\)*"\ze\s*?\?:/
      \ nextgroup=cedarSchemaOptional,cedarSchemaColon skipwhite

syntax match cedarSchemaOptional /?/ contained nextgroup=cedarSchemaColon skipwhite
syntax match cedarSchemaColon /:/ contained
      \ nextgroup=cedarSchemaBuiltinType,cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaRecStart
      \ skipwhite skipempty

syntax match cedarSchemaComma /,/
syntax match cedarSchemaSemi /;/
syntax match cedarSchemaDelimiter /[\[\]()]/

" ---------------------------------------------------------------------------
" Top-level: also allow common follows without going through contained-only paths
" (e.g. `in Role` after entity name already consumed via nextgroup)
" ---------------------------------------------------------------------------
" Bare type refs in brackets already covered. Re-match common keywords at top level
" so nested / recovered parses still work.
syntax match cedarSchemaInKwTop /\<in\>/
      \ nextgroup=cedarSchemaTypeRef,cedarSchemaTypeList skipwhite skipempty
syntax match cedarSchemaAppliesKwTop /\<appliesTo\>/
      \ nextgroup=cedarSchemaAppliesBlock skipwhite skipempty
syntax match cedarSchemaEnumKwTop /\<enum\>/
      \ nextgroup=cedarSchemaEnumList skipwhite skipempty
syntax match cedarSchemaTagsKwTop /\<tags\>/
      \ nextgroup=cedarSchemaTypeRef,cedarSchemaTypeList,cedarSchemaBuiltinType skipwhite skipempty

" ---------------------------------------------------------------------------
" Highlights — DeclName/TypeRef → Type (yellow in OneDark / OneDarkPro)
" ---------------------------------------------------------------------------
highlight default link cedarSchemaComment Comment
highlight default link cedarSchemaAnnotation PreProc
highlight default link cedarSchemaAnnotationArgs PreProc
highlight default link cedarSchemaString String
highlight default link cedarSchemaEscape SpecialChar
highlight default link cedarSchemaBadEscape Error

highlight default link cedarSchemaNamespaceKw Keyword
highlight default link cedarSchemaNamespaceName Identifier
highlight default link cedarSchemaExternalKw Keyword
highlight default link cedarSchemaEntityKw Keyword
highlight default link cedarSchemaActionKw Keyword
highlight default link cedarSchemaTypeKw Keyword

highlight default link cedarSchemaDeclName Type
highlight default link cedarSchemaBuiltinType Type
highlight default link cedarSchemaTypeRef Type

highlight default link cedarSchemaInKw Keyword
highlight default link cedarSchemaInKwTop Keyword
highlight default link cedarSchemaEnumKw Keyword
highlight default link cedarSchemaEnumKwTop Keyword
highlight default link cedarSchemaAppliesKw Keyword
highlight default link cedarSchemaAppliesKwTop Keyword
highlight default link cedarSchemaTagsKw Keyword
highlight default link cedarSchemaTagsKwTop Keyword

highlight default link cedarSchemaAppliesField Keyword
highlight default link cedarSchemaAttrName Identifier
highlight default link cedarSchemaQuotedAttr Identifier

highlight default link cedarSchemaAssign Operator
highlight default link cedarSchemaOptional Operator
highlight default link cedarSchemaColon Operator
highlight default link cedarSchemaComma Delimiter
highlight default link cedarSchemaSemi Delimiter
highlight default link cedarSchemaDelimiter Delimiter
highlight default link cedarSchemaNameComma Delimiter

let b:current_syntax = 'cedarschema'
let &cpo = s:cpo_save
unlet s:cpo_save
