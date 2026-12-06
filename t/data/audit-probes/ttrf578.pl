my @x = (1, 2); my $g = sub { my $v = \$_[0]; $x[1] = 9; $$v // "u" }; print $g->(@x[0, 1]), "\n";
