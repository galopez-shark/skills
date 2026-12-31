s(){ printf '\n##### %s\n' "$1" >> $OUT; shift; grep -rnE "$@" $SCOPE --include='*.go' 2>/dev/null | grep -v '_test\.go' >> $OUT || true; }

# --- BLOCKERS first: fail fast on the things that must never merge ---
s SQL-INJECTION      'fmt\.(Sprintf|Fprintf)\(.*(SELECT|INSERT|UPDATE|DELETE|FROM|WHERE)|"[^"]*(SELECT|WHERE)[^"]*" *\+|strings\.(Replace|ReplaceAll)\(.*(SELECT|WHERE)'
s SQL-RAW-ESCAPE     'f\.Raw\(|jf\.Raw\(|database\.Raw\(|SetExpr\(|Having\(|MustExpr\(|[.]Expr\(|RawExpression\{|(^|[^A-Za-z0-9_])(Prefix|Suffix|Options)\('
s LOG-PCI            'recover\(\)|\.Interface\(|WithFields\(|Msgf\(.*%[vsq]|(pan|cvv|cvc|expir|cardToken|cardNumber)[A-Za-z_]* *[:=]'
s SECRET-COMPARE -i  '(signature|hmac|digest|api_?key|secret|passw(or)?d|token)[a-z0-9_]*(\(\))? *(==|!=) *([^ n"0-9]|n[^i])|(==|!=) *[a-z0-9_.]*(signature|hmac|digest|api_?key|secret|passw(or)?d|token)[a-z0-9_]*([^a-z0-9_.(]|$)|(bytes\.Equal|EqualFold|DeepEqual)\(.*(signature|hmac|digest|api_?key|secret|passw(or)?d|token)'
s CTX-DETACH         'context\.Background\(\)|context\.TODO\(\)|WithoutCancel\('
s STORED-PROC        'CALL |EXECUTE |BEGIN.*END;|[a-z_]+\.[a-z_]+\.[a-z_]+\('
s REINVENTED-TYPES   'sql\.(DB|Open|Conn)|http\.(Client|Get|Post)\{?|echo\.Context|log\.(Printf|Println)|fmt\.Print'
# Layer boundaries are not a text pattern: the layer is in the file path, the import in its content.
# Check 2 reads the real import graph with `go list`.
s ERR-SWALLOWED      '_ = .*[Ee]rr|_, _ =|catch|recover\(\)'
s ERR-NO-WRAP        'fmt\.Errorf\([^)]*%v[^)]*err'
s LEAK-BODY-ROWS     '\.Do\(|\.Query\(|os\.Open\('
s CONCURRENCY        'go func|make\(chan|sync\.(Mutex|RWMutex|WaitGroup|Map)|time\.(Sleep|Ticker)'
s IDIOM-21A          'panic\(|os\.Exit|log\.Fatal|^func init\(\)|^var [a-z]'

# --- SHOULD-FIX / NIT ---
s BUS-CONTRACT       'Exchange|RoutingKey|QueueName|EventType|AutoAck'
s IDIOM-21B          'make\(chan [^)]*, *[2-9]|interface\{\}|\.\(\*?[A-Za-z]'
s NAMING-SUSPECTS    'type [A-Z][A-Za-z]*(Data|Info|Manager|Helper|Util|Handler2)|func (Get|Do|Process|Handle)[A-Z]'
s TIME-AS-INT        '(Timeout|TTL|Interval|Delay|ExpiresIn) +(int|int64|string)'
