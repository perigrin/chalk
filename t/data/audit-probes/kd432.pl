use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my ($a) = ($n = $v) =~ /(b)/; "$a $n" } } print P->new->m('ab'), "\n";
