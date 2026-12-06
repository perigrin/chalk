for my $n (qw(aa bb)) { no strict "refs"; *{$n} = sub { "$n!" } } print aa(), bb(), "\n";
