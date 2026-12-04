my $x = "a"; my $s = join ",", reverse($x), do { $x = 9; "d" }; print "$s\n";
