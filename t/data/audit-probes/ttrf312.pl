my $x = 1; my $g = sub { my $v = \$_[0]; for my $e ($x) { $e = 9 }; $$v // "u" }; print $g->($x), "\n";
