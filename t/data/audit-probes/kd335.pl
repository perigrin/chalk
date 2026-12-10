use v5.38; use experimental 'class'; class P { field $n; method m ($v) { pos($n = $v) = 1; $n =~ /\G(.)/g; $1 } } print P->new->m('ab'), "\n";
