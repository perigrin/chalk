my $x = 1; my $g = sub { my $v = \$_[0]; $x = undef; $$v // "u" }; print $g->($x), "\n";
