use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-fhz"; my $b = nf(); 
my $k; if ($b) { open(my $o, ">", $P); if ($b > 1) { $k = $o } } print $k "zz"; close $k; { open(my $o, "<", $P) or die; $k = $o; } { open(my $o, "<", $P) or die; print scalar <$o>; } print "[", scalar(<$k>), "]\n";
