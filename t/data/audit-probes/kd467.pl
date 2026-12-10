use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { $n =~ s/(\w)/$1$1/g; length $n } } print P->new->m, "\n";
