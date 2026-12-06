my $x = "ab"; my $g = sub { $x =~ tr/a/z/; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
