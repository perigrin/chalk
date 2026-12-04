my %h = (a=>1); sub f { join ",", map { $_ // "u" } @_ } print f($h{a}, delete $h{a}), "\n";
