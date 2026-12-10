use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { return $n =~ s/a/A/r . "|$n" } } print P->new->m, "\n";
