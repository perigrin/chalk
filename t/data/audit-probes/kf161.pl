use v5.42; use experimental 'class'; sub g { $_[0] .= '!' } class P { field $n = 'ab'; method m { main::g($n); $n } } print P->new->m, "\n";
