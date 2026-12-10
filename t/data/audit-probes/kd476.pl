use v5.38; use experimental 'class'; class P { field $n = "ab\n"; method m { chomp $n; "$n|" } } print P->new->m, "\n";
