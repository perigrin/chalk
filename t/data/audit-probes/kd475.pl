use v5.38; use experimental 'class'; class P { field $n = 'ab'; ADJUST { $n =~ s/a/A/ } method m { $n } } print P->new->m, "\n";
