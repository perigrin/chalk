my $x = "a\n"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } chomp($x), c()), "\n";
