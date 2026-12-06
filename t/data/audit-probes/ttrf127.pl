my $x = "ab"; my $g = sub { $x =~ tr/a/z/; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
