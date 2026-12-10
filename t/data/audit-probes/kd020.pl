sub f { $_[0] .= 'z' } my $r = { k => 'ab' }; my $x; f($x = $r->{k}); print "$x $r->{k}\n";
