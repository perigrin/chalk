use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { if ($n =~ s/a/A/) { return $n } 'no' } } print P->new->m, "\n";
