my $x = "a"; sub c { undef $x; "c" } print join(",", map { $_ // "u" } defined($x), c()), "\n";
