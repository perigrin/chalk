use v5.38; use experimental 'class'; my @log; class P { field $n :param; method DESTROY { push @log, "d$n" } } { my $o = P->new(n => 1); } say "@log";
