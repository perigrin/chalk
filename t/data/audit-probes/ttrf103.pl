my $x = "a\n"; my $g = sub { chomp $x; $_[0] // "u" }; print $g->($x), "\n";
