use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-fhz"; my $b = nf(); 
my @k; for my $i (1..3) { open(my $o, ">", "$P$i") or die; push @k, sub ($m) { print $o $m }; print nf() - $b; } print nf() - $b; $_->("x") for @k; @k = (); print nf() - $b, "\n";
