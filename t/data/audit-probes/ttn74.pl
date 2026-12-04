my %h = (a => 1, b => 5); my $f = sub { join(",", @_) }; print $f->($h{a}, (@h{qw(a b)} = @h{qw(b a)})), "\n";
