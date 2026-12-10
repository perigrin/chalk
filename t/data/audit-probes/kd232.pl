my $x = 1; my $f = sub { $x }; my %h = (k => 4); ($x = $h{k})++; ++($x = $h{k}); print $f->(), " $h{k}\n";
