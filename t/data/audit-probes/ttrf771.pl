my $x = {k => 1}; my $g = sub { undef $x->{k}; my $v = shift; $v // "u" }; print $g->($x->{k}), "\n";
