use v5.38; use experimental 'class'; class P { field $n = 'q'; method m ($v) { my $t; ($t = $v) =~ s/a/A/r . "|$t" } } print P->new->m('ab'), "\n";
