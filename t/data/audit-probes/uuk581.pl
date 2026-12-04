my $x = 1; my $s = join ",", wantarray(), do { $x = 9; "d" }; print "$s\n";
