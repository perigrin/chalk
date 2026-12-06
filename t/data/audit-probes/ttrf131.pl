my $x = "ab"; my $g = sub { $x =~ tr/a/z/; $_[0] // "u" }; print $g->($x), "\n";
