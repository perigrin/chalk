use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my @m = ($n = $v) =~ /(.)(.)/; "@m $n" } } print P->new->m('ab'), "\n";
