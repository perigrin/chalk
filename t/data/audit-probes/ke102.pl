use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { for ($n) { tr/a/A/; print "$n " } $n } } print P->new->m, "\n";
