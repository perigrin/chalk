my %h = (a => 1); my $r = \%h; my %c = %h; $c{a} = 9; print "$h{a} $c{a}\n";
