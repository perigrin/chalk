my $x = "ab"; my $g = sub { my $v = \$_[0]; substr($x, 0, 1) = "z"; $$v // "u" }; print $g->($x), "\n";
