my $x = 1; my $g = sub { my $v = \$_[0]; eval { $x = 9; die "d\n" }; $$v // "u" }; print $g->($x), "\n";
