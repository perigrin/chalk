my $x = "ab"; my $g = sub { $x =~ s/a/z/; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
