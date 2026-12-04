my $d = {a => [1]}; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($d->{a}[0], ($d->{a}[0] = 9)), "\n";
