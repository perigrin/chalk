use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { ($n) = ('cd'); $n =~ s/c/C/; $n } } print P->new->m, "\n";
