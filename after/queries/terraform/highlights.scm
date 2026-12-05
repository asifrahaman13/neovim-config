; extends
; VS Code / Cursor Terraform roles. Priority stays under LSP semantic tokens (125)
; so terraform-ls wins when it is attached, and these still color the buffer before that.

(body
  (block
    (identifier) @keyword
    (#set! priority 120)))

; resource/data/ephemeral "type" "name"
(block
  (identifier) @_kind
  (#any-of? @_kind "resource" "data" "ephemeral")
  (string_lit
    (template_literal) @type)
  (string_lit
    (template_literal) @label)
  (#set! priority 122))

; variable/output/module/provider "name"
(block
  (identifier) @_kind
  (#any-of? @_kind "variable" "output" "module" "provider")
  (string_lit
    (template_literal) @label)
  (#set! priority 122))

; provisioner "local-exec", backend "s3"
(block
  (identifier) @_kind
  (#any-of? @_kind "provisioner" "backend")
  (string_lit
    (template_literal) @type)
  (#set! priority 122))

(attribute
  (identifier) @property
  (#set! priority 120))

(object_elem
  key: (expression
    (variable_expr
      (identifier) @property))
  (#set! priority 120))

(function_call
  (identifier) @function.call
  (#set! priority 120))

(expression
  (variable_expr
    (identifier) @keyword.directive
    (#any-of? @keyword.directive "var" "local" "module" "data" "path" "self" "each" "count" "terraform"))
  (#set! priority 126))

; data.TYPE.name — type label stays a type, not a property
(expression
  (variable_expr
    (identifier) @_data
    (#eq? @_data "data"))
  (get_attr
    (identifier) @type)
  (get_attr
    (identifier) @property)
  (#set! priority 128))

; aws_s3_bucket.example.attr
(expression
  (variable_expr
    (identifier) @type)
  (get_attr
    (identifier) @property)
  (#set! priority 121))

[
  "="
  ":"
] @operator
(#set! priority 110)
