use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $r = \$n; $$r .= 'z'; $n } } print P->new->m, "\n";
