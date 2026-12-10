use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { sprintf '%s-%s', $n, $n .= 'z' } } print P->new->m, "\n";
