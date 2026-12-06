my @x = (1, 2); my $g = sub { my $v = \$_[0]; unshift @x, 0; $$v // "u" }; print $g->(@x), "\n";
