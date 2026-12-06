my @x = (1, 2); my $g = sub { my $v = \$_[0]; $x[0] = 9; $$v // "u" }; print $g->($x[0]), "\n";
