my %h; my $ok = (my ($k, $v) = %h); print "[$ok]\n"; my @e; my $n = (my ($a, $b) = (@e, @e)); print "[$n]\n"; my $m = (my ($c) = grep { 0 } 1..3); print "[$m]\n";
