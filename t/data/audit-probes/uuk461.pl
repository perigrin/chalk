my $x = "a"; my $s = join ",", scalar reverse($x), do { $x = 9; "d" }; print "$s\n";
