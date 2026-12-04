my %x = (a => 1); my $r = \%x; my $s = join ",", $r->{a}, do { $x{a} = 9; "d" }; print "$s\n";
