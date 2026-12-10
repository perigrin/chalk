use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { for (1 .. 2) { $n =~ s/^(.)/$1$1/; next if 1 } $n } } print P->new->m, "\n";
