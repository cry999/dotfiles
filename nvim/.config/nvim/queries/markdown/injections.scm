; extends

; Zenn 形式のコードブロック ```go:path/to/main.go のコロンより前を言語名として使う
(fenced_code_block
  (info_string
    (language) @_lang)
  (#lua-match? @_lang "^[%w_+-]+:")
  (#set-lang-before-colon! @_lang)
  (code_fence_content) @injection.content)
