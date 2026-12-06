my $x = "ab"; my $g = sub { $x =~ tr/a/z/; my $v = shift; $v // "u" }; print $g->($x), "\n";
