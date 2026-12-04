my $x = "a"; sub c { $x = 9; "c" } my @l = map { $_ } ($x =~ s/a/b/r), c(); print "@l\n";
