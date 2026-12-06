my $x = "a\n"; my $g = sub { chomp $x; my $v = shift; $v // "u" }; print $g->($x), "\n";
