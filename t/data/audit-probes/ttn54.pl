my $x = "abc"; my $g = sub { undef $x; length($_[0]) // "u" }; print $g->($x), "\n";
