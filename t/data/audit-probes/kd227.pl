my $b = { k => 1 }; sub f { local $b->{k} = $b->{k} + 1; return $b->{k} if $_[0]; 0 } my $x = f(1); my $y = f(0); print "$x $y $b->{k}\n";
