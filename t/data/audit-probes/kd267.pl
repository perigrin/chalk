my @l = ({ n => 'a' }, { n => 'b' }); for (my $i = 0; $i < @l; $i++) { $l[$i]{n} .= $i } print join(',', map { $_->{n} } @l), "\n";
