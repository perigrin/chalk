my %h = (a=>1); sub g { $h{a} = 9; join ",", map { $_ // "u" } @_ } print g(values(%h)), "\n";
