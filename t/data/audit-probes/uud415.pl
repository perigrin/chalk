my $x = "a"; my @l = (($x =~ s/a/b/r), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
