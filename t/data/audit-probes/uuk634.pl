my $x = 1; sub id { $_[0] } my @l = map { $_ // "u" } id($x), do { $x = 9; "d" }; print join(",", @l), "\n";
