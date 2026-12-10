sub f { $_[0] .= 'z' } my %h = (k => 'ab'); f(my $x = $h{k}); print "$x $h{k}\n";
