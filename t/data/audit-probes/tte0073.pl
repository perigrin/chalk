my $x = "ab"; sub c { chop($x); "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
