my %h; for my $k (qw(a b a)) { $h{$k}{n}++; $h{$k}{l} .= $k; print "$h{$k}{n}$h{$k}{l} " } print "\n";
