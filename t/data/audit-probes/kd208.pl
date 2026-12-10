my @a = (1, 2); my $c = sub { $_[0] .= 'z' }; $c->($a[0]); $c->($_) for @a; print "@a\n";
