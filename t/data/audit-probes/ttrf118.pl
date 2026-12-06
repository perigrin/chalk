my $x = "ab"; my $g = sub { $x =~ s/a/z/; my $v = shift; $v // "u" }; print $g->($x), "\n";
