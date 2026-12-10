use v5.38; use experimental 'class'; class P { field $n; field $o = 'q'; method m ($v) { ($n = $o) =~ s/q/Q/; "$n $o" } } print P->new->m('ab'), "\n";
