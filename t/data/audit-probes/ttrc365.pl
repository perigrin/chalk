my $x = "a"; sub c { $x = "zz"; "c" } print join(",", map { $_ // "u" } substr($x, 0), c()), "\n";
