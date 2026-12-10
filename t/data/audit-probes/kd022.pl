sub f { $_[0]++ } my %h = (k => 4); my $x; f($x = $h{k}); print "$x $h{k}\n";
