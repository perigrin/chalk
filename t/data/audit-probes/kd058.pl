sub f { $_[0] .= 'z' } my %h = (k => 'ab'); my $x = 'p'; f($x .= $h{k}); print "$x $h{k}\n";
