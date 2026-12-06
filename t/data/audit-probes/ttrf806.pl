my $x = {k => [1]}; my $g = sub { my $h = sub { $x->{k}[0] = 9 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->(@{$x->{k}}), "\n";
