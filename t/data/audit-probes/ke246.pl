use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { local $_ = $n; s/a/A/; "$_ $n" } } print P->new->m, "\n";
