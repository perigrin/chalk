use v5.38; use experimental 'class'; sub f { $_[0] .= 'z' } class P { field $n = 'ab'; method m { main::f($n); $n } } print P->new->m, "\n";
