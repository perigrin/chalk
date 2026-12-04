my $x = 1; my $r = \$x; my $g = sub { undef $$r; defined $_[0] ? "d" : "u" }; print $g->($x), "\n";
