my %h = (a => 1, b => 2); sub g { keys %h } sub h2 { %h } my $x = g(); my $y = h2(); print "$x $y\n";
