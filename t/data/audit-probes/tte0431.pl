my $r = {a => 1}; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($r->{a}, ($r->{a} = 9)), "\n";
