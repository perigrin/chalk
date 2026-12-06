my $x = {k => 1}; my $g = sub { undef $x->{k}; $_[0] // "u" }; print $g->($x->{k}), "\n";
