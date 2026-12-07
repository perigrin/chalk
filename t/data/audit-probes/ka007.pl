sub f { my $c = shift; $c = {} unless ref $c eq q{HASH}; $c->{n}++; return scalar keys %$c } print f(undef), f({a => 1}), f([1]), "\n";
