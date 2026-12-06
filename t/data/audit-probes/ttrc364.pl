my $x = "a"; sub c { $x = "zz"; "c" } print join(",", map { c(); $_ // "u" } substr($x, 0)), "\n";
