my $x = {k => [1]}; my $g = sub { $x->{k}[0] = 9; my $v = shift; $v // "u" }; print $g->(@{$x->{k}}), "\n";
