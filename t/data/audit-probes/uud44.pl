my %h = (a=>1); sub f { join ",", map { $_ // "u" } @_ } print f(@h{"a"}, $h{a} = 9), "\n";
