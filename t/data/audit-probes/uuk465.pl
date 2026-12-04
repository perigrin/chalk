my $x = "ab"; sub c { $x = "zz"; "c" } my @l = (substr($x, 0, 1), c()); print join(",", map { $_ // "u" } @l), "\n";
