my $x = "ab"; my $g = sub { $x =~ s/a/z/; $_[0] // "u" }; print $g->($x), "\n";
