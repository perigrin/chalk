our $x = 1; my $s = join ",", ${"x"}, do { $x = 9; "d" }; print "$s\n";
