my %h = (a=>1); sub f { join ",", map { $_ // "u" } @_ } print f(values(%h), $h{a} = 9), "\n";
