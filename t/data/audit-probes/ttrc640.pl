my $x = "a\n"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } chomp($x)), "\n";
