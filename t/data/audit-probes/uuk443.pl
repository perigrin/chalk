my $x = "a"; my $s = join ",", join("", $x), do { $x = 9; "d" }; print "$s\n";
