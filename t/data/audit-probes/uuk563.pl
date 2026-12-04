my $x = {a => 1}; my $s = join ",", exists $x->{b}, do { $x->{b} = 9; "d" }; print "$s\n";
