my %x = (k => 1); my $g = sub { my $v = \$_[0]; $_++ for values %x; $$v // "u" }; print $g->($x{k}), "\n";
