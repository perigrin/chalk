sub gen { my @names = @_; no strict 'refs'; for my $n (@names) { *{"main::get_$n"} = sub { "got $n" } } } gen(qw(a b)); print get_a(), get_b(), "\n";
