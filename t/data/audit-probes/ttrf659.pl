my %x = (k => 1); my $g = sub { $_++ for values %x; $_[0] // "u" }; print $g->($x{k}), "\n";
