my $b = { x => 1 }; sub f { my $r = \$b->{x}; local $b->{x} = 2; $$r .= 'z'; "$b->{x} $$r" } print f(), " $b->{x}\n";
