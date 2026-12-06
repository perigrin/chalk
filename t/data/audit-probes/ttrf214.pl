my $x; my $u; my $g = sub { my $v = \$_[0]; $x //= 9; $$v // "u" }; print $g->($x), "\n";
