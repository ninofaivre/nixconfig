;; extends

; strings following mkLuaInline are lua
(
  (apply_expression
    function: (_) @_func
    argument: [
      (string_expression (string_fragment) @injection.content)
      (indented_string_expression (string_fragment) @injection.content)
    ]
  )
  (#match? @_func "(mkLuaInline|^raw)$")
  (#set! injection.language "lua")
  (#set! injection.combined)
)

; literalCode "lang" "to be formatted by treesitter"
(
  (apply_expression
    function: (apply_expression
      function: (_) @_func
      argument: (string_expression (string_fragment) @injection.language)
    )
    argument: [
      (string_expression (string_fragment) @injection.content)
      (indented_string_expression (string_fragment) @injection.content)
    ]
  )
  (#match? @_func "literalCode$")
  (#set! injection.combined)
)
