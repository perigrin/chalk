my $x = "a\n"; my $g = sub { chomp $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
