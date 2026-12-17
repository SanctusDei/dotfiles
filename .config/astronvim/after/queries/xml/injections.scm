; extends

((element
   (STag (Name) @_tag)
   (content
     [(CharData) @injection.content (CDSect (CData) @injection.content)]))
 (#any-of? @_tag "select" "insert" "update" "delete" "sql" "if" "foreach" "trim" "where" "set" "when" "otherwise")
 (#set! injection.language "sql"))
