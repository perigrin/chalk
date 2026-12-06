my $x = 1; my $g = sub { my $v = \$_[0]; if ($x) { undef $x }; $$v // "u" }; print $g->($x), "\n";
