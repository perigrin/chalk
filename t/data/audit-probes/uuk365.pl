our %x = (a => 1); my $s = join ",", %x, do { $x{a} = 9; "d" }; print "$s\n";
