my $x = "a"; my @l = (($x =~ tr/a/b/r), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
