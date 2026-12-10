use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { while ($n =~ s/^a//) { } $n } } print P->new->m, "\n";
