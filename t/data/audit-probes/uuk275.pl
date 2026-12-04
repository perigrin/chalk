my %x = (a => 1); my $s = join ",", values %x, do { $x{a} = 9; "d" }; print "$s\n";
