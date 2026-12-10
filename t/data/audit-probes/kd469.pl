use v5.38; use experimental 'class'; class P { field $n = 'a b'; method m { $n =~ s/\s+//g while $n =~ /\s/; $n } } print P->new->m, "\n";
