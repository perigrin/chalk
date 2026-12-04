my $x = {a=>1};  sub g { $x->{a} = 9; join ",", map { $_ // "u" } @_ } print g(values(%$x)), "\n";
