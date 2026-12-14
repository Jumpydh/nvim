; extends

; Identify Angular Signal primitives
; (call_expression
;   function: (identifier) @variable.angular.signal
;   (#any-of? @variable.angular.signal "signal" "computed" "input" "model" "viewChild" "viewChildren" "contentChild" "contentChildren"))

; Capture property names assigned to Angular signals
; (public_field_definition
;   name: (property_identifier) @property.angular.signal
;   value: (call_expression
;     function: (identifier) @_sig_func
;     (#any-of? @_sig_func "signal" "computed" "input" "model" "viewChild" "contentChild")))

; Optional: Highlight the property being assigned the signal
; (public_field_definition
;   name: (property_identifier) @property.angular.signal
;   value: (call_expression
;     function: (identifier) @_sig_func
;     (#any-of? @_sig_func "signal" "computed" "input" "model" "viewChild" "contentChild")))
