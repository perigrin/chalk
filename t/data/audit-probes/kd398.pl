use v5.38; use experimental 'class'; class P { field @a; method m ($v) { ($a[0] = $v) .= 'z'; $a[0] } } print P->new->m('ab'), "\n";
