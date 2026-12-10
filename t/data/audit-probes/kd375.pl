use v5.38; use experimental 'class'; class P { field $n = 'q'; method m ($v) { my $c = ($n = $v) =~ s/a/A/g; "$c $n" } } print P->new->m('aab'), "\n";
