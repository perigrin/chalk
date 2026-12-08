my %h = (a => 1, b => 2, c => 3); my $t = 0; while (my ($k, $v) = each %h) { $t += $v } print "$t\n";
