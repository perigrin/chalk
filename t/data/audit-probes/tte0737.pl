"a" =~ /(a)/; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($1, ("b" =~ /(b)/)), "\n";
