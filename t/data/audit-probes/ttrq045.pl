sub timesn(&$) { my ($c, $n) = @_; $c->($_) for 1 .. $n } my $s = 0; timesn { $s += $_[0] } 4; print "$s\n";
