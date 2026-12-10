use v5.38; use experimental 'class'; class P { field $n = 1; method m ($v) { ($n = $v) =~ s/(\d)/$1$1/; $n + 1 } } print P->new->m(5), "\n";
