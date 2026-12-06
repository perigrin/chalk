my %x = (k => 1); my $g = sub { $_++ for values %x; my $v = shift; $v // "u" }; print $g->($x{k}), "\n";
