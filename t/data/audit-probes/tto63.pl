sub f1 { 1 } my $r = main->can("f1"); my @l = grep { $_ == \&f1 } ($r, sub { 1 }, \&f1); print scalar(@l), "\n";
