my $x = 1; sub idl { @_ } my @l = map { $_ // "u" } idl($x), do { $x = 9; "d" }; print join(",", @l), "\n";
