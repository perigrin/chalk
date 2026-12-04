my $x = {a=>1};  sub f { join ",", map { $_ // "u" } @_ } print f(values(%$x), $x->{a} = 9), "\n";
