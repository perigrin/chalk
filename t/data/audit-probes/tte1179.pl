my %h = (a => {b => 1}); my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($h{a}{b}, ($h{a}{b} = 9)), "\n";
