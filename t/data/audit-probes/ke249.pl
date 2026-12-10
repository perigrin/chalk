use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my @l = ($n, $n); $l[0] .= 'z'; "@l $n" } } print P->new->m, "\n";
