use v5.38; use experimental 'class'; class P { field %o = (a => 'xy'); method m { for my $v (values %o) { $v =~ s/x/X/ } $o{a} } } print P->new->m, "\n";
