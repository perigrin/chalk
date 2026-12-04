$_ = "aab"; /a/g; my @l = (pos); print "@l\n"; print "@{[pos]}\n"; my $t = ""; while (/a/g) { $t .= "@{[pos()]}" } print "$t\n";
