my %h = (a => 1); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(@h{"a"}, ($h{a} = 9)), "\n";
