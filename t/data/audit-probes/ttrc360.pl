my $x = "a"; sub c { $x = "zz"; "c" } my @l = (substr($x, 0), c()); print join(",", map { $_ // "u" } @l), "\n";
