use v5.38; use experimental 'class'; class P { field %h; method m ($v) { ($h{k} = $v) =~ s/a/A/; $h{k} } } print P->new->m('ab'), "\n";
