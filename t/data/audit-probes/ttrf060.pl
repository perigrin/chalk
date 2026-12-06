my $x = 1; my $g = sub { my $v = \$_[0]; $x++; $$v // "u" }; print $g->($x), "\n";
