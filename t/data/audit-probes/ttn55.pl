my $x = [1]; my $g = sub { undef $x; ref($_[0]) || "none" }; print $g->($x), "\n";
