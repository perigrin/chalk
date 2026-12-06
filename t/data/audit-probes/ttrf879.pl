my $x = 1; my $g = sub { my $v = \$_[0]; $x = $x + 1 for 1 .. 3; $$v // "u" }; print $g->($x), "\n";
