my $x = "a"; my @l = map { $_ } ($x =~ s/z/b/r), do { $x = 9; "d" }; print "@l\n";
