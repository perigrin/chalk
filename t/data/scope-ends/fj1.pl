use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-fhz"; my $b = nf(); 
sub f { { open(my $o, ">", $P); print nf() - $b; } print nf() - $b; } f(); print nf() - $b, "\n";
