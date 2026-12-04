my $x = "ab"; my $g = sub { $x =~ s/a/Q/; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
