my %h = (a=>1,b=>2); my $s = ""; for my $k (sort keys %h) { $s .= "$k=$h{$k};" } while (my ($k, $v) = each %h) { $h{$k} = $v * 2 } my @e = map { "$_$h{$_}" } sort keys %h; print "$s@e\n";
