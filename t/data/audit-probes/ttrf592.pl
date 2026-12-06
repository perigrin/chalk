my @x = (1, 2); my $g = sub { my $v = \$_[0]; push @x, 3; $$v // "u" }; print $g->(@x), "\n";
