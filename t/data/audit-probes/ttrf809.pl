my $x = 1; sub g { { local $_ = 5; $x = $_ }; join ",", map { $_ // "u" } @_ } print g($x), "\n";
