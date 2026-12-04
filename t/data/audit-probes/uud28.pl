my %h = (a=>1); my $r = \$h{a}; sub c { $$r = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(delete($h{a}), c()), "\n";
