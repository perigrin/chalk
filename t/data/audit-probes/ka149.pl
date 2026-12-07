use v5.38; use experimental 'class'; class Bb { field @parts; method add($p) { push @parts, $p; $self } method str { join "+", @parts } } say Bb->new->add(1)->add(2)->add(3)->str;
