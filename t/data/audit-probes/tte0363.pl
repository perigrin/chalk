my %h = (a => 1); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->((values %h), ($h{a} = 9)), "\n";
