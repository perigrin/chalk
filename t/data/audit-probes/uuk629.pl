my $x = 1; my $s = join ",", (sub { $_[0] })->($x), do { $x = 9; "d" }; print "$s\n";
