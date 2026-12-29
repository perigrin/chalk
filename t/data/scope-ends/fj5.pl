use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-fhz"; my $b = nf(); 
if ($b) { open(my $o, ">", $P) or die; print $o "abc\n"; } else { print "no" } print nf() - $b; my $t = do { local $/; open(my $o, "<", $P) or die; <$o> }; print $t, nf() - $b, "\n";
