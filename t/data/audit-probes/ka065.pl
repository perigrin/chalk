use v5.38; use experimental 'class'; class Ctr { field $n = 0; method inc { $n++; $self } method n { $n } } my $c = Ctr->new; $c->inc->inc->inc; say $c->n;
