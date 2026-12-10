use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { pos($n) = 1; $n =~ /\G(.)/g; $1 } } print P->new->m, "\n";
