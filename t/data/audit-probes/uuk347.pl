our $x = 1; my $g = \*x; my $s = join ",", $$g, do { $x = 9; "d" }; print "$s\n";
