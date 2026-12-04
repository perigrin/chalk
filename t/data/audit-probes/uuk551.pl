my $x = {a => 1}; my $s = join ",", keys %$x, do { $x->{b} = 9; "d" }; print "$s\n";
