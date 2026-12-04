my $x = 1; my $s = join ",", (sub { $x })->(), do { $x = 9; "d" }; print "$s\n";
