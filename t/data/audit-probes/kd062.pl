use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $t; my $q = \($t = $n); $$q .= 'z'; "$t $n" } } print P->new->m, "\n";
