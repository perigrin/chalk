use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { $n =~ s/a/A/; chop $n; $n } } print P->new->m, "\n";
