my $x = {a=>[1]};  sub f { join ",", map { $_ // "u" } @_ } print f($x->{a}[0], $x->{a}[0] = 9), "\n";
