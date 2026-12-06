my %x = (k => 1); my $g = sub { $x{j} = 5; $_[0] // "u" }; print $g->($x{k}), "\n";
