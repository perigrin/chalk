my $x = 1; my $g = sub { my $v = \$_[0]; $_ = 9 for $x; $$v // "u" }; print $g->($x), "\n";
