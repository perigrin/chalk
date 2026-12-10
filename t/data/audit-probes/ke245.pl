use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m ($v) { $n = $v if $v; $n =~ s/^(.)/\U$1/; $n } } my $o = P->new; print $o->m('xy'), $o->m(''), "\n";
