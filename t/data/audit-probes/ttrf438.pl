our $x = 1; my $g = sub { my $v = \$_[0]; local $x = 9; $$v // "u" }; print $g->($x), "\n";
