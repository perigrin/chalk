my $x = 1; my $rx = \$x; my $g = sub { my $v = \$_[0]; undef $$rx; $$v // "u" }; print $g->($x), "\n";
