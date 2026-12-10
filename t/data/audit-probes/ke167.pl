use v5.38; use experimental 'class'; class P { field @k = ('ab'); method m { for my $e (keys %{{map { $_ => 1 } @k}}) { $e =~ s/a/A/; print "$e\n" } } } P->new->m;
