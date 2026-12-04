my $x = "a"; my @l = (substr($x, 0), $x = "zz"); print join(",", map { $_ // "u" } @l), "\n";
