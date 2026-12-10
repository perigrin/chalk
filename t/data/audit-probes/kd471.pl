use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $c = ($n =~ tr/a//); "$c $n" } } print P->new->m, "\n";
