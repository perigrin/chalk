my %x = (k => 1); my $g = sub { $x{k} = 9; $_[0] // "u" }; print $g->(values %x), "\n";
