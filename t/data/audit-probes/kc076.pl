my %h; for my $i (1 .. 5) { push @{ $h{ $i % 2 } }, $i } print "@{ $h{0} }|@{ $h{1} }\n";
