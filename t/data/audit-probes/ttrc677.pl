my $x = "a"; sub c { $x = "zzz"; "c" } print join(",", map { $_ // "u" } length($x), c()), "\n";
