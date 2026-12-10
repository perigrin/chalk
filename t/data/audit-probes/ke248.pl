use v5.38; use experimental 'class'; class P { field $n = 'zz'; method m { my $o = $n++; "$o $n" } } print P->new->m, "\n";
