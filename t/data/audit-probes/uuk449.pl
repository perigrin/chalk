my $x = "a"; my $s = join ",", sprintf("%s", $x), do { $x = 9; "d" }; print "$s\n";
