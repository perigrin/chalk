my $x = "ab"; my $g = sub { my $v = \$_[0]; pos($x) = 1; $$v // "u" }; print $g->($x), "\n";
