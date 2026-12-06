my $x = {k => [1]}; my $g = sub { my $v = \$_[0]; $x->{k}[0] = 9; $$v // "u" }; print $g->($x->{k}[0]), "\n";
