my $x = "ab"; sub c { $x = "CD"; "c" } print sprintf("%s|%s", lc($x), c()), "\n";
