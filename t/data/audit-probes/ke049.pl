my $c = 'ab'; my $f = sub { $c .= 'y'; }; sub g { $_[1]->(); print "$_[0] " } g($c, $f); print "$c\n";
