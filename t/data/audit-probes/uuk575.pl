our $x = 1; my $s = join ",", (local $x = 5), do { $x = 9; "d" }; print "$s\n";
