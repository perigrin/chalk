my $x = {k => 1}; my $g = sub { my $h = sub { undef $x->{k} }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x->{k}), "\n";
