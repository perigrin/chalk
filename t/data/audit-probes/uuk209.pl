my @x = (1, 2); my $s = join ",", @x, do { unshift @x, 9; "d" }; print "$s\n";
