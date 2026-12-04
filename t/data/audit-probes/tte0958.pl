my %h = (a => 1, b => 2); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(delete $h{a}, ($h{a} = 9)), "\n";
