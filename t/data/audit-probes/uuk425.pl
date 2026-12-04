my $x = "a"; my $s = join ",", uc($x), do { $x = 9; "d" }; print "$s\n";
