my $x = 1; eval { $x = 2; die "e\n"; $x = 3 }; print "$x$@"; eval { $x = 4 }; print "$x[$@]\n";
