my $x = "ab"; sub c { $x = "CD"; "c" } print join(",", map { $_ // "u" } (lc($x), c())[0, 1]), "\n";
