my $x = "ab"; my $g = sub { my $v = \$_[0]; chop $x; $$v // "u" }; print $g->($x), "\n";
