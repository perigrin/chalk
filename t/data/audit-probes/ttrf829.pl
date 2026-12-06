my $x = 1; for ($x) { eval { $x = 9; die "d\n" }; print $_ // "u", "\n" }
