my @st; my $push = sub { push @st, $_[0]; scalar @st }; my $pop = sub { pop @st }; $push->($_) for 1 .. 3; $pop->(); print "@st\n";
