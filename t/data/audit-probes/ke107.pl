use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my @o = map { s/a/A/r } $n; "@o $n" } } print P->new->m, "\n";
