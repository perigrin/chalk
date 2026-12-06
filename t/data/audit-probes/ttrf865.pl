my $x = 1; my $g = sub { my $v = \$_[0]; my $i = 0; while ($i++ < 1) { undef $x }; $$v // "u" }; print $g->($x), "\n";
