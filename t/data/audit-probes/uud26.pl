my %h = (a=>1); my $r = \$h{a}; sub f { join ",", map { $_ // "u" } @_ } print f(delete($h{a}), $$r = 9), "\n";
