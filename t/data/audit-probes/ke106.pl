use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my @o = map { $_ =~ tr/a/A/; $n } $n; "@o $n" } } print P->new->m, "\n";
