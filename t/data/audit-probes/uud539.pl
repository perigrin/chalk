my $x = {a=>[1]};  sub g { $x->{a}[0] = 9; join ",", map { $_ // "u" } @_ } print g($x->{a}[0]), "\n";
