my $x = 1; my $g = sub { my $v = \$_[0]; $x **= 2; $x <<= 1; $$v // "u" }; print $g->($x), "\n";
