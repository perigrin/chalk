my %h = (a => 1); my $n = 0; while (my ($k, $v) = each %h) { $h{$k} = $v + 10; $n++ } print "$h{a} $n\n";
