my $x = 1; my $s = join ",", grep({ 1 } $x), do { $x = 9; "d" }; print "$s\n";
