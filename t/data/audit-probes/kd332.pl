use v5.38; use experimental 'class'; sub g { $_[0] .= 'z' } class P { field $n; method m ($v) { main::g($n = $v); $n } } print P->new->m('ab'), "\n";
