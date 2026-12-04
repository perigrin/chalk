my %h = (a => 1); my $t = ""; while (my ($k, $v) = each %h) { $t .= "$k$v" } print "$t\n"; my @l = (1, 2); my $c = 0; $c++ while (my ($e) = shift(@l) // ()); print "$c\n";
