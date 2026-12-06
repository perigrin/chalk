my $x = "a"; sub c { $x = "zzz"; "c" } print join(",", map { c(); $_ // "u" } length($x)), "\n";
