use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v) =~ s/a/A/; $self } method n { $n } } print P->new->m('ab')->n, "\n";
