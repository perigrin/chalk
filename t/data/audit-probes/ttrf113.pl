my $x = "ab"; my $g = sub { $x =~ s/a/z/; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
