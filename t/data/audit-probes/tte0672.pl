my $x = "abc"; sub c { $x = "xyz"; "c" } print sprintf("%s|%s", substr($x, 0, 1), c()), "\n";
