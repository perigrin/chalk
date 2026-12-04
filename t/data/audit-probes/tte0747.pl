"a" =~ /(a)/; my $g = sub { "b" =~ /(b)/; join(",", map { $_ // "u" } @_) }; print $g->($1), "\n";
