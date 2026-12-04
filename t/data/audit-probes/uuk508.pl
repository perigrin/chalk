my $x = 1; my @l = map { $_ // "u" } defined($x), do { undef $x; "d" }; print join(",", @l), "\n";
