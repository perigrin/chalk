my $x = "a"; sub c { undef $x; "c" } print join(",", map { c(); $_ // "u" } defined($x)), "\n";
