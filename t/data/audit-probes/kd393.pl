use v5.38; use experimental 'class'; class P { field $n; method m ($v) { if (($n = $v) =~ /a/) { return "y $n" } "n" } } print P->new->m('ab'), "\n";
